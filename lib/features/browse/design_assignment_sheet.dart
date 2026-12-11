import 'package:drift/drift.dart' show OrderingTerm, Expression, Value;
import 'package:flutter/material.dart';
import 'package:edesigns/core/db/app_database.dart';
import 'design_transfer_screen.dart';

Future<void> showDesignAssignmentSheet(
    BuildContext context, {
      required AppDatabase db,
      required FileEntry design,
    }) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) {
      return _DesignAssignmentSheet(db: db, design: design);
    },
  );
}

class _DesignAssignmentSheet extends StatefulWidget {
  const _DesignAssignmentSheet({
    required this.db,
    required this.design,
  });

  final AppDatabase db;
  final FileEntry design;

  @override
  State<_DesignAssignmentSheet> createState() => _DesignAssignmentSheetState();
}

class _DesignAssignmentSheetState extends State<_DesignAssignmentSheet> {
  List<Project> _projects = [];
  Set<int> _linkedProjectIds = {};
  bool _isQueued = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadState();
  }

  Future<void> _loadState() async {
    final projects = await widget.db.select(widget.db.projects).get();
    final links = await (widget.db.select(widget.db.projectDesigns)
      ..where((tbl) => tbl.fileEntryId.equals(widget.design.id)))
        .get();
    final queueRows = await (widget.db.select(widget.db.queueEntries)
      ..where((tbl) => tbl.fileEntryId.equals(widget.design.id)))
        .get();

    if (!mounted) return;
    setState(() {
      _projects = projects;
      _linkedProjectIds = links.map((l) => l.projectId).toSet();
      _isQueued = queueRows.isNotEmpty;
      _loading = false;
    });
  }

  Future<void> _toggleQueue() async {
    final messenger = ScaffoldMessenger.of(context);
    if (_isQueued) {
      await (widget.db.delete(widget.db.queueEntries)
        ..where((tbl) => tbl.fileEntryId.equals(widget.design.id)))
          .go();
      if (!mounted) return;
      setState(() => _isQueued = false);
      messenger.showSnackBar(
        SnackBar(
          content: Text('Removed "${widget.design.fileName}" from queue'),
        ),
      );
      return;
    }

    final existing = await widget.db.select(widget.db.queueEntries).get();
    final nextOrder = existing.isEmpty
        ? 0
        : existing.map((e) => e.sortOrder).reduce((a, b) => a > b ? a : b) + 1;

    await widget.db.into(widget.db.queueEntries).insert(
      QueueEntriesCompanion.insert(
        fileEntryId: widget.design.id,
        sortOrder: const Value(0),
      ).copyWith(sortOrder: Value(nextOrder)),
    );

    if (!mounted) return;
    setState(() => _isQueued = true);
    messenger.showSnackBar(
      SnackBar(
        content: Text('Added "${widget.design.fileName}" to queue'),
      ),
    );
  }

  Future<void> _toggleProject(Project project) async {
    final alreadyLinked = _linkedProjectIds.contains(project.id);
    if (alreadyLinked) {
      await (widget.db.delete(widget.db.projectDesigns)
        ..where(
              (tbl) => Expression.and([
            tbl.projectId.equals(project.id),
            tbl.fileEntryId.equals(widget.design.id),
          ]),
        ))
          .go();
      if (!mounted) return;
      setState(() {
        _linkedProjectIds.remove(project.id);
      });
    } else {
      await widget.db.into(widget.db.projectDesigns).insertOnConflictUpdate(
        ProjectDesignsCompanion.insert(
          projectId: project.id,
          fileEntryId: widget.design.id,
        ),
      );
      if (!mounted) return;
      setState(() {
        _linkedProjectIds.add(project.id);
      });
    }
  }

  Future<void> _createProjectDialog() async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('New Category'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Category',
            hintText: 'e.g., Holiday Towels or Baby Quilt',
          ),
          onSubmitted: (val) => Navigator.pop(dialogContext, val.trim()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, controller.text.trim()),
            child: const Text('Create'),
          ),
        ],
      ),
    );

    controller.dispose();
    if (name == null || name.isEmpty) return;

    final newId = await widget.db.into(widget.db.projects).insert(
      ProjectsCompanion.insert(name: name),
    );
    await widget.db.into(widget.db.projectDesigns).insertOnConflictUpdate(
      ProjectDesignsCompanion.insert(
        projectId: newId,
        fileEntryId: widget.design.id,
      ),
    );

    await _loadState();
  }
  Future<List<FileEntry>> _loadQueuedFilesInOrder() async {
    final queueRows = await (widget.db.select(widget.db.queueEntries)
      ..orderBy([(tbl) => OrderingTerm.asc(tbl.sortOrder)]))
        .get();

    if (queueRows.isEmpty) {
      return <FileEntry>[];
    }

    final orderedIds = queueRows.map((q) => q.fileEntryId).toList();
    final rows = await (widget.db.select(widget.db.fileEntries)
      ..where((tbl) => tbl.id.isIn(orderedIds)))
        .get();

    final byId = <int, FileEntry>{for (final r in rows) r.id: r};
    return [
      for (final id in orderedIds)
        if (byId[id] != null) byId[id]!,
    ];
  }

  Future<void> _openTransferForDesign() async {
    final navigator = Navigator.of(context);

    Project? targetProject;
    for (final p in _projects) {
      if (_linkedProjectIds.contains(p.id)) {
        targetProject = p;
        break;
      }
    }

    List<FileEntry> files;
    String sourceTitle;

    if (_isQueued) {
      sourceTitle = 'Stitch Queue';
      files = await _loadQueuedFilesInOrder();
    } else if (targetProject != null) {
      sourceTitle = 'Category: ${targetProject.name}';
      final links = await (widget.db.select(widget.db.projectDesigns)
        ..where(
              (tbl) => tbl.projectId.equals(targetProject!.id),
        ))
          .get();
      final fileIds = links.map((row) => row.fileEntryId).toList();

      files = fileIds.isEmpty
          ? <FileEntry>[]
          : await (widget.db.select(widget.db.fileEntries)
        ..where((tbl) => tbl.id.isIn(fileIds)))
          .get();
    } else {
      sourceTitle = widget.design.fileName;
      files = <FileEntry>[widget.design];
    }

    if (!mounted) return;
    navigator.pop();

    await navigator.push(
      MaterialPageRoute<void>(
        builder: (_) => DesignTransferScreen(
          db: widget.db,
          sourceTitle: sourceTitle,
          sourceFiles: files,
          destinations: const [
            TransferDestination(
              id: 'usb_drive',
              label: 'USB Jump Drive',
              kind: DestinationKind.jumpDrive,
              capacityBytes: 0, // updated once a folder/drive is picked
              targetPath: null,
            ),
            TransferDestination(
              id: 'ped_basic',
              label: 'PED-Basic Card',
              kind: DestinationKind.pedBasic,
              capacityBytes: 2 * 1024 * 1024,
              capacityNote: 'Verify card capacity limit before writing.',
            ),
          ],
        ),
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: _loading
            ? const SizedBox(
          height: 160,
          child: Center(child: CircularProgressIndicator()),
        )
            : Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.design.fileName,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                _isQueued
                    ? Icons.playlist_add_check
                    : Icons.playlist_add,
              ),
              title: Text(
                _isQueued ? 'In Stitch Queue' : 'Add to Stitch Queue',
              ),
              subtitle: Text(
                _isQueued
                    ? 'Tap to remove from queue'
                    : 'Queue this design for upcoming stitching',
              ),
              trailing: FilledButton.tonal(
                onPressed: _toggleQueue,
                child: Text(_isQueued ? 'Queued' : 'Queue'),
              ),
            ),
            const Divider(),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 4,
              children: [
                Text(
                  'Categories',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextButton.icon(
                      onPressed: _createProjectDialog,
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('New Category'),
                    ),
                    const SizedBox(width: 4),
                    OutlinedButton.icon(
                      onPressed: _openTransferForDesign,
                      icon: const Icon(Icons.usb, size: 18),
                      label: const Text('Send to Device'),
                    ),
                  ],
                ),
              ],
            ),
            if (_projects.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  'No categories yet. Create one to organize designs.',
                ),
              )
            else
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 240),
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: _projects.length,
                  itemBuilder: (context, index) {
                    final project = _projects[index];
                    final selected = _linkedProjectIds.contains(project.id);
                    return CheckboxListTile(
                      value: selected,
                      title: Text(project.name),
                      onChanged: (_) => _toggleProject(project),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}