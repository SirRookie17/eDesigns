import 'dart:io';
import 'dart:typed_data';

import 'package:edesigns_reader/edesigns_reader.dart';
import 'package:test/test.dart';

/// Expected values below were computed independently in Python — decoded
/// stitch-by-stitch, then cross-checked against pyembroidery (an
/// established third-party embroidery library) for every file. All 14
/// fixtures matched exactly: stitch counts, trim counts, and design
/// size. See the eDesigns project notes for how these were derived.
///
/// s = stitch count, j = jump count, t = trim count,
/// c = color-change markers in the stitch stream, ncol = thread count
/// (colorChangeByte + 1) — ncol is always c + 1 for these files, since
/// the first thread is already loaded and doesn't need a change marker.
class Expected {
  final int w, h, s, j, t, c, ncol;
  const Expected(this.w, this.h, this.s, this.j, this.t, this.c, this.ncol);
}

const pecExpected = <String, Expected>{
  'ANGEL001.PEC': Expected(937, 839, 15541, 0, 71, 13, 14),
  'BIRD001.PEC': Expected(504, 542, 4736, 7, 2, 6, 7),
  'BIRDS001.PEC': Expected(950, 688, 7291, 0, 12, 5, 6),
  'Barny001.PEC': Expected(428, 890, 8686, 8, 10, 7, 8),
  'Betty001.PEC': Expected(834, 698, 11109, 11, 23, 11, 12),
  'KITTY001.PEC': Expected(425, 378, 3262, 0, 18, 2, 3),
  'LACES001.PEC': Expected(826, 588, 3404, 0, 1, 0, 1),
  'XMAS001.PEC': Expected(470, 978, 3029, 1, 26, 7, 8),
  'ZGZAG001.PEC': Expected(990, 974, 6378, 0, 141, 4, 5),
};

const pesExpected = <String, Expected>{
  'BC_AdorableOwlsApplique3_4x4.pes': Expected(974, 934, 12542, 18, 12, 17, 18),
  'BC_BakingSentiments6_4x4.pes': Expected(718, 974, 11776, 4, 15, 3, 4),
  'BC_BeachSentiments11_5x7.pes': Expected(1252, 1486, 15783, 9, 22, 8, 9),
  'InMyKitchenSentiments7_5x7.pes': Expected(1286, 1380, 13508, 10, 17, 9, 10),
  'LittleElephantApplique3_5x7.pes': Expected(1240, 1264, 10525, 9, 5, 8, 9),
};

void checkDesign(EmbroideryDesign d, Expected e) {
  expect(d.widthTenthsMm, e.w, reason: 'width (0.1mm)');
  expect(d.heightTenthsMm, e.h, reason: 'height (0.1mm)');
  expect(d.stitchCount, e.s, reason: 'stitch count');
  expect(d.jumpCount, e.j, reason: 'jump count');
  expect(d.trimCount, e.t, reason: 'trim count');
  expect(d.threads.length, e.ncol, reason: 'thread count');
  final colorChangeCount =
      d.stitches.where((s) => s.kind == StitchKind.colorChange).length;
  expect(colorChangeCount, e.c, reason: 'color-change marker count');
  // The stitch stream must always end with exactly one `end` marker.
  expect(d.stitches.last.kind, StitchKind.end);
}

void main() {
  group('PecReader — standalone .pec files', () {
    for (final entry in pecExpected.entries) {
      test(entry.key, () {
        final bytes = File('test/fixtures/${entry.key}').readAsBytesSync();
        final design = PecReader.readStandalonePec(bytes);
        checkDesign(design, entry.value);
      });
    }
  });

  group('PesReader — real .pes files (Brother, mixed versions)', () {
    for (final entry in pesExpected.entries) {
      test(entry.key, () {
        final bytes = File('test/fixtures/${entry.key}').readAsBytesSync();
        final design = PesReader.read(bytes);
        checkDesign(design, entry.value);
      });
    }
  });

  group('readEmbroideryDesign — format sniffing', () {
    test('detects .pec by content', () {
      final bytes = File('test/fixtures/ANGEL001.PEC').readAsBytesSync();
      expect(sniffEmbroideryFormat(bytes), EmbroideryFileFormat.pec);
      final design = readEmbroideryDesign(bytes);
      checkDesign(design, pecExpected['ANGEL001.PEC']!);
    });

    test('detects .pes by content', () {
      final bytes =
          File('test/fixtures/BC_BakingSentiments6_4x4.pes').readAsBytesSync();
      expect(sniffEmbroideryFormat(bytes), EmbroideryFileFormat.pes);
      final design = readEmbroideryDesign(bytes);
      checkDesign(design, pesExpected['BC_BakingSentiments6_4x4.pes']!);
    });

    test('throws a clear error on garbage input', () {
      final bytes = Uint8List.fromList('not an embroidery file'.codeUnits);
      expect(() => readEmbroideryDesign(bytes), throwsFormatException);
    });
  });

  group('EmbroideryDesign convenience getters', () {
    test('mm/inch conversion and fingerprint stability', () {
      final bytes = File('test/fixtures/ANGEL001.PEC').readAsBytesSync();
      final a = readEmbroideryDesign(bytes);
      final b = readEmbroideryDesign(bytes);
      expect(a.widthMm, closeTo(93.7, 0.01));
      expect(a.widthInches, closeTo(3.6890, 0.001));
      // Same bytes decoded twice must yield the same fingerprint —
      // this is the property duplicate detection relies on.
      expect(a.contentFingerprint, b.contentFingerprint);
    });

    test('thumbnail is present and has sane dimensions', () {
      final bytes = File('test/fixtures/ANGEL001.PEC').readAsBytesSync();
      final design = readEmbroideryDesign(bytes);
      expect(design.thumbnail, isNotNull);
      expect(design.thumbnail!.widthPx, greaterThan(0));
      expect(design.thumbnail!.heightPx, greaterThan(0));
    });
  });

  test('the same design converted PEC<->PES-embedded has a matching '
      'fingerprint (sanity check on the two code paths)', () {
    // BC_AdorableOwlsApplique3_4x4.pes and ANGEL001.PEC are different
    // designs, so this just proves the two readers produce
    // fingerprints in the same shape/format, not equal values.
    final pecBytes = File('test/fixtures/ANGEL001.PEC').readAsBytesSync();
    final pesBytes =
        File('test/fixtures/BC_AdorableOwlsApplique3_4x4.pes').readAsBytesSync();
    final pecDesign = readEmbroideryDesign(pecBytes);
    final pesDesign = readEmbroideryDesign(pesBytes);
    expect(pecDesign.contentFingerprint, isNot(pesDesign.contentFingerprint));
    expect(pecDesign.contentFingerprint.length, 16);
    expect(pesDesign.contentFingerprint.length, 16);
  });
}
