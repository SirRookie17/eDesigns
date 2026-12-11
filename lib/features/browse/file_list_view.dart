import 'dart:io';
import 'package:drift/drift.dart'
    show CustomExpression, OrderingMode, OrderingTerm;
import 'package:edesigns/core/db/app_database.dart';
import 'package:edesigns/core/db/db_provider.dart';
import 'package:edesigns/features/browse/transfer_app_bar.dart';
import 'package:edesigns/features/preview/design_preview.dart';
import 'package:edesigns/features/browse/design_assignment_sheet.dart';
import 'package:edesigns_reader/edesigns_reader.dart' show readEmbroideryDesign;

import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;

import 'file_thumbnail.dart';

enum _SortBy { name, sizeLargest, sizeSmallest }

/// Requirement 6.1: "By FileName, all PES Files showing (Thumbnail,
/// File Name, design size (if possible), directory path)". Despite the
/// name in the spec, this lists both PEC and PES files — see the
/// eDesigns project notes on why both formats are first-class.
class FileListView extends StatefulWidget {
  const FileListView({
    super.key,
    required this.db,
    required this.libraryName,
    // ... your existing parameters
  });

  final AppDatabase db;
  final String libraryName;

  @override
  State<FileListView> createState() => _FileListViewState();
}

class _FileListViewState extends State<FileListView> {
  // ... your state fields, initState(), _load(), _openPreview(), etc.

  final TextEditingController _searchController = TextEditingController();
    String _searchQuery = '';

    String _countSummaryText(List<FileEntry> designs) {
      final designCount = designs.length;
      final folderCount = designs
          .map((f) => p.dirname(f.absolutePath))
          .toSet()
          .length;

      final designLabel = '$designCount ${designCount == 1 ? 'design' : 'designs'}';
      final folderLabel = '$folderCount ${folderCount == 1 ? 'folder' : 'folders'}';

      if (_searchQuery.trim().isNotEmpty) {
        return '$designLabel in $folderLabel matching "${_searchQuery.trim()}"';
      }
      return '$designLabel in $folderLabel';
    }
  void _submitSearch() {
    setState(() => _searchQuery = _searchController.text.trim());
    _load();
  }
  bool _appliedInitialLibrary = false;
  void _clearSearch() {
    _searchController.clear();
    setState(() => _searchQuery = '');
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
  String _sizeLabel(FileEntry f) {
    if (f.widthTenthsMm == null || f.heightTenthsMm == null) {
      return 'Size unknown';
    }
    final wMm = f.widthTenthsMm! / 10.0;
    final hMm = f.heightTenthsMm! / 10.0;
    if (_showInches) {
      return '${(wMm / 25.4).toStringAsFixed(2)} × '
          '${(hMm / 25.4).toStringAsFixed(2)} in';
    }
    return '${wMm.toStringAsFixed(1)} × ${hMm.toStringAsFixed(1)} mm';
  }
  List<LibraryEntry> _libraries = [];
  int? _selectedLibraryId; // null = all libraries
  _SortBy _sortBy = _SortBy.name;
  bool _showInches = false;

  List<FileEntry> _files = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final libs = await appDatabase.select(appDatabase.libraryEntries).get();

    if (!_appliedInitialLibrary) {
      _appliedInitialLibrary = true;
      if (_selectedLibraryId == null && widget.libraryName.isNotEmpty) {
        for (final lib in libs) {
          if (lib.name == widget.libraryName) {
            _selectedLibraryId = lib.id;
            break;
          }
        }
      }
    }

    final validIds = libs.map((e) => e.id).toSet();
    if (_selectedLibraryId != null && !validIds.contains(_selectedLibraryId)) {
      _selectedLibraryId = null;
    }

    var query = appDatabase.select(appDatabase.fileEntries);
    if (_selectedLibraryId != null) {
      query = query..where((f) => f.libraryId.equals(_selectedLibraryId!));
    }

    final rawPattern = _searchQuery.trim().toLowerCase();
    if (rawPattern.isNotEmpty) {
      final hasWildcard = rawPattern.contains('*') || rawPattern.contains('?');
      final sqlPattern = hasWildcard
          ? rawPattern.replaceAll('*', '%').replaceAll('?', '_')
          : '%$rawPattern%';
      final escaped = sqlPattern.replaceAll("'", "''");

      query = query..where(
            (f) => CustomExpression<bool>(
          "(LOWER(file_entries.file_name) LIKE '$escaped' "
              "OR LOWER(file_entries.absolute_path) LIKE '$escaped')",
        ),
      );
    }

    switch (_sortBy) {
      case _SortBy.name:
        query = query
          ..orderBy([(f) => OrderingTerm(expression: f.fileName)]);
        break;
      case _SortBy.sizeLargest:
        query = query
          ..orderBy([
                (f) => OrderingTerm(
              expression: f.widthTenthsMm,
              mode: OrderingMode.desc,
            ),
          ]);
        break;
      case _SortBy.sizeSmallest:
        query = query
          ..orderBy([(f) => OrderingTerm(expression: f.widthTenthsMm)]);
        break;
    }

    final files = await query.get();

    if (!mounted) return;
    setState(() {
      _libraries = libs;
      _files = files;
      _loading = false;
    });
  }

