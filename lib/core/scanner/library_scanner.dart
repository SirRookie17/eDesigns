// import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:edesigns_reader/edesigns_reader.dart';
import 'package:path/path.dart' as p;

import 'scan_models.dart';

/// Recognized file extensions, checked case-insensitively. This is a
/// fast pre-filter only — the actual format is always confirmed by
/// content sniffing (see [readEmbroideryDesign]), so a misnamed file
/// (e.g. a real .pec saved with a .pes extension) still decodes
/// correctly. Files with neither extension are skipped entirely,
/// rather than sniffed, so a library full of unrelated files (photos,
/// PDFs, etc.) doesn't slow the scan down opening every single one.
const _recognizedExtensions = {'.pec', '.pes'};

/// Scans [libraryRootPath] recursively and returns every PEC/PES file
/// found, decoded and hashed. Intended to be run via [Isolate.run] (see
/// [scanLibraryInBackground]) so a library of a few thousand files
/// doesn't freeze the UI.
///
/// This function itself has no isolate-specific code in it — it's a
/// plain, testable function you can also call directly on the main
/// isolate in a unit test.
ScanResult scanLibrarySync(String libraryRootPath) {
  final stopwatch = Stopwatch()..start();
  final files = <ScannedFile>[];
  final failures = <ScanFailure>[];

  final root = Directory(libraryRootPath);
  if (!root.existsSync()) {
    throw ArgumentError('Library root does not exist: $libraryRootPath');
  }

  for (final entity in root.listSync(recursive: true, followLinks: false)) {
    if (entity is! File) continue;

    final ext = p.extension(entity.path).toLowerCase();
    if (!_recognizedExtensions.contains(ext)) continue;

    try {
      final scanned = _scanOneFile(entity, libraryRootPath);
      files.add(scanned);
    } catch (e) {
      failures.add(ScanFailure(absolutePath: entity.path, reason: '$e'));
    }
  }

  stopwatch.stop();
  return ScanResult(files: files, failures: failures, elapsed: stopwatch.elapsed);
}

ScannedFile _scanOneFile(File file, String libraryRootPath) {
  final Uint8List bytes = file.readAsBytesSync();
  final format = sniffEmbroideryFormat(bytes);
  if (format == EmbroideryFileFormat.unknown) {
    throw const FormatException(
        'File has a .pec/.pes extension but its content is neither '
        '(no #PEC0001 or #PES magic string found)');
  }

  final design = readEmbroideryDesign(bytes);
  final sha = sha256.convert(bytes).toString();
  final stat = file.statSync();

  final relativeDir = p.relative(p.dirname(file.path), from: libraryRootPath);
  final folderPath = relativeDir == '.'
      ? const <String>[]
      : p.split(relativeDir);

  return ScannedFile(
    absolutePath: file.path,
    folderPath: folderPath,
    fileName: p.basename(file.path),
    format: format == EmbroideryFileFormat.pec ? 'pec' : 'pes',
    sizeBytes: bytes.length,
    sha256: sha,
    contentFingerprint: design.contentFingerprint,
    widthTenthsMm: design.widthTenthsMm,
    heightTenthsMm: design.heightTenthsMm,
    stitchCount: design.stitchCount,
    threadCount: design.threads.length,
    fileModifiedAt: stat.modified,
  );
}

/// Derives the layer-1 "Drive" label from a library's root path.
///
/// - macOS: a path under `/Volumes/<name>` uses that volume's name;
///   anything else is treated as the boot drive.
/// - Windows: a `C:\...` style path uses the drive letter; a
///   `\\server\share\...` UNC path uses the server/share as the label.
///
/// This is a best-effort convenience for grouping libraries in the UI,
/// not a filesystem-verified drive identity — it's fine if the user
/// edits a library's drive label by hand later (e.g. after physically
/// relabeling a USB drive).
String driveLabelForPath(String absolutePath) {
  if (Platform.isWindows) {
    if (absolutePath.startsWith(r'\\')) {
      final parts = absolutePath.substring(2).split(r'\');
      if (parts.length >= 2) return r'\\' '${parts[0]}\\${parts[1]}';
    }
    final match = RegExp(r'^([A-Za-z]):').firstMatch(absolutePath);
    if (match != null) return '${match.group(1)!.toUpperCase()}:';
    return 'Local Disk';
  }

  // macOS / other POSIX.
  const volumesPrefix = '/Volumes/';
  if (absolutePath.startsWith(volumesPrefix)) {
    final rest = absolutePath.substring(volumesPrefix.length);
    final slash = rest.indexOf('/');
    return slash == -1 ? rest : rest.substring(0, slash);
  }
  return 'Macintosh HD';
}

/// Utility used by the "warn about duplicate folders" step later:
/// groups [files] by [ScannedFile.sha256] and returns only the groups
/// with more than one file. Kept here (rather than in the duplicate-
/// resolution feature, not yet built) since it's a one-line query the
/// scanner's own tests can exercise now.
Map<String, List<ScannedFile>> groupExactDuplicates(List<ScannedFile> files) {
  final byHash = <String, List<ScannedFile>>{};
  for (final f in files) {
    byHash.putIfAbsent(f.sha256, () => []).add(f);
  }
  byHash.removeWhere((_, group) => group.length < 2);
  return byHash;
}
