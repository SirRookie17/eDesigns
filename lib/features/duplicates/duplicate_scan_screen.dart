import 'package:edesigns/core/db/app_database.dart';
import 'package:edesigns/core/db/db_provider.dart';
import 'package:edesigns/core/duplicates/duplicate_finder.dart';
import 'package:edesigns/core/scanner/library_repository.dart';
import 'package:edesigns/features/browse/file_thumbnail.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;

/// Scans the Master Library against itself and finds internal
/// duplicates — the "make sure the Master has zero duplicate designs"
/// goal, distinct from importing a new source folder. Every duplicate
/// group already has a suggested file to keep (shallowest folder, then
/// .pes over .pec, then oldest, then name) so reviewing is "confirm or
/// override," not "decide from scratch," for every single group.
class DuplicateScanScreen extends StatefulWidget {
  const DuplicateScanScreen({super.key});

  @override
  State<DuplicateScanScreen> createState() => _DuplicateScanScreenState();
}

class _DuplicateScanScreenState extends State<DuplicateScanScreen> {
  late final LibraryRepository _repo;
  LibraryEntry? _master;
  List<DuplicateGroup> _groups = [];
  Map<int, FileEntry> _fileById = {};

  /// One selected "keep" id per group, indexed the same as [_groups].
  /// Starts as each group's suggestion; the person can override any of
  /// them before applying.
  List<int> _selectedKeep = [];

  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _repo = LibraryRepository(appDatabase);
    _scan();
  }

  Future<void> _scan() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    final master = await _repo.getMasterLibrary();
    if (master == null) {
      setState(() {
        _master = null;
        _groups = [];
        _loading = false;
      });
      return;
    }

    final files = await (appDatabase.select(appDatabase.fileEntries)
          ..where((f) => f.libraryId.equals(master.id)))
        .get();
    final folders = await (appDatabase.select(appDatabase.folderEntries)
          ..where((f) => f.libraryId.equals(master.id)))
        .get();

    final depthByFolderId = {
      for (final f in folders) f.id: p.split(f.relativePath).length,
    };

    final fileById = {for (final f in files) f.id: f};

    final candidates = [
      for (final f in files)
        DuplicateCandidate(
          id: f.id,
          absolutePath: f.absolutePath,
          fileName: f.fileName,
          format: f.format,
          sha256: f.sha256,
          contentFingerprint: f.contentFingerprint,
          fileModifiedAt: f.fileModifiedAt,
          folderDepth: f.folderId == null ? 0 : (depthByFolderId[f.folderId] ?? 0),
        ),
    ];

    final groups = findDuplicateGroups(candidates);

    if (!mounted) return;
    setState(() {
      _master = master;
      _groups = groups;
      _fileById = fileById;
      _selectedKeep = [for (final g in groups) g.suggestedKeepId];
      _loading = false;
    });
  }

  int get _totalFilesToDelete {
    var total = 0;
    for (var i = 0; i < _groups.length; i++) {
      total += _groups[i].files.where((f) => f.id != _selectedKeep[i]).length;
    }
    return total;
  }

  Future<void> _deleteGroup(int groupIndex) async {
    final group = _groups[groupIndex];
    final keepId = _selectedKeep[groupIndex];
    final toDelete = group.files.where((f) => f.id != keepId).toList();

    final confirmed = await _confirmDelete(toDelete.length);
    if (confirmed != true) return;

    for (final candidate in toDelete) {
      final entry = _fileById[candidate.id];
      if (entry != null) {
        await _repo.deleteFileToTrash(entry);
      }
    }
    await _scan();
  }

  Future<void> _applyAllSuggested() async {
    final confirmed = await _confirmDelete(_totalFilesToDelete);
    if (confirmed != true) return;

    for (var i = 0; i < _groups.length; i++) {
      final keepId = _selectedKeep[i];
      for (final candidate in _groups[i].files) {
        if (candidate.id == keepId) continue;
        final entry = _fileById[candidate.id];
        if (entry != null) {
          await _repo.deleteFileToTrash(entry);
        }
      }
    }
    await _scan();
  }

  Future<bool?> _confirmDelete(int count) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Move files to trash?'),
        content: Text(
          '$count file(s) will be moved to a ".eDesigns Trash" folder '
          'inside the Master Library. The kept copy in each group stays '
          'where it is. Any folder left empty afterward will be removed.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Move to Trash'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Duplicate Scan — Master Library'),
        actions: [
          IconButton(
            tooltip: 'Rescan',
            icon: const Icon(Icons.refresh),
            onPressed: _loading ? null : _scan,
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) {
      return Center(child: Text(_error!, style: const TextStyle(color: Colors.red)));
    }
    if (_master == null) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'No Master Library is set yet. Mark a library as Master '
            '(from the Libraries screen) before scanning for duplicates.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    if (_groups.isEmpty) {
      return Center(
        child: Text('No duplicates found in "${_master!.name}". Nicely organized!'),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '${_groups.length} duplicate group(s) found — '
                  '$_totalFilesToDelete file(s) would be moved to trash '
                  'with the current selections.',
                ),
              ),
              const SizedBox(width: 12),
              FilledButton(
                onPressed: _applyAllSuggested,
                child: const Text('Apply to All Groups'),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: ListView.builder(
            itemCount: _groups.length,
            itemBuilder: (context, index) => _GroupCard(
              group: _groups[index],
              selectedKeepId: _selectedKeep[index],
              onKeepChanged: (id) => setState(() => _selectedKeep[index] = id),
              onDeleteRest: () => _deleteGroup(index),
            ),
          ),
        ),
      ],
    );
  }
}

class _GroupCard extends StatelessWidget {
  final DuplicateGroup group;
  final int selectedKeepId;
  final ValueChanged<int> onKeepChanged;
  final VoidCallback onDeleteRest;

  const _GroupCard({
    required this.group,
    required this.selectedKeepId,
    required this.onKeepChanged,
    required this.onDeleteRest,
  });

  @override
  Widget build(BuildContext context) {
    final label = group.matchType == DuplicateMatchType.identicalBytes
        ? 'Identical copies'
        : 'Same design, different file';

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${group.files.length} copies — $label',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                TextButton(
                  onPressed: onDeleteRest,
                  child: Text('Delete other ${group.files.length - 1}'),
                ),
              ],
            ),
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
