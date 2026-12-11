/// A minimal, format-agnostic view of one file, just enough to detect
/// and rank duplicates. Deliberately not the drift-generated FileEntry
/// class, so this file has zero Flutter/drift dependency and can be
/// tested with plain `dart test`, no Flutter SDK required.
class DuplicateCandidate {
  final int id;
  final String absolutePath;
  final String fileName;
  final String format; // 'pec' or 'pes'
  final String sha256;
  final String contentFingerprint;
  final DateTime fileModifiedAt;

  /// Number of folders between the library root and this file. A file
  /// sitting directly in the library root is depth 0.
  final int folderDepth;

  const DuplicateCandidate({
    required this.id,
    required this.absolutePath,
    required this.fileName,
    required this.format,
    required this.sha256,
    required this.contentFingerprint,
    required this.fileModifiedAt,
    required this.folderDepth,
  });
}

enum DuplicateMatchType {
  /// Every file in the group is byte-for-byte identical.
  identicalBytes,

  /// The files decode to the same design (same stitches and thread
  /// sequence) but aren't byte-identical — e.g. the same design saved
  /// once as .pec and once as .pes, or re-saved by different software.
  sameDesignContent,
}

class DuplicateGroup {
  final DuplicateMatchType matchType;
  final List<DuplicateCandidate> files;

  /// The id of the file this tool suggests keeping. Always present and
  /// always one of [files]' ids — never null, so the UI always has a
  /// pre-selected choice and the person only has to act when they
  /// disagree with it.
  final int suggestedKeepId;

  const DuplicateGroup({
    required this.matchType,
    required this.files,
    required this.suggestedKeepId,
  });

  List<DuplicateCandidate> get filesToDelete =>
      files.where((f) => f.id != suggestedKeepId).toList();
}

/// Finds every group of duplicate files among [candidates].
///
/// Two files are considered duplicates if they share a [sha256] (exact
/// byte match) OR a [contentFingerprint] (same design content). This
/// uses union-find so that if file A matches file B by hash and file B
/// matches file C by fingerprint, all three land in one group rather
/// than two separate ones — a real scenario when a design exists as a
/// PEC original, a re-saved PEC, and a converted PES all together.
///
/// A group's [DuplicateGroup.matchType] is [DuplicateMatchType.identicalBytes]
/// only when every file in it shares the exact same sha256; otherwise
/// it's [DuplicateMatchType.sameDesignContent], since at least one pair
/// in the group is "same design, different bytes."
List<DuplicateGroup> findDuplicateGroups(List<DuplicateCandidate> candidates) {
  final n = candidates.length;
  if (n < 2) return const [];

  final parent = List.generate(n, (i) => i);
  int find(int i) {
    while (parent[i] != i) {
      parent[i] = parent[parent[i]];
      i = parent[i];
    }
    return i;
  }

  void union(int a, int b) {
    final ra = find(a), rb = find(b);
    if (ra != rb) parent[ra] = rb;
  }

  final byHash = <String, List<int>>{};
  final byFingerprint = <String, List<int>>{};
  for (var i = 0; i < n; i++) {
    byHash.putIfAbsent(candidates[i].sha256, () => []).add(i);
    byFingerprint
        .putIfAbsent(candidates[i].contentFingerprint, () => [])
        .add(i);
  }
  for (final group in [...byHash.values, ...byFingerprint.values]) {
    for (var k = 1; k < group.length; k++) {
      union(group[0], group[k]);
    }
  }

  final componentIndices = <int, List<int>>{};
  for (var i = 0; i < n; i++) {
    componentIndices.putIfAbsent(find(i), () => []).add(i);
  }

  final result = <DuplicateGroup>[];
  for (final indices in componentIndices.values) {
    if (indices.length < 2) continue; // not a duplicate of anything
    final files = [for (final i in indices) candidates[i]];
    final allSameHash = files.every((f) => f.sha256 == files.first.sha256);
    final suggested = _suggestKeep(files);
    result.add(DuplicateGroup(
      matchType: allSameHash
          ? DuplicateMatchType.identicalBytes
          : DuplicateMatchType.sameDesignContent,
      files: files,
      suggestedKeepId: suggested.id,
    ));
  }
  return result;
}

/// Picks which copy of a duplicate group to suggest keeping, by:
/// 1. Shallowest folder depth (a file sitting closer to the library
///    root is more likely to be the "primary" organized copy).
/// 2. .pes over .pec, on the assumption that a .pes is the more
///    complete/authoritative format when both exist.
/// 3. Earliest modification time (older is more likely the original
///    the others were copied or converted from).
/// 4. File name, alphabetically — a deterministic last resort so the
///    suggestion never depends on incidental list order.
DuplicateCandidate _suggestKeep(List<DuplicateCandidate> files) {
  final sorted = [...files]..sort((a, b) {
      if (a.folderDepth != b.folderDepth) {
        return a.folderDepth.compareTo(b.folderDepth);
      }
      final aPes = a.format == 'pes' ? 0 : 1;
      final bPes = b.format == 'pes' ? 0 : 1;
      if (aPes != bPes) return aPes.compareTo(bPes);
      final byDate = a.fileModifiedAt.compareTo(b.fileModifiedAt);
      if (byDate != 0) return byDate;
      return a.fileName.compareTo(b.fileName);
    });
  return sorted.first;
}
