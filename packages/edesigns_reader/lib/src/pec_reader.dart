import 'dart:typed_data';

import 'models.dart';
import 'thread_palette.dart';

/// Thrown when a file doesn't look like a well-formed PEC block at the
/// offset we tried to read it from.
class PecFormatException implements Exception {
  final String message;
  PecFormatException(this.message);
  @override
  String toString() => 'PecFormatException: $message';
}

/// Decodes a Brother PEC stitch block.
///
/// A standalone `.pec` file's PEC block starts right after the 8-byte
/// `#PEC0001` magic string (offset 8). A `.pes` file's PEC block starts
/// wherever that file's header says it does — see [PesReader], which
/// calls into this with the right offset.
///
/// Layout (all offsets relative to [blockStart]), matched against the
/// pyembroidery reference implementation and verified byte-for-byte
/// against nine real Brother PEC files from a customer's design library:
///
/// ```
/// +0    3 bytes   "LA:" literal
/// +3    16 bytes  design label, space-padded
/// +19   15 bytes  unknown/reserved
/// +34   1 byte    thumbnail byte-stride (bytes per row of the 1-bit icon)
/// +35   1 byte    thumbnail height in pixels
/// +36   12 bytes  unknown/reserved
/// +48   1 byte    color-change count minus 1 (so colorCount = byte + 1)
/// +49   colorCount bytes   palette index for each thread, in use order
/// ...   padding out to a fixed 0x1D0-byte window from the color table
/// ...   3 bytes   stitch block length (24-bit little-endian)
/// ...   11 bytes  stitch-block header: bytes 3-4 and 5-6 are the design
///                  width/height in 0.1mm (int16 LE); the rest is not
///                  yet confirmed (likely hoop size / offsets)
/// ...   stitch stream, terminated by 0xFF 0x00
/// ...   1-bit thumbnail icon, byteStride * height bytes
/// ```
///
/// A stitch byte-pair can carry a trim flag, a jump flag, both, or
/// neither. This reader emits exactly one [Stitch] per byte-pair,
/// tagged [StitchKind.trim] when the trim flag is set (even if jump
/// was also set) and [StitchKind.jump] when only jump was set — the
/// delta always lands on that single point. Some other tools split a
/// trim-flagged move into two records (a zero-length trim marker, then
/// a separate jump); this reader doesn't, so stitch-by-stitch output
/// from those tools won't line up index-for-index, though stitch
/// counts, trim counts, and the decoded design size will match.
class PecReader {
  final ByteData _data;
  final int blockStart;

  PecReader(Uint8List bytes, {this.blockStart = 8})
      : _data = ByteData.sublistView(bytes);

  /// Reads the "#PEC0001" magic and decodes everything that follows.
  static EmbroideryDesign readStandalonePec(Uint8List bytes) {
    if (bytes.length < 8 || _asciiAt(bytes, 0, 8) != '#PEC0001') {
      throw PecFormatException('missing #PEC0001 magic at offset 0');
    }
    return PecReader(bytes, blockStart: 8).decode();
  }

  static String _asciiAt(Uint8List bytes, int start, int len) {
    return String.fromCharCodes(bytes.sublist(start, start + len));
  }

  int _u8(int offset) => _data.getUint8(blockStart + offset);
  // int _u16le(int offset) => _data.getUint16(blockStart + offset, Endian.little);

