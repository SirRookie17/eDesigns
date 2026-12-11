import 'dart:io';
import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;

import '../db/app_database.dart';
import 'library_scanner.dart';
import 'scan_models.dart';

class LibraryRepository {
  final AppDatabase db;
  LibraryRepository(this.db);

  /// Moves [file] into an app-managed trash folder inside its library
  /// root (`<libraryRoot>/.eDesigns Trash/<relative path>`), removes its
  /// database row, and deletes any folder that becomes empty as a
  /// result — walking up toward the library root, per the spec's
  /// "auto-delete emptied folders" requirement.
  ///
  /// This deliberately does NOT use the real OS Trash/Recycle Bin —
  /// doing that reliably cross-platform needs a plugin with native
  /// code (there's no pure-Dart API for it), which is more than this
  /// step needs. Files land in a plain folder you can inspect or empty
  /// yourself; upgrading to real OS-trash behavior later is a
  /// self-contained change to just this method.
  Future<void> deleteFileToTrash(FileEntry file) async {
    final library = await (db.select(db.libraryEntries)
      ..where((l) => l.id.equals(file.libraryId)))
        .getSingle();

    final relativePath = p.relative(file.absolutePath, from: library.rootPath);
    final trashRoot = p.join(library.rootPath, '.eDesigns Trash');
    var dest = p.join(trashRoot, relativePath);

    if (File(dest).existsSync()) {
      // Name collision inside trash — disambiguate rather than
      // silently overwrite an earlier deletion.
      final stamp = DateTime.now().microsecondsSinceEpoch;
      final ext = p.extension(dest);
      final base = dest.substring(0, dest.length - ext.length);
      dest = '$base.$stamp$ext';
    }

    await Directory(p.dirname(dest)).create(recursive: true);
    final source = File(file.absolutePath);
    try {
      await source.rename(dest);
    } on FileSystemException {
      // rename() fails across filesystem/volume boundaries — fall back
      // to copy-then-delete, which always works.
      await source.copy(dest);
      await source.delete();
    }

    await (db.delete(db.fileEntries)..where((f) => f.id.equals(file.id))).go();

    if (file.folderId != null) {
      await _deleteFolderIfEmpty(file.folderId!, library.rootPath);
    }
  }

  Future<void> _deleteFolderIfEmpty(int folderId, String libraryRootPath) async {
    final folder = await (db.select(db.folderEntries)
      ..where((f) => f.id.equals(folderId)))
        .getSingleOrNull();
    if (folder == null) return;

    final remainingFiles = await (db.select(db.fileEntries)
      ..where((f) => f.folderId.equals(folderId)))
        .get();
    final remainingSubfolders = await (db.select(db.folderEntries)
      ..where((f) => f.parentFolderId.equals(folderId)))
        .get();
    if (remainingFiles.isNotEmpty || remainingSubfolders.isNotEmpty) return;

    final dir = Directory(p.join(libraryRootPath, folder.relativePath));
    if (dir.existsSync() && _isEffectivelyEmpty(dir)) {
      await dir.delete(recursive: true);
    }
    await (db.delete(db.folderEntries)..where((f) => f.id.equals(folderId))).go();

    if (folder.parentFolderId != null) {
      await _deleteFolderIfEmpty(folder.parentFolderId!, libraryRootPath);
    }
  }

  /// A folder still counts as empty even if OS junk files like
  /// .DS_Store or Thumbs.db are sitting in it.
  bool _isEffectivelyEmpty(Directory dir) {
    const ignorable = {'.DS_Store', 'Thumbs.db'};
    return dir.listSync().every((e) => ignorable.contains(p.basename(e.path)));
  }
  /// Loads (or re-scans) a library rooted at [rootPath]. Creates the
  /// LibraryEntries row if it doesn't exist yet (matched by rootPath,
  /// so pointing the app at the same folder twice updates it rather
  /// than duplicating it), then walks the folder tree and upserts
  /// every file found.
  ///
  /// Returns the [ScanResult] as-is so the caller can show a "N files
  /// found, M failed to read" summary and, later, hand [ScanResult] to
  /// the duplicate-detection step (not built yet) before deciding what
  /// to do with any duplicates found *across* libraries.
  Future<ScanResult> loadLibrary(String rootPath, {String? displayName}) async {
    final result = await _scan(rootPath);

    final libraryId = await db.transaction(() async {
      final id = await _upsertLibrary(rootPath, displayName);
      await _upsertFilesAndFolders(libraryId: id, scan: result);
      return id;
    });

    await (db.update(db.libraryEntries)..where((l) => l.id.equals(libraryId)))
        .write(LibraryEntriesCompanion(lastScannedAt: Value(DateTime.now())));

    return result;
  }

