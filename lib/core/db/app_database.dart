import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

/// Layer 2 of the spec's hierarchy (Drive > Library > Folder > File).
/// One row per loaded library — a folder tree the user pointed the app
/// at. [driveLabel] captures layer 1 (which physical/network drive it
/// lives on), derived from the root path at load time.
class LibraryEntries extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Display name — defaults to the folder name, editable by the user.
  TextColumn get name => text()();

  /// Absolute path to the library's root folder. Unique: loading the
  /// same folder twice should update the existing library, not create
  /// a second one.
  TextColumn get rootPath => text().unique()();

  /// Which drive/volume this library's root sits on (e.g. "Macintosh
  /// HD", "EDESIGNS", or a Windows drive letter/UNC share). Used to
  /// group libraries by drive in the by-library tree view.
  TextColumn get driveLabel => text()();

  /// Requirement 3: exactly one library can be the Master Library.
  /// Enforced in application code (see LibraryRepository.setMaster),
  /// not at the schema level, since drift doesn't have a clean way to
  /// express "at most one row where this is true."
  BoolColumn get isMaster => boolean().withDefault(const Constant(false))();

  DateTimeColumn get lastScannedAt => dateTime().nullable()();

}

/// Layer 3: a folder inside a library. Self-referencing via
/// [parentFolderId] so arbitrarily deep subfolder nesting (folders,
/// subfolders, subfolders of subfolders...) is just a tree, not a
/// fixed number of levels.
class FolderEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get libraryId =>
      integer().references(LibraryEntries, #id, onDelete: KeyAction.cascade)();
  IntColumn get parentFolderId => integer()
      .nullable()
      .references(FolderEntries, #id, onDelete: KeyAction.cascade)();

  /// Just this folder's own name (e.g. "Birds"), not the full path —
  /// the full path is reconstructed by walking parentFolderId when
  /// needed, so a folder rename only touches one row.
  TextColumn get name => text()();

  /// Folder path relative to the library root (e.g. "Animals/Birds").
  /// Stored denormalized alongside the parent-pointer chain purely as
  /// a fast lookup key during scanning (checking "does this folder
  /// already exist" by path beats walking parent pointers for every
  /// file), not as the source of truth for the tree structure.
  TextColumn get relativePath => text()();

  @override
  List<Set<Column>> get uniqueKeys => [
        {libraryId, relativePath},
      ];
}

/// Layer 4: a single design file.
class FileEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get libraryId =>
      integer().references(LibraryEntries, #id, onDelete: KeyAction.cascade)();

  /// Null when the file sits directly in the library root, with no
  /// subfolder.
  IntColumn get folderId => integer()
      .nullable()
      .references(FolderEntries, #id, onDelete: KeyAction.cascade)();

  TextColumn get fileName => text()();

  /// Full absolute path. Unique, and the natural key for "is this file
  /// already in the database" during a rescan.
  TextColumn get absolutePath => text().unique()();

  /// 'pec' or 'pes' — from content sniffing at scan time, not the file
  /// extension (a library can have a misnamed file).
  TextColumn get format => text()();

  IntColumn get sizeBytes => integer()();

  /// SHA-256 of the raw file bytes. Two files with the same hash are
  /// byte-identical — the simplest, strongest duplicate signal.
  TextColumn get sha256 => text()();

  /// EmbroideryDesign.contentFingerprint — catches "the same design,
  /// re-saved or converted" even when the bytes differ (e.g. a PEC and
  /// a PES version of the same embroidery). Complements sha256 rather
  /// than replacing it.
  TextColumn get contentFingerprint => text()();

  IntColumn get widthTenthsMm => integer().nullable()();
  IntColumn get heightTenthsMm => integer().nullable()();
  IntColumn get stitchCount => integer().nullable()();
  IntColumn get threadCount => integer().nullable()();

  /// The file's own last-modified time on disk (for "which copy is
  /// newer" during duplicate resolution later).
  DateTimeColumn get fileModifiedAt => dateTime()();

  DateTimeColumn get scannedAt => dateTime()();
}

@DriftDatabase(
  tables: [
    LibraryEntries,
    FileEntries,
    Projects,
    ProjectDesigns,
    QueueEntries,
  ],
)

class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  /// For tests: an in-memory database that doesn't touch disk.
  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 2;


}

QueryExecutor _openConnection() {
  // drift_flutter picks the right storage location per platform
  // automatically (Application Support on macOS, %APPDATA% on
  // Windows) — nothing to configure per-OS here.
  return driftDatabase(name: 'edesigns');
}
class Projects extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class ProjectDesigns extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get projectId =>
      integer().references(Projects, #id, onDelete: KeyAction.cascade)();
  IntColumn get fileEntryId =>
      integer().references(FileEntries, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get addedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<Set<Column>> get uniqueKeys => [
    {projectId, fileEntryId},
  ];
}

class QueueEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get fileEntryId =>
      integer().references(FileEntries, #id, onDelete: KeyAction.cascade)();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  TextColumn get status => text().withDefault(const Constant('pending'))();
  DateTimeColumn get queuedAt => dateTime().withDefault(currentDateAndTime)();
}