import 'package:edesigns/core/db/app_database.dart';
import 'package:edesigns/core/db/db_provider.dart';
import 'package:edesigns/core/duplicates/duplicate_finder.dart';
import 'package:edesigns/core/importer/import_executor.dart';
import 'package:edesigns/core/importer/import_internal_duplicates.dart';
import 'package:edesigns/core/importer/import_models.dart';
import 'package:edesigns/core/importer/import_scanner.dart';
import 'package:edesigns/core/scanner/library_repository.dart';
import 'package:edesigns/features/browse/file_thumbnail.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;

/// Import a source folder into the Master Library — a fresh purchased
/// download, or one of several scattered directories being
/// consolidated.
///
/// Two duplicate checks happen, in order:
/// 1. Within the source itself (the same design saved twice in
///    different subfolders of a NAS share, say) — resolved first, with
///    a pre-selected suggested keep, before anything is compared to
///    the Master.
/// 2. Against the Master's existing files — only files that survive
///    step 1 are checked here, and only matches get a Skip/Replace
///    decision; everything else imports automatically.
class ImportScreen extends StatefulWidget {
  const ImportScreen({super.key});

  @override
  State<ImportScreen> createState() => _ImportScreenState();
}

class _ImportScreenState extends State<ImportScreen> {
  late final LibraryRepository _repo;

  LibraryEntry? _master;
  String? _sourceRoot;
  bool _moveNotCopy = false;

  bool _scanning = false;
  bool _importing = false;
  String? _error;

  List<ImportCandidate> _allCandidates = [];
  Map<String, FileEntry> _masterByHash = {};
  Map<String, FileEntry> _masterByFingerprint = {};

  List<DuplicateGroup> _internalGroups = [];
  List<ImportCandidate> _internalCandidatesById = [];
  List<int> _internalSelectedKeep = [];

  final Map<String, bool> _replaceDecisions = {}; // absolutePath -> replace?
  ImportSummary? _lastSummary;

  @override
  void initState() {
    super.initState();
    _repo = LibraryRepository(appDatabase);
    _loadMaster();
  }

  Future<void> _loadMaster() async {
    final master = await _repo.getMasterLibrary();
    if (!mounted) return;
    setState(() => _master = master);
  }

  Future<void> _pickAndScan({required bool moveNotCopy}) async {
    final master = _master;
    if (master == null) return;

    final path = await FilePicker.getDirectoryPath(
      dialogTitle: moveNotCopy
          ? 'Choose a folder to consolidate into the Master Library'
          : 'Choose a folder to import into the Master Library',
    );
    if (path == null) return;

    setState(() {
      _scanning = true;
      _error = null;
      _lastSummary = null;
      _sourceRoot = path;
      _moveNotCopy = moveNotCopy;
      _allCandidates = [];
      _internalGroups = [];
      _internalCandidatesById = [];
      _internalSelectedKeep = [];
      _replaceDecisions.clear();
    });

    try {
      final scan = await scanSourceForImport(path);
      final internal = findInternalDuplicates(scan.files);

      final masterFiles = await (appDatabase.select(appDatabase.fileEntries)
            ..where((f) => f.libraryId.equals(master.id)))
          .get();

      if (!mounted) return;
      setState(() {
        _allCandidates = scan.files;
        _internalGroups = internal.groups;
        _internalCandidatesById = internal.candidatesById;
        _internalSelectedKeep = [for (final g in internal.groups) g.suggestedKeepId];
        _masterByHash = {for (final f in masterFiles) f.sha256: f};
        _masterByFingerprint = {for (final f in masterFiles) f.contentFingerprint: f};
        _scanning = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Could not scan that folder: $e';
        _scanning = false;
      });
    }
  }

  /// Absolute paths of files excluded because they lost an internal
  /// (within-source) duplicate comparison — i.e. every file in a group
  /// except whichever one is currently selected to keep.
  Set<String> get _excludedBySourceDuplicate {
    final excluded = <String>{};
    for (var g = 0; g < _internalGroups.length; g++) {
      final keepId = _internalSelectedKeep[g];
      for (final f in _internalGroups[g].files) {
        if (f.id != keepId) excluded.add(_internalCandidatesById[f.id].absolutePath);
      }
    }
    return excluded;
  }

  List<ImportCandidate> get _survivingCandidates {
    final excluded = _excludedBySourceDuplicate;
    return _allCandidates.where((c) => !excluded.contains(c.absolutePath)).toList();
  }

  /// Files (from among the survivors of step 1) that already exist
  /// somewhere in the Master.
  Map<String, FileEntry> get _matchedByPath {
    final excluded = _excludedBySourceDuplicate;
    final matched = <String, FileEntry>{};
    for (final c in _allCandidates) {
      if (!c.isEmbroideryFile || excluded.contains(c.absolutePath)) continue;
      final m = _masterByHash[c.sha256] ?? _masterByFingerprint[c.contentFingerprint];
      if (m != null) matched[c.absolutePath] = m;
    }
    return matched;
  }

  int get _internalDuplicateCount => _excludedBySourceDuplicate.length;
  int get _newFileCount =>
      _survivingCandidates.where((c) => !_matchedByPath.containsKey(c.absolutePath)).length;
  int get _matchedCount => _matchedByPath.length;
  int get _replaceCount =>
      _matchedByPath.keys.where((path) => _replaceDecisions[path] == true).length;

  Future<void> _runImport() async {
    final master = _master;
    final sourceRoot = _sourceRoot;
    if (master == null || sourceRoot == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Start import?'),
        content: Text(
          '$_internalDuplicateCount duplicate(s) found within the source itself will be '
          '${_moveNotCopy ? "moved to a trash folder inside the source" : "left alone, not imported"}.\n'
          '$_newFileCount new file(s) will be ${_moveNotCopy ? "moved" : "copied"} into the Master.\n'
          '$_replaceCount existing Master file(s) will be replaced (old copy moved to trash).\n'
          '${_matchedCount - _replaceCount} matched file(s) will be skipped.'
          '${_moveNotCopy ? '\n\nEmptied source folders will be removed (the top-level folder you picked will not be).' : ''}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(_moveNotCopy ? 'Move Files' : 'Copy Files'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    setState(() => _importing = true);
    try {
      // Step 1: handle within-source duplicates first, before anything
      // touches the Master.
      if (_moveNotCopy) {
        for (final path in _excludedBySourceDuplicate) {
          await trashRedundantSourceFile(sourceRoot, path);
        }
      }
      // In copy mode, excluded files are simply never copied — the
      // source is never modified either way, so there's nothing to do.

      // Step 2: the usual Master comparison + copy/move/replace, but
      // only for files that survived step 1.
      final summary = await runImport(
        candidates: _survivingCandidates,
        replaceDecisions: _replaceDecisions,
        master: master,
        matchedMasterFileByPath: _matchedByPath,
        moveNotCopy: _moveNotCopy,
        repo: _repo,
      );

      if (_moveNotCopy) {
        cleanupEmptySourceFolders(sourceRoot);
      }

      if (!mounted) return;
      setState(() {
        _lastSummary = summary;
        _allCandidates = [];
        _internalGroups = [];
        _internalCandidatesById = [];
        _internalSelectedKeep = [];
        _replaceDecisions.clear();
        _importing = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Import failed partway through: $e';
        _importing = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Import into Master Library')),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_master == null) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'No Master Library is set yet. Mark a library as Master first.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    final matched = _matchedByPath;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Master Library: ${_master!.name}',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _scanning || _importing
                      ? null
                      : () => _pickAndScan(moveNotCopy: false),
                  icon: const Icon(Icons.download_outlined),
                  label: const Text('Import New Download (Copy)'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _scanning || _importing
                      ? null
                      : () => _pickAndScan(moveNotCopy: true),
                  icon: const Icon(Icons.merge_type),
                  label: const Text('Consolidate Folder (Move)'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_scanning) const LinearProgressIndicator(),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(_error!, style: const TextStyle(color: Colors.red)),
            ),
          if (_lastSummary != null) _SummaryBanner(summary: _lastSummary!),
          if (_allCandidates.isNotEmpty) ...[
            const Divider(height: 24),
            Text(
              'Source: $_sourceRoot\n'
              '${_allCandidates.length} file(s) found — $_internalDuplicateCount '
              'redundant within the source, $_newFileCount new, $_matchedCount '
              'already in the Master.',
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView(
                children: [
                  if (_internalGroups.isNotEmpty) ...[
                    Text('Duplicates found within the source itself',
                        style: Theme.of(context).textTheme.titleSmall),
                    const SizedBox(height: 4),
                    for (var i = 0; i < _internalGroups.length; i++)
                      _InternalGroupCard(
                        group: _internalGroups[i],
                        candidatesById: _internalCandidatesById,
                        selectedKeepId: _internalSelectedKeep[i],
                        onKeepChanged: (id) =>
                            setState(() => _internalSelectedKeep[i] = id),
                      ),
                    const Divider(height: 32),
                  ],
                  if (matched.isNotEmpty) ...[
                    Text('Already in the Master — choose Skip or Replace',
                        style: Theme.of(context).textTheme.titleSmall),
                    const SizedBox(height: 4),
                    for (final path in matched.keys)
                      _MatchedFileRow(
                        candidate: _allCandidates.firstWhere((c) => c.absolutePath == path),
                        existing: matched[path]!,
                        replace: _replaceDecisions[path] ?? false,
                        onChanged: (v) => setState(() => _replaceDecisions[path] = v),
                      ),
                  ] else
                    const Text('No matches in the Master among the surviving files.'),
                ],
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _importing ? null : _runImport,
              child: _importing
                  ? const SizedBox(
                      width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : Text(_moveNotCopy ? 'Move Files Into Master' : 'Copy Files Into Master'),
            ),
          ],
        ],
      ),
    );
  }
}

class _SummaryBanner extends StatelessWidget {
  final ImportSummary summary;
  const _SummaryBanner({required this.summary});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.green.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        'Done — ${summary.imported} file(s) imported, ${summary.replaced} replaced, '
        '${summary.skipped} skipped.'
        '${summary.failures.isEmpty ? '' : '\n${summary.failures.length} failed:\n${summary.failures.join('\n')}'}',
      ),
    );
  }
}

class _InternalGroupCard extends StatelessWidget {
  final DuplicateGroup group;
  final List<ImportCandidate> candidatesById;
  final int selectedKeepId;
  final ValueChanged<int> onKeepChanged;

