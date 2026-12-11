import 'package:drift/drift.dart' show OrderingTerm;
import 'package:flutter/material.dart';

// Adjust these imports to match your package name and paths
import 'package:edesigns/core/db/app_database.dart';
import 'design_transfer_screen.dart';

PreferredSizeWidget buildTransferAppBar({
  required BuildContext context,
  required AppDatabase db,
  String title = 'eDesigns',
  List<Widget> extraActions = const [],
}) {
  return AppBar(
    title: Text(title),
    actions: [
      ...extraActions,
      TextButton.icon(
        onPressed: () => _handleSendToDevice(context: context, db: db),
        icon: const Icon(Icons.usb),
        label: const Text('Send to Device'),
      ),
    ],
  );
}

Future<void> _handleSendToDevice({
  required BuildContext context,
  required AppDatabase db,
}) async {
  final projects = await (db.select(db.projects)
    ..orderBy([(tbl) => OrderingTerm.asc(tbl.name)]))
      .get();

  if (!context.mounted) return;

  // Choice: null = Stitch Queue, Project = selected project
  final selectedProject = await showDialog<_SourceChoice>(
    context: context,
    builder: (dialogContext) {
      return SimpleDialog(
        title: const Text('Choose designs to send'),
        children: [
          SimpleDialogOption(
            onPressed: () =>
                Navigator.pop(dialogContext, const _SourceChoice.queue()),
            child: const ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.queue_music),
              title: Text('Stitch Queue'),
              subtitle: Text('Send designs in queued order'),
            ),
          ),
          if (projects.isNotEmpty) const Divider(),
          for (final project in projects)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(
                dialogContext,
                _SourceChoice.project(project),
              ),
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.folder_outlined),
                title: Text(project.name),
              ),
            ),
        ],
      );
    },
  );

  if (selectedProject == null || !context.mounted) return;

  late final String sourceTitle;
  late final List<FileEntry> files;

  if (selectedProject.project == null) {
    sourceTitle = 'Stitch Queue';
    files = await _loadQueuedFiles(db);
  } else {
    final proj = selectedProject.project!;
    sourceTitle = 'Category: ${proj.name}';
    files = await _loadProjectFiles(db, proj.id);
  }

  if (!context.mounted) return;

  await Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => DesignTransferScreen(
        db: db,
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

Future<List<FileEntry>> _loadQueuedFiles(AppDatabase db) async {
  final queueRows = await (db.select(db.queueEntries)
    ..orderBy([(tbl) => OrderingTerm.asc(tbl.sortOrder)]))
      .get();

  if (queueRows.isEmpty) return <FileEntry>[];

  final orderedIds = queueRows.map((q) => q.fileEntryId).toList();
  final rows = await (db.select(db.fileEntries)
    ..where((tbl) => tbl.id.isIn(orderedIds)))
      .get();

  final byId = <int, FileEntry>{for (final r in rows) r.id: r};
  return <FileEntry>[
    for (final id in orderedIds)
      if (byId[id] != null) byId[id]!,
  ];
}

Future<List<FileEntry>> _loadProjectFiles(AppDatabase db, int projectId) async {
  final links = await (db.select(db.projectDesigns)
    ..where((tbl) => tbl.projectId.equals(projectId)))
      .get();

  if (links.isEmpty) return <FileEntry>[];

  final fileIds = links.map((l) => l.fileEntryId).toList();
  return (db.select(db.fileEntries)
    ..where((tbl) => tbl.id.isIn(fileIds)))
      .get();
}

class _SourceChoice {
  const _SourceChoice.queue() : project = null;
  const _SourceChoice.project(this.project);

  final Project? project;
}
