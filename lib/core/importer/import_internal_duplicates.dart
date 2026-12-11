import 'package:edesigns/core/duplicates/duplicate_finder.dart';

import 'import_models.dart';

/// The result of checking a scanned source folder for duplicates
/// *within itself* — e.g. the same design saved in two different
/// subfolders of a NAS share that's being consolidated.
///
/// [groups] uses the exact same grouping and suggested-keep logic as
/// the Master self-scan (same union-find over sha256/contentFingerprint,
/// same shallowest-path/.pes-over-.pec/oldest heuristic) — just run
/// against this one source folder's files instead of the Master's.
///
/// [candidatesById] lets a caller turn a [DuplicateCandidate.id] back
/// into the real [ImportCandidate] it came from: `id` is just that
/// candidate's index into this list.
class InternalDuplicateResult {
  final List<DuplicateGroup> groups;
  final List<ImportCandidate> candidatesById;

  const InternalDuplicateResult({
    required this.groups,
    required this.candidatesById,
  });
}

/// Checks the embroidery files among [allCandidates] for duplicates
/// against each other. Non-embroidery files are ignored entirely —
/// there's no content to compare for an .ART/.DST/.HUS/etc. file with
/// the reader this app has today.
InternalDuplicateResult findInternalDuplicates(List<ImportCandidate> allCandidates) {
  final embroidery = allCandidates.where((c) => c.isEmbroideryFile).toList();

  final duplicateCandidates = [
    for (var i = 0; i < embroidery.length; i++)
      DuplicateCandidate(
        id: i,
        absolutePath: embroidery[i].absolutePath,
        fileName: embroidery[i].fileName,
        format: embroidery[i].format!,
        sha256: embroidery[i].sha256!,
        contentFingerprint: embroidery[i].contentFingerprint!,
        fileModifiedAt: embroidery[i].fileModifiedAt,
        folderDepth: embroidery[i].relativeFolderPath.length,
      ),
  ];

  return InternalDuplicateResult(
    groups: findDuplicateGroups(duplicateCandidates),
    candidatesById: embroidery,
  );
}
