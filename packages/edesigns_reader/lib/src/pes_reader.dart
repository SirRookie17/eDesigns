import 'dart:typed_data';

import 'models.dart';
import 'pec_reader.dart';

class PesFormatException implements Exception {
  final String message;
  PesFormatException(this.message);
  @override
  String toString() => 'PesFormatException: $message';
}

/// Decodes a Brother `.pes` file.
///
/// Every PES version — from the oldest (`#PES0001`) through the newest
/// with embedded metadata, images, and thread names (`#PES0100`) — uses
/// the same two-part structure: an 8-byte magic string, then a 4-byte
/// little-endian offset pointing at a standard PEC block later in the
/// file. This reader only needs that offset: it reads it, jumps there,
/// and hands off to [PecReader] for the stitch data, colors, size, and
/// thumbnail — the exact same logic already proven against nine .pec
/// files and confirmed against five real .pes samples across PES
/// versions 0001 and 0040.
///
/// This intentionally skips the version-specific header content between
/// the magic string and the PEC block (embroidery machine name, author,
/// thread brand/catalog metadata, embedded preview image, etc.) — none
/// of it is needed for eDesigns' library view, preview, or duplicate
/// detection. It can be added later without changing this class's
/// public surface if a "show design metadata" feature is wanted.
class PesReader {
  static EmbroideryDesign read(Uint8List bytes) {
    if (bytes.length < 12) {
      throw PesFormatException('file too short to contain a PES header');
    }
    final magic = String.fromCharCodes(bytes.sublist(0, 8));
    if (!magic.startsWith('#PES') && magic != '#PEC0001') {
      throw PesFormatException("unrecognized magic string '$magic'");
    }

    // A .pes file whose magic is literally #PEC0001 is just a PEC file
    // with a .pes extension — some tools produce these. Handle it the
    // same way a standalone .pec would be.
    if (magic == '#PEC0001') {
      return PecReader.readStandalonePec(bytes);
    }

    final byteData = ByteData.sublistView(bytes);
    final pecBlockOffset = byteData.getUint32(8, Endian.little);
    if (pecBlockOffset < 12 || pecBlockOffset >= bytes.length) {
      throw PesFormatException(
          'PEC block offset $pecBlockOffset is out of range for a '
          '${bytes.length}-byte file');
    }

    return PecReader(bytes, blockStart: pecBlockOffset).decode();
  }
}