  const _InternalGroupCard({
    required this.group,
    required this.candidatesById,
    required this.selectedKeepId,
    required this.onKeepChanged,
  });

  @override
  Widget build(BuildContext context) {
    final label = group.matchType == DuplicateMatchType.identicalBytes
        ? 'Identical copies'
        : 'Same design, different file';

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Text('${group.files.length} copies — $label',
                style: Theme.of(context).textTheme.titleSmall),
          ),
          RadioGroup<int>(
            groupValue: selectedKeepId,
            onChanged: (id) {
              if (id != null) onKeepChanged(id);
            },
            child: Column(
              children: [
                for (final file in group.files)
                  RadioListTile<int>(
                    value: file.id,
                    secondary: FileThumbnail(absolutePath: file.absolutePath, size: 48),
                    title: Text(file.fileName),
                    subtitle: Text(
                      '${file.format.toUpperCase()}  ·  ${p.dirname(file.absolutePath)}',
                    ),
                    dense: true,
                  ),
              ],
            ),
          )
        ],
      ),
    );
  }
}

class _MatchedFileRow extends StatelessWidget {
  final ImportCandidate candidate;
  final FileEntry existing;
  final bool replace;
  final ValueChanged<bool> onChanged;

  const _MatchedFileRow({
    required this.candidate,
    required this.existing,
    required this.replace,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Row(
          children: [
            FileThumbnail(absolutePath: candidate.absolutePath, size: 48),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(candidate.fileName, style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text('Already in Master at: ${p.dirname(existing.absolutePath)}',
                      style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: Text('Skip')),
                ButtonSegment(value: true, label: Text('Replace')),
              ],
              selected: {replace},
              onSelectionChanged: (s) => onChanged(s.first),
            ),
          ],
        ),
      ),
    );
  }
}
