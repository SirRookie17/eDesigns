import 'package:drift/drift.dart' hide Column, Table;
import 'package:edesigns/core/db/app_database.dart';
import 'package:edesigns/core/db/db_provider.dart';
import 'package:edesigns/core/scanner/library_repository.dart';
import 'package:edesigns/core/scanner/scan_models.dart';
import 'package:edesigns/features/browse/file_list_view.dart'; // Adjust path if FileListView lives elsewhere
import 'package:file_picker/file_picker.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:edesigns/features/browse/transfer_app_bar.dart';

/// Requirement 2 (load directory libraries) and requirement 3 (choose
/// the Master Library). This is the entry point for getting a real
/// library into the database — everything the three browsing views
/// will need is a query away once a folder has been loaded here.
class LoadLibraryScreen extends StatefulWidget {
  const LoadLibraryScreen({super.key});

  @override
  State<LoadLibraryScreen> createState() => _LoadLibraryScreenState();
}

class _LoadLibraryScreenState extends State<LoadLibraryScreen> {
  late final LibraryRepository _repo;
  List<LibraryEntry> _libraries = [];
  Map<int, int> _fileCountsByLibraryId = {};
  final Map<int, TapGestureRecognizer> _titleRecognizers = {};
  bool _loading = false;
  String? _lastScanSummary;
  String? _error;

  @override
  void initState() {
    super.initState();
    _repo = LibraryRepository(appDatabase);
    _refreshLibraries();
  }

  TapGestureRecognizer _recognizerFor(LibraryEntry lib) {
    return _titleRecognizers.putIfAbsent(
      lib.id,
          () => TapGestureRecognizer()
        ..onTap = () {
          if (!mounted) return;
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => FileListView(
                db: appDatabase, // or widget.db / appDatabase, matching what's in scope in LoadLibraryScreen
                libraryName: lib.name,
              ),
            ),
          );
        },
    );
  }

  @override
  void dispose() {
    for (final recognizer in _titleRecognizers.values) {
      recognizer.dispose();
    }
    _titleRecognizers.clear();
    super.dispose();
  }

  Future<void> _refreshLibraries() async {
    final libs = await _repo.getAllLibraries();

    final counts = <int, int>{};
    final countExpr = appDatabase.fileEntries.id.count();
    for (final lib in libs) {
      final row = await (appDatabase.selectOnly(appDatabase.fileEntries)
        ..addColumns([countExpr])
        ..where(appDatabase.fileEntries.libraryId.equals(lib.id)))
          .getSingle();
      counts[lib.id] = row.read(countExpr) ?? 0;
    }

    if (!mounted) return;
    setState(() {
      _libraries = libs;
      _fileCountsByLibraryId = counts;
    });
  }

  Future<void> _pickAndLoadFolder() async {
    final path = await FilePicker.getDirectoryPath(
      dialogTitle: 'Choose a design library folder',
    );
    if (path == null) return; // user cancelled

    setState(() {
      _loading = true;
      _error = null;
      _lastScanSummary = null;
    });

    try {
      final ScanResult result = await _repo.loadLibrary(path);
      await _refreshLibraries();
      if (!mounted) return;
      setState(() {
        _lastScanSummary = result.failures.isEmpty
            ? 'Found ${result.files.length.withCommas} design files.'
            : 'Found ${result.files.length.withCommas} design files. '
            '${result.failures.length} file(s) could not be read.';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = 'Could not load that folder: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _setMaster(LibraryEntry library) async {
    await _repo.setMasterLibrary(library.id);
    await _refreshLibraries();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildTransferAppBar(
        context: context,
        db: appDatabase,
        title: 'eDesigns',
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FilledButton.icon(
              onPressed: _loading ? null : _pickAndLoadFolder,
              icon: const Icon(Icons.create_new_folder_outlined),
              label: const Text('Add / Rescan a Library Folder'),
            ),
            const SizedBox(height: 12),
            if (_loading) const LinearProgressIndicator(),
            if (_lastScanSummary != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(_lastScanSummary!),
              ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(_error!, style: const TextStyle(color: Colors.red)),
              ),
            const SizedBox(height: 16),
            Text('Loaded libraries', style: Theme.of(context).textTheme.titleMedium),
            const Divider(),
            Expanded(
              child: _libraries.isEmpty
                  ? const Center(child: Text('No libraries loaded yet.'))
                  : ListView.builder(
                itemCount: _libraries.length,
                itemBuilder: (context, index) {
                  final lib = _libraries[index];
                  final fileCount = _fileCountsByLibraryId[lib.id];
                  final hasScannedLine = lib.lastScannedAt != null;
                  final hasFileCount = fileCount != null;

                  return ListTile(
                    leading: Icon(
                      lib.isMaster ? Icons.star : Icons.star_border,
                      color: lib.isMaster ? Colors.amber[700] : null,
                    ),
                    title: Text.rich(
                      TextSpan(
                        text: lib.name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                        recognizer: _recognizerFor(lib),
                      ),
                    ),
                    subtitle: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: '${lib.driveLabel}  ·  ${lib.rootPath}',
                          ),
                          if (hasScannedLine)
                            TextSpan(
                              text: '\nLast scanned: ${lib.lastScannedAt}',
                            ),
                          if (hasFileCount)
                            TextSpan(
                              text: '\nFiles: ${fileCount.withCommas}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                        ],
                      ),
                    ),
                    isThreeLine: hasScannedLine || hasFileCount,
                    trailing: lib.isMaster
                        ? const Chip(label: Text('Master'))
                        : TextButton(
                      onPressed: () => _setMaster(lib),
                      child: const Text('Set as Master'),
                    ),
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

extension IntFormatting on int {
  String get withCommas => toString().replaceAllMapped(
    RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (Match m) => '${m[1]},',
  );
}