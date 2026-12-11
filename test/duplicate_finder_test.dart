import 'package:test/test.dart';

// Adjust this import if your package name differs from 'edesigns'.
import 'package:edesigns/core/duplicates/duplicate_finder.dart';

DuplicateCandidate _c({
  required int id,
  String path = '/lib/a.pec',
  String name = 'a.pec',
  String format = 'pec',
  required String sha,
  required String fp,
  DateTime? modified,
  int depth = 0,
}) {
  return DuplicateCandidate(
    id: id,
    absolutePath: path,
    fileName: name,
    format: format,
    sha256: sha,
    contentFingerprint: fp,
    fileModifiedAt: modified ?? DateTime(2024, 1, 1),
    folderDepth: depth,
  );
}

void main() {
  test('no duplicates when everything is unique', () {
    final files = [
      _c(id: 1, sha: 'a', fp: 'fa'),
      _c(id: 2, sha: 'b', fp: 'fb'),
      _c(id: 3, sha: 'c', fp: 'fc'),
    ];
    expect(findDuplicateGroups(files), isEmpty);
  });

  test('two files with identical bytes form one identicalBytes group', () {
    final files = [
      _c(id: 1, sha: 'x', fp: 'fx', name: 'copy1.pec'),
      _c(id: 2, sha: 'x', fp: 'fx', name: 'copy2.pec'),
    ];
    final groups = findDuplicateGroups(files);
    expect(groups, hasLength(1));
    expect(groups.single.matchType, DuplicateMatchType.identicalBytes);
    expect(groups.single.files.map((f) => f.id), containsAll([1, 2]));
  });

  test('same fingerprint but different bytes is sameDesignContent', () {
    final files = [
      _c(id: 1, sha: 'x', fp: 'shared', format: 'pec', name: 'a.pec'),
      _c(id: 2, sha: 'y', fp: 'shared', format: 'pes', name: 'a.pes'),
    ];
    final groups = findDuplicateGroups(files);
    expect(groups, hasLength(1));
    expect(groups.single.matchType, DuplicateMatchType.sameDesignContent);
  });

  test('transitive chain merges into a single group via union-find', () {
    // A and B share a hash; B and C share only a fingerprint.
    // All three must end up in ONE group, not two.
    final files = [
      _c(id: 1, sha: 'hashAB', fp: 'fpA'),
      _c(id: 2, sha: 'hashAB', fp: 'fpBC'),
      _c(id: 3, sha: 'hashC', fp: 'fpBC'),
    ];
    final groups = findDuplicateGroups(files);
    expect(groups, hasLength(1));
    expect(groups.single.files.map((f) => f.id).toSet(), {1, 2, 3});
    // Not every file shares one hash, so this must be sameDesignContent.
    expect(groups.single.matchType, DuplicateMatchType.sameDesignContent);
  });

  test('unrelated duplicate pairs produce separate groups', () {
    final files = [
      _c(id: 1, sha: 'g1', fp: 'g1f'),
      _c(id: 2, sha: 'g1', fp: 'g1f'),
      _c(id: 3, sha: 'g2', fp: 'g2f'),
      _c(id: 4, sha: 'g2', fp: 'g2f'),
      _c(id: 5, sha: 'unique', fp: 'uniquef'),
    ];
    final groups = findDuplicateGroups(files);
    expect(groups, hasLength(2));
  });

  group('suggested keep heuristic', () {
    test('prefers the shallower folder depth', () {
      final files = [
        _c(id: 1, sha: 'x', fp: 'x', depth: 3, name: 'deep.pec'),
        _c(id: 2, sha: 'x', fp: 'x', depth: 0, name: 'shallow.pec'),
      ];
      final group = findDuplicateGroups(files).single;
      expect(group.suggestedKeepId, 2);
    });

    test('prefers .pes over .pec at equal depth', () {
      final files = [
        _c(id: 1, sha: 'x', fp: 'shared', format: 'pec', depth: 0),
        _c(id: 2, sha: 'y', fp: 'shared', format: 'pes', depth: 0),
      ];
      final group = findDuplicateGroups(files).single;
      expect(group.suggestedKeepId, 2);
    });

    test('prefers the earlier modification date as a final tiebreak', () {
      final files = [
        _c(id: 1, sha: 'x', fp: 'x', depth: 0, format: 'pec',
            modified: DateTime(2024, 6, 1)),
        _c(id: 2, sha: 'x', fp: 'x', depth: 0, format: 'pec',
            modified: DateTime(2023, 1, 1)),
      ];
      final group = findDuplicateGroups(files).single;
      expect(group.suggestedKeepId, 2);
    });

    test('filesToDelete excludes only the suggested keep', () {
      final files = [
        _c(id: 1, sha: 'x', fp: 'x', depth: 0, name: 'keep.pec'),
        _c(id: 2, sha: 'x', fp: 'x', depth: 1, name: 'dup1.pec'),
        _c(id: 3, sha: 'x', fp: 'x', depth: 2, name: 'dup2.pec'),
      ];
      final group = findDuplicateGroups(files).single;
      expect(group.suggestedKeepId, 1);
      expect(group.filesToDelete.map((f) => f.id), containsAll([2, 3]));
      expect(group.filesToDelete, hasLength(2));
    });
  });
}
