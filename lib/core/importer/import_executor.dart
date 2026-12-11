import 'dart:io';

import 'package:edesigns/core/db/app_database.dart';
import 'package:edesigns/core/scanner/library_repository.dart';
import 'package:path/path.dart' as p;

import 'import_models.dart';

/// Runs an import: for every candidate that should be imported (every
/// unmatched file, plus every matched file the person chose to
/// Replace), copies or moves it to its mirrored destination under
/// [masterRoot] — preserving the source's folder structure exactly, so
/// a downloaded `BC_Butterflies_Applique/` folder lands as
/// `<Master>/BC_Butterflies_Applique/` with all its files inside.
///
/// "Replace" means: delete the matched existing Master file first
/// (via [LibraryRepository.deleteFileToTrash], which also cleans up
/// any folder that empties as a result), then import the incoming file
/// normally. The incoming file's own folder placement wins — if it's
/// being re-organized into a new structure, that new structure is what
/// ends up in the Master, not the old file's location.
///
/// After every file is placed, this re-scans the whole Master
/// (`repo.loadLibrary`) once, rather than inserting database rows one
/// at a time — reusing the already-tested scan/upsert logic instead of
/// duplicating it.
Future<ImportSummary> runImport({
  required List<ImportCandidate> candidates,
  required Map<String, bool> replaceDecisions, // key: absolutePath
  required LibraryEntry master,
  required Map<String, FileEntry> matchedMasterFileByPath,
  required bool moveNotCopy,
  required LibraryRepository repo,
}) async {
  var imported = 0;
  var replaced = 0;
  var skipped = 0;
  final failures = <String>[];

  for (final candidate in candidates) {
    final matched = matchedMasterFileByPath[candidate.absolutePath];
    final willReplace = matched != null && replaceDecisions[candidate.absolutePath] == true;
    final isSkippedDuplicate = matched != null && !willReplace;

    if (isSkippedDuplicate) {
      skipped++;
      continue;
    }

    try {
      if (willReplace) {
        await repo.deleteFileToTrash(matched);
        replaced++;
      }

      final destPath = p.joinAll([
        master.rootPath,
        ...candidate.relativeFolderPath,
        candidate.fileName,
      ]);
      await _placeFile(candidate.absolutePath, destPath, moveNotCopy: moveNotCopy);
      imported++;
    } catch (e) {
      failures.add('${candidate.fileName}: $e');
    }
  }

  await repo.loadLibrary(master.rootPath);

  return ImportSummary(
    imported: imported,
    replaced: replaced,
    skipped: skipped,
    failures: failures,
  );
}

/// Moves a redundant within-source duplicate into a `.eDesigns Trash`
/// folder inside the source itself, mirroring its relative path — the
/// source-side equivalent of [LibraryRepository.deleteFileToTrash].
/// Only meaningful in move mode: in copy mode the source is never
/// touched, so a redundant file there simply isn't copied, and this
/// function shouldn't be called at all.
Future<void> trashRedundantSourceFile(String sourceRoot, String absolutePath) async {
  final relative = p.relative(absolutePath, from: sourceRoot);
  var dest = p.join(sourceRoot, '.eDesigns Trash', relative);

  if (File(dest).existsSync()) {
    final stamp = DateTime.now().microsecondsSinceEpoch;
    final ext = p.extension(dest);
    final base = dest.substring(0, dest.length - ext.length);
    dest = '$base.$stamp$ext';
  }

  await Directory(p.dirname(dest)).create(recursive: true);
  final source = File(absolutePath);
  try {
    await source.rename(dest);
  } on FileSystemException {
    await source.copy(dest);
    await source.delete();
  }
}

Future<void> _placeFile(String sourcePath, String destPath, {required bool moveNotCopy}) async {
  var dest = destPath;
  if (File(dest).existsSync()) {
    // Unexpected name collision at the destination (not caught by the
    // duplicate check, e.g. a non-embroidery file happens to share a
    // name) — disambiguate rather than silently overwrite.
    final stamp = DateTime.now().microsecondsSinceEpoch;
    final ext = p.extension(dest);
    final base = dest.substring(0, dest.length - ext.length);
    dest = '$base.$stamp$ext';
  }

  await Directory(p.dirname(dest)).create(recursive: true);
  final source = File(sourcePath);

  if (moveNotCopy) {
    try {
      await source.rename(dest);
    } on FileSystemException {
      await source.copy(dest);
      await source.delete();
    }
  } else {
    await source.copy(dest);
  }
}

/// After a move-mode import, removes any subfolder under [sourceRoot]
/// that's now empty — walking bottom-up so a chain of nested empty
/// folders is fully cleaned up, not just the innermost one. Never
/// deletes [sourceRoot] itself, even if it ends up empty, since that
/// was a folder the person explicitly chose (possibly a drive root or
/// a NAS mount point) rather than something the app should remove on
/// its own judgment.
void cleanupEmptySourceFolders(String sourceRoot) {
  const ignorable = {'.DS_Store', 'Thumbs.db'};

  bool cleanup(Directory dir, {required bool isRoot}) {
    var hasRealContent = false;
    for (final entity in dir.listSync()) {
      if (entity is Directory) {
        final childIsEmpty = cleanup(entity, isRoot: false);
        if (!childIsEmpty) hasRealContent = true;
      } else {
        final name = p.basename(entity.path);
        if (ignorable.contains(name)) {
          try {
            entity.deleteSync();
          } catch (_) {
            // Not worth failing the whole cleanup over a stray junk file.
          }
        } else {
          hasRealContent = true;
        }
      }
    }
    if (!hasRealContent && !isRoot) {
      try {
        dir.deleteSync();
        return true;
      } catch (_) {
        return false;
      }
    }
    return !hasRealContent;
  }

  final root = Directory(sourceRoot);
  if (root.existsSync()) cleanup(root, isRoot: true);
}
