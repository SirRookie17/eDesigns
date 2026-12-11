import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:edesigns_reader/edesigns_reader.dart';
import 'package:path/path.dart' as p;

import 'import_models.dart';

const _embroideryExtensions = {'.pec', '.pes'};

/// Walks every file under [sourceRoot], recursively. Unlike the library
/// scanner (which only looks at .pec/.pes files), this includes
/// everything — other embroidery formats like .ART, .DST, .HUS, .JEF,
/// .PCS, .SEW, .VIP that often ship alongside a purchased design are
/// meant to travel into the Master untouched, even though this app
/// doesn't read or index them yet.
///
/// Only .pec/.pes files get decoded and hashed — that's the only work
/// worth doing up front, since only those are checked against the
/// Master for duplicates.
Future<ImportScanResult> scanSourceForImport(String sourceRoot) async {
  final stopwatch = Stopwatch()..start();
  final files = <ImportCandidate>[];

  final root = Directory(sourceRoot);
  if (!root.existsSync()) {
    throw ArgumentError('Source folder does not exist: $sourceRoot');
  }

  for (final entity in root.listSync(recursive: true, followLinks: false)) {
    if (entity is! File) continue;

    final relativeDir = p.relative(p.dirname(entity.path), from: sourceRoot);
    final folderPath = relativeDir == '.' ? const <String>[] : p.split(relativeDir);
    final fileName = p.basename(entity.path);
    final ext = p.extension(entity.path).toLowerCase();
    final modified = (await entity.stat()).modified;

    if (!_embroideryExtensions.contains(ext)) {
      files.add(ImportCandidate(
        absolutePath: entity.path,
        relativeFolderPath: folderPath,
        fileName: fileName,
        fileModifiedAt: modified,
        isEmbroideryFile: false,
      ));
      continue;
    }

    try {
      final bytes = await entity.readAsBytes();
      final format = sniffEmbroideryFormat(bytes);
      if (format == EmbroideryFileFormat.unknown) {
        throw const FormatException('no #PEC0001 or #PES magic string found');
      }
      final design = readEmbroideryDesign(bytes);
      final hash = sha256.convert(bytes).toString();
      files.add(ImportCandidate(
        absolutePath: entity.path,
        relativeFolderPath: folderPath,
        fileName: fileName,
        fileModifiedAt: modified,
        isEmbroideryFile: true,
        format: format == EmbroideryFileFormat.pec ? 'pec' : 'pes',
        sha256: hash,
        contentFingerprint: design.contentFingerprint,
      ));
    } catch (e) {
      // Looked like a PEC/PES file by extension but couldn't be read —
      // still import it as a plain file rather than lose it, just
      // flagged so the screen can tell the person it wasn't checked
      // for duplicates.
      files.add(ImportCandidate(
        absolutePath: entity.path,
        relativeFolderPath: folderPath,
        fileName: fileName,
        fileModifiedAt: modified,
        isEmbroideryFile: false,
        decodeError: '$e',
      ));
    }
  }

  stopwatch.stop();
  return ImportScanResult(files: files, elapsed: stopwatch.elapsed);
}
