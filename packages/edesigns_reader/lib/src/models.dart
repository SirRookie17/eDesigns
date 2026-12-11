/// What kind of point this is in the stitch sequence.
enum StitchKind {
  /// Needle penetrates the fabric — an actual stitch.
  stitch,

  /// Needle travels without stitching (a "move").
  jump,

  /// Thread is cut, then the needle travels without stitching.
  trim,

  /// Machine stops for a manual or automatic thread/color change.
  colorChange,

  /// End of the design.
  end,
}

/// A single point in the stitch sequence, in absolute 0.1 mm design units
/// (matching the native PEC/PES coordinate system).
class Stitch {
  final StitchKind kind;
  final int x;
  final int y;

  const Stitch(this.kind, this.x, this.y);

  @override
  String toString() => 'Stitch($kind, $x, $y)';
}

/// One thread color used somewhere in the design, in the order it is
/// used (i.e. the order the machine will stop and ask for a color change).
class ThreadColor {
  /// Index into the Brother PEC palette (1-64). Two colors can repeat the
  /// same [paletteIndex] if the design reuses a thread later on.
  final int paletteIndex;

  /// Human-readable name from the PEC palette, e.g. "Leaf Green".
  final String name;

  /// sRGB hex color, e.g. "#66ba49".
  final String hex;

  const ThreadColor({
    required this.paletteIndex,
    required this.name,
    required this.hex,
  });

  @override
  String toString() => '$name ($hex)';
}

/// A single-bit preview image embedded in the file (the small icon shown
/// on the machine's screen). Not the same as a rendered stitch preview —
/// see EmbroideryDesign.renderPreviewPng in the render layer for that.
class EmbeddedThumbnail {
  final int widthPx;
  final int heightPx;

  /// Row-major, 1 bit per pixel, packed 8 pixels per byte (MSB first),
  /// each row padded to a whole number of bytes — the raw PEC layout.
  final List<int> packedBits;

  const EmbeddedThumbnail({
    required this.widthPx,
    required this.heightPx,
    required this.packedBits,
  });

  /// Returns true if the pixel at (x, y) is "on" (stitched / dark).
  bool pixelAt(int x, int y) {
    final bytesPerRow = (widthPx + 7) ~/ 8;
    final byteIndex = y * bytesPerRow + (x ~/ 8);
    if (byteIndex < 0 || byteIndex >= packedBits.length) return false;
    final bit = 7 - (x % 8);
    return (packedBits[byteIndex] >> bit) & 1 == 1;
  }
}

/// A fully decoded embroidery design, independent of whether it came from
/// a .pec or a .pes file.
class EmbroideryDesign {
  /// Design name/label as stored in the file, if any (e.g. "Barny001").
  final String? label;

  /// Design width in 0.1 mm units (native units — divide by 10 for mm).
  final int widthTenthsMm;

  /// Design height in 0.1 mm units.
  final int heightTenthsMm;

  /// Every stitch/jump/trim/colorChange point, in file order.
  final List<Stitch> stitches;

  /// Threads in the order they're used (one entry per color change,
  /// including the very first color).
  final List<ThreadColor> threads;

  /// The single embedded preview icon, if present.
  final EmbeddedThumbnail? thumbnail;

  const EmbroideryDesign({
    required this.label,
    required this.widthTenthsMm,
    required this.heightTenthsMm,
    required this.stitches,
    required this.threads,
    required this.thumbnail,
  });

  double get widthMm => widthTenthsMm / 10.0;
  double get heightMm => heightTenthsMm / 10.0;
  double get widthInches => widthMm / 25.4;
  double get heightInches => heightMm / 25.4;

  /// Real stitch count, excluding jumps/trims/color-change markers —
  /// the number a quilter would recognize as "stitch count".
  int get stitchCount =>
      stitches.where((s) => s.kind == StitchKind.stitch).length;

  int get jumpCount => stitches.where((s) => s.kind == StitchKind.jump).length;
  int get trimCount => stitches.where((s) => s.kind == StitchKind.trim).length;

  /// A stable fingerprint of the actual embroidery content (stitch
  /// sequence + thread sequence), independent of file name, byte layout,
  /// or which format (.pec vs .pes) it was saved as. Used to recognize
  /// "this is the same design" across a converted copy.
  String get contentFingerprint {
    final buf = StringBuffer();
    for (final s in stitches) {
      buf.write('${s.kind.index},${s.x},${s.y};');
    }
    for (final t in threads) {
      buf.write('${t.paletteIndex}|');
    }
    // A simple non-cryptographic hash is enough here; this is a
    // duplicate-detection key, not a security control.
    return _fnv1a(buf.toString()).toRadixString(16).padLeft(16, '0');
  }
}

int _fnv1a(String input) {
  const int prime = 0x100000001b3;
  int hash = 0xcbf29ce484222325;
  for (final codeUnit in input.codeUnits) {
    hash ^= codeUnit;
    hash = (hash * prime) & 0xFFFFFFFFFFFFFFFF;
  }
  return hash;
}