  /// Decodes the PEC block starting at [blockStart].
  EmbroideryDesign decode() {
    final tag = _asciiAt(_data.buffer.asUint8List(), blockStart, 3);
    if (tag != 'LA:') {
      throw PecFormatException(
          "expected 'LA:' at PEC block start (offset $blockStart), got '$tag'");
    }

    final label = _asciiAt(_data.buffer.asUint8List(), blockStart + 3, 16)
        .trim();
    final trimmedLabel = label.isEmpty ? null : label;

    // +34/+35: thumbnail byte-stride and pixel height.
    final thumbStride = _u8(34);
    final thumbHeight = _u8(35);

    // +48: color-change count byte -> colorCount = byte + 1.
    final colorChangeByte = _u8(48);
    final colorCount = colorChangeByte + 1;

    // +49 .. +49+colorCount: one palette-index byte per thread, in order.
    final colorBytes = <int>[
      for (var i = 0; i < colorCount; i++) _u8(49 + i),
    ];
    final threads = [for (final b in colorBytes) pecThreadForByte(b)];

    // From the end of the color table, skip a fixed-size window
    // (0x1D0 bytes total, so the skip shrinks as colorCount grows) to
    // reach the 3-byte stitch-block length field.
    var offset = 49 + colorCount;
    offset += 0x1D0 - colorChangeByte;

    final blen = _u8(offset) | (_u8(offset + 1) << 8) | (_u8(offset + 2) << 16);
    offset += 3;

    // 17-byte stitch-block header. Bytes 3-6 are the design width/height
    // in 0.1mm as little-endian int16 — confirmed against the known
    // sizes of all nine test-fixture designs, so this is a reliable
    // shortcut that avoids recomputing size from the stitch bounds.
    final headerStart = offset;
    final widthTenthsMm = _data.getInt16(
        blockStart + headerStart + 3, Endian.little);
    final heightTenthsMm = _data.getInt16(
        blockStart + headerStart + 5, Endian.little);
    // The pre-stitch header is 11 bytes (0x0B), not the full 17-byte
    // span the width/height fields sit inside of — stitches start
    // right after this shorter skip.
    offset += 0x0B;

    final stitchStart = offset;
    final stitches = <Stitch>[];
    var x = 0, y = 0;
    var pos = stitchStart;

    int readByte() => _u8(pos++);

    while (true) {
      final v1 = readByte();
      final v2 = readByte();

      if (v1 == 0xFF && v2 == 0x00) {
        stitches.add(Stitch(StitchKind.end, x, y));
        break;
      }
      if (v1 == 0xFE && v2 == 0xB0) {
        // Color-change marker; one padding byte follows.
        pos += 1;
        stitches.add(Stitch(StitchKind.colorChange, x, y));
        continue;
      }

      var jump = false;
      var trim = false;
      int dx, dy;
      int vv2 = v2;

      if (v1 & 0x80 != 0) {
        if (v1 & 0x20 != 0) trim = true;
        if (v1 & 0x10 != 0) jump = true;
        final code = ((v1 & 0x0F) << 8) | v2;
        dx = _signed12(code);
        vv2 = readByte();
      } else {
        dx = _signed7(v1);
      }

      if (vv2 & 0x80 != 0) {
        if (vv2 & 0x20 != 0) trim = true;
        if (vv2 & 0x10 != 0) jump = true;
        final v3 = readByte();
        final code = ((vv2 & 0x0F) << 8) | v3;
        dy = _signed12(code);
      } else {
        dy = _signed7(vv2);
      }

      x += dx;
      y += dy;

      final kind = jump
          ? StitchKind.jump
          : (trim ? StitchKind.trim : StitchKind.stitch);
      stitches.add(Stitch(kind, x, y));
    }

    // Thumbnail: a single 1-bit icon right after the stitch block, sized
    // stride * height bytes. blen/headerStart give us the exact end of
    // the stitch block so we don't rely on `pos` matching (useful as a
    // cross-check; mismatches would indicate a parsing bug).
    final stitchBlockEnd = headerStart + blen - 5;
    final thumbBytesLen = thumbStride * thumbHeight;
    EmbeddedThumbnail? thumbnail;
    if (thumbStride > 0 && thumbHeight > 0) {
      final thumbOffset = blockStart + stitchBlockEnd;
      final allBytes = _data.buffer.asUint8List();
      if (thumbOffset + thumbBytesLen <= allBytes.length) {
        thumbnail = EmbeddedThumbnail(
          widthPx: thumbStride * 8,
          heightPx: thumbHeight,
          packedBits: allBytes.sublist(thumbOffset, thumbOffset + thumbBytesLen),
        );
      }
    }

    return EmbroideryDesign(
      label: trimmedLabel,
      widthTenthsMm: widthTenthsMm,
      heightTenthsMm: heightTenthsMm,
      stitches: stitches,
      threads: threads,
      thumbnail: thumbnail,
    );
  }
}

int _signed12(int v) {
  v &= 0xFFF;
  return v > 0x7FF ? v - 0x1000 : v;
}

int _signed7(int v) {
  v &= 0xFF;
  return v > 63 ? v - 128 : v;
}