  Future<void> _openPreview(FileEntry f) async {
    try {
      final bytes = await File(f.absolutePath).readAsBytes();
      final design = readEmbroideryDesign(bytes);
      if (!mounted) return;
      showDialog(
        context: context,
        builder: (dialogContext) => Dialog(
          child: SizedBox(
            width: 480,
            height: 560,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          f.fileName,
                          style: Theme.of(dialogContext).textTheme.titleMedium,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.playlist_add),
                        tooltip: 'Add to category or queue',
                        onPressed: () {
                          Navigator.of(dialogContext).pop();
                          showDesignAssignmentSheet(
                            context,
                            db: appDatabase,
                            design: f,
                          );
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        tooltip: 'Close',
                        onPressed: () => Navigator.of(dialogContext).pop(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Expanded(child: DesignPreview(design: design)),
                ],
              ),
            ),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open ${f.fileName}: $e')),
      );
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildTransferAppBar(
        context: context,
        db: widget.db, // or appDatabase, depending on your widget
        title: widget.libraryName.isNotEmpty
            ? 'Designs - ${widget.libraryName}'
            : 'All Designs',
        extraActions: [
          IconButton(
            tooltip: _showInches ? 'Show mm' : 'Show inches',
            icon: const Icon(Icons.straighten),
            onPressed: () => setState(() => _showInches = !_showInches),
          ),
        ],
      ),
      body: Column(
        children: [

          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<int?>(
                    key: ValueKey<int?>(_selectedLibraryId),
                    initialValue: _selectedLibraryId,
                    decoration: const InputDecoration(
                      labelText: 'Library',
                      isDense: true,
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      const DropdownMenuItem<int?>(value: null, child: Text('All Libraries')),
                      for (final lib in _libraries)
                        DropdownMenuItem<int?>(value: lib.id, child: Text(lib.name)),
                    ],
                    onChanged: (value) {
                      _searchController.clear();
                      setState(() {
                        _selectedLibraryId = value;
                        _searchQuery = '';
                      });
                      _load();
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<_SortBy>(
                    initialValue: _sortBy,
                    decoration: const InputDecoration(
                      labelText: 'Sort by',
                      isDense: true,
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(value: _SortBy.name, child: Text('Name')),
                      DropdownMenuItem(
                          value: _SortBy.sizeLargest, child: Text('Size (largest first)')),
                      DropdownMenuItem(
                          value: _SortBy.sizeSmallest, child: Text('Size (smallest first)')),
                    ],
                    onChanged: (value) {
                      if (value == null) return;
                      setState(() => _sortBy = value);
                      _load();
                    },
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      labelText: 'Filter by name or path',
                      isDense: true,
                      border: const OutlineInputBorder(),
                      suffixIcon: _searchController.text.isEmpty && _searchQuery.isEmpty
                          ? null
                          : IconButton(
                        icon: const Icon(Icons.clear),
                        tooltip: 'Clear search',
                        onPressed: _clearSearch,
                      ),
                    ),
                    onChanged: (_) => setState(() {}),
                    onSubmitted: (_) => _submitSearch(),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton.icon(
                  onPressed: _submitSearch,
                  icon: const Icon(Icons.search),
                  label: const Text('Search'),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : Builder(
              builder: (context) {
                final designs = _files.where((f) {
                  final fmt = f.format.trim().toLowerCase();
                  return fmt == 'pes' || fmt == 'pec';
                }).toList();

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      color: Theme.of(context).colorScheme.surfaceContainerLowest,
                      child: Row(
                        children: [
                          Icon(
                            Icons.filter_list,
                            size: 16,
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _countSummaryText(designs),
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          if (_searchQuery.isNotEmpty)
                            TextButton(
                              onPressed: _clearSearch,
                              child: const Text('Clear filter'),
                            ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    Expanded(
                      child: designs.isEmpty
                          ? Center(
                        child: Text(
                          _searchQuery.trim().isNotEmpty
                              ? 'No designs found matching "${_searchQuery.trim()}".'
                              : 'No designs found. Load a library first.',
                        ),
                      )
                          : ListView.separated(
                        itemCount: designs.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final f = designs[index];
                          return ListTile(
                            leading: FileThumbnail(absolutePath: f.absolutePath),
                            title: Text(f.fileName),
                            subtitle: Text(
                              '${_sizeLabel(f)}\n${p.dirname(f.absolutePath)}',
                            ),
                            isThreeLine: true,
                            trailing: Text(f.format.toUpperCase()),
                            onTap: () => _openPreview(f),
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}