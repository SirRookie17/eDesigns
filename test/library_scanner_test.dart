import 'dart:io';

import 'package:drift/native.dart';
import 'package:edesigns/core/db/app_database.dart';
import 'package:edesigns/core/scanner/library_repository.dart';
import 'package:edesigns/core/scanner/library_scanner.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

/// Builds a temp folder shaped like a small real library:
///
/// tempRoot/
///   ANGEL001.PEC
///   Birds/
///     BIRD001.PEC
///     BIRDS001.PEC
///   Sentiments/
///     Baking/
///       BC_BakingSentiments6_4x4.pes
///
/// using real fixture bytes copied from edesigns_reader's test fixtures,
/// so decoding is exercised against real files, not synthetic ones.
Directory buildSampleLibrary() {
  final fixturesDir = Directory(p.join(
    Directory.current.path,
    '..',
    'edesigns_reader',
    'test',
    'fixtures',
  ));
  if (!fixturesDir.existsSync()) {
    throw StateError(
        'Expected edesigns_reader/test/fixtures next to this project at '
        '${fixturesDir.path} — adjust the path in this test if your '
        'folder layout differs.');
  }

  final tempRoot = Directory.systemTemp.createTempSync('edesigns_scan_test_');

  void copyFixture(String name, List<String> intoSubfolders) {
    final dest = Directory(p.joinAll([tempRoot.path, ...intoSubfolders]))
      ..createSync(recursive: true);
    File(p.join(fixturesDir.path, name))
        .copySync(p.join(dest.path, name));
  }

  copyFixture('ANGEL001.PEC', []);
  copyFixture('BIRD001.PEC', ['Birds']);
  copyFixture('BIRDS001.PEC', ['Birds']);
  copyFixture('BC_BakingSentiments6_4x4.pes', ['Sentiments', 'Baking']);

  return tempRoot;
}

void main() {
  late Directory sampleLibrary;

  setUp(() {
    sampleLibrary = buildSampleLibrary();
  });

  tearDown(() {
    sampleLibrary.deleteSync(recursive: true);
  });

  group('scanLibrarySync', () {
    test('finds all four files with correct formats and folder paths', () {
      final result = scanLibrarySync(sampleLibrary.path);

      expect(result.failures, isEmpty);
      expect(result.files, hasLength(4));

      final byName = {for (final f in result.files) f.fileName: f};

      expect(byName['ANGEL001.PEC']!.folderPath, isEmpty);
      expect(byName['ANGEL001.PEC']!.format, 'pec');

      expect(byName['BIRD001.PEC']!.folderPath, ['Birds']);
      expect(byName['BIRDS001.PEC']!.folderPath, ['Birds']);

      expect(byName['BC_BakingSentiments6_4x4.pes']!.folderPath,
          ['Sentiments', 'Baking']);
      expect(byName['BC_BakingSentiments6_4x4.pes']!.format, 'pes');

      // Sanity check the decoded fields made it through, using the same
      // expected values validated against the reader's own test suite.
      expect(byName['ANGEL001.PEC']!.widthTenthsMm, 937);
      expect(byName['ANGEL001.PEC']!.stitchCount, 15541);
      expect(byName['ANGEL001.PEC']!.threadCount, 14);
    });

    test('throws a clear error for a non-existent root', () {
      expect(
        () => scanLibrarySync('/definitely/not/a/real/path/xyz'),
        throwsArgumentError,
      );
    });

    test('groupExactDuplicates finds a byte-identical copy', () {
      // Duplicate ANGEL001 into a second folder.
      final dupDir = Directory(p.join(sampleLibrary.path, 'Copy'))
        ..createSync();
      File(p.join(sampleLibrary.path, 'ANGEL001.PEC'))
          .copySync(p.join(dupDir.path, 'ANGEL001_copy.PEC'));

      final result = scanLibrarySync(sampleLibrary.path);
      final dupGroups = groupExactDuplicates(result.files);

      expect(dupGroups, hasLength(1));
      final group = dupGroups.values.single;
      expect(group.map((f) => f.fileName),
          containsAll(['ANGEL001.PEC', 'ANGEL001_copy.PEC']));
    });
  });

  group('driveLabelForPath', () {
    test('macOS /Volumes path uses the volume name', () {
      expect(driveLabelForPath('/Volumes/EDESIGNS/Library1/foo.pec'),
          'EDESIGNS');
    });

    test('macOS internal path falls back to Macintosh HD', () {
      expect(driveLabelForPath('/Users/eliut/Library1/foo.pec'),
          'Macintosh HD');
    });
  });

  group('LibraryRepository (in-memory drift database)', () {
    late AppDatabase db;
    late LibraryRepository repo;

    setUp(() {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      repo = LibraryRepository(db);
    });

    tearDown(() => db.close());

    test('loadLibrary creates the library, folders, and files', () async {
      final result = await repo.loadLibrary(sampleLibrary.path,
          displayName: 'Test Library');
      expect(result.files, hasLength(4));

      final libraries = await repo.getAllLibraries();
      expect(libraries, hasLength(1));
      expect(libraries.single.name, 'Test Library');

      final files = await db.select(db.fileEntries).get();
      expect(files, hasLength(4));

      final folders = await db.select(db.folderEntries).get();
      // "Birds", "Sentiments", "Sentiments/Baking" = 3 folder rows.
      expect(folders, hasLength(3));
    });

    test('re-loading the same root updates rather than duplicates', () async {
      await repo.loadLibrary(sampleLibrary.path);
      await repo.loadLibrary(sampleLibrary.path);

      final libraries = await repo.getAllLibraries();
      expect(libraries, hasLength(1));

      final files = await db.select(db.fileEntries).get();
      expect(files, hasLength(4));
    });

    test('setMasterLibrary allows only one master at a time', () async {
      await repo.loadLibrary(sampleLibrary.path, displayName: 'Lib A');

      final otherRoot =
          Directory.systemTemp.createTempSync('edesigns_scan_test_b_');
      addTearDown(() => otherRoot.deleteSync(recursive: true));
      File(p.join(sampleLibrary.path, 'ANGEL001.PEC'))
          .copySync(p.join(otherRoot.path, 'ANGEL001.PEC'));
      await repo.loadLibrary(otherRoot.path, displayName: 'Lib B');

      final libs = await repo.getAllLibraries();
      final libA = libs.firstWhere((l) => l.name == 'Lib A');
      final libB = libs.firstWhere((l) => l.name == 'Lib B');

      await repo.setMasterLibrary(libA.id);
      expect((await repo.getMasterLibrary())?.name, 'Lib A');

      await repo.setMasterLibrary(libB.id);
      expect((await repo.getMasterLibrary())?.name, 'Lib B');

      final all = await repo.getAllLibraries();
      expect(all.where((l) => l.isMaster), hasLength(1));
    });
  });
}
