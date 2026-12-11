import 'dart:typed_data';

import 'models.dart';
import 'pec_reader.dart';
import 'pes_reader.dart';

enum EmbroideryFileFormat { pec, pes, unknown }

/// Looks at the file's own bytes rather than its extension — a design
/// library can contain a `.pec` file that's really a `.pes` underneath,
/// or vice versa, and the scanner should trust the content.
EmbroideryFileFormat sniffEmbroideryFormat(Uint8List bytes) {
  if (bytes.length < 8) return EmbroideryFileFormat.unknown;
  final magic = String.fromCharCodes(bytes.sublist(0, 8));
  if (magic == '#PEC0001') return EmbroideryFileFormat.pec;
  if (magic.startsWith('#PES')) return EmbroideryFileFormat.pes;
  return EmbroideryFileFormat.unknown;
}

/// Reads a `.pec` or `.pes` file's bytes and returns the decoded design,
/// regardless of which format it turns out to be. This is the function
/// the file scanner and preview screen should call — they shouldn't
/// need to know which format a given file is.
EmbroideryDesign readEmbroideryDesign(Uint8List bytes) {
  switch (sniffEmbroideryFormat(bytes)) {
    case EmbroideryFileFormat.pec:
      return PecReader.readStandalonePec(bytes);
    case EmbroideryFileFormat.pes:
      return PesReader.read(bytes);
    case EmbroideryFileFormat.unknown:
      throw FormatException(
          'Not a recognized PEC or PES file (no #PEC0001 or #PES magic '
          'string at the start of the file).');
  }
}