  Future<ScanResult> _scan(String rootPath) => Future(() => scanLibrarySync(rootPath));

  Future<int> _upsertLibrary(String rootPath, String? displayName) async {
    final existing = await (db.select(db.libraryEntries)
          ..where((l) => l.rootPath.equals(rootPath)))
        .getSingleOrNull();
    if (existing != null) return existing.id;

    return db.into(db.libraryEntries).insert(
          LibraryEntriesCompanion.insert(
            name: displayName ?? p.basename(rootPath),
            rootPath: rootPath,
            driveLabel: driveLabelForPath(rootPath),
          ),
        );
  }

  Future<void> _upsertFilesAndFolders({
    required int libraryId,
    required ScanResult scan,
  }) async {
    // folderPath (e.g. ["Animals","Birds"]) -> folder row id, built up
    // as we go so a folder is only inserted once even if many files
    // share it.
    final folderIdCache = <String, int>{};

    Future<int?> ensureFolder(List<String> folderPath) async {
      if (folderPath.isEmpty) return null;
      final relativePath = p.joinAll(folderPath);
      final cached = folderIdCache[relativePath];
      if (cached != null) return cached;

      final parentId = await ensureFolder(
          folderPath.sublist(0, folderPath.length - 1));

      final existing = await (db.select(db.folderEntries)
            ..where((f) =>
                f.libraryId.equals(libraryId) &
                f.relativePath.equals(relativePath)))
          .getSingleOrNull();

      final id = existing?.id ??
          await db.into(db.folderEntries).insert(
                FolderEntriesCompanion.insert(
                  libraryId: libraryId,
                  parentFolderId: Value(parentId),
                  name: folderPath.last,
                  relativePath: relativePath,
                ),
              );
      folderIdCache[relativePath] = id;
      return id;
    }

    for (final file in scan.files) {
      final folderId = await ensureFolder(file.folderPath);

      final companion = FileEntriesCompanion.insert(
        libraryId: libraryId,
        folderId: Value(folderId),
        fileName: file.fileName,
        absolutePath: file.absolutePath,
        format: file.format,
        sizeBytes: file.sizeBytes,
        sha256: file.sha256,
        contentFingerprint: file.contentFingerprint,
        widthTenthsMm: Value(file.widthTenthsMm),
        heightTenthsMm: Value(file.heightTenthsMm),
        stitchCount: Value(file.stitchCount),
        threadCount: Value(file.threadCount),
        fileModifiedAt: file.fileModifiedAt,
        scannedAt: DateTime.now(),
      );

      // Upsert keyed on absolutePath (not the autoincrement id) — a
      // rescan should update the existing row for a file it's seen
      // before, not insert a duplicate.
      await db.into(db.fileEntries).insert(
            companion,
            onConflict: DoUpdate((old) => companion,
                target: [db.fileEntries.absolutePath]),
          );
    }
  }

  /// Requirement 3: exactly one library is the Master Library.
  /// Clears the flag on every other library in the same transaction so
  /// the "at most one master" rule can't be violated by a race.
  Future<void> setMasterLibrary(int libraryId) {
    return db.transaction(() async {
      await db.update(db.libraryEntries).write(
            const LibraryEntriesCompanion(isMaster: Value(false)),
          );
      await (db.update(db.libraryEntries)..where((l) => l.id.equals(libraryId)))
          .write(const LibraryEntriesCompanion(isMaster: Value(true)));
    });
  }

  Future<LibraryEntry?> getMasterLibrary() {
    return (db.select(db.libraryEntries)..where((l) => l.isMaster.equals(true)))
        .getSingleOrNull();
  }

  Future<List<LibraryEntry>> getAllLibraries() => db.select(db.libraryEntries).get();
}
