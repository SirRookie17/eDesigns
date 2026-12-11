import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

// Adjust package imports to match your project name and paths
import 'package:edesigns/core/db/app_database.dart';

enum DestinationKind {
  jumpDrive,
  pedBasic,
}

class TransferDestination {
  const TransferDestination({
    required this.id,
    required this.label,
    required this.kind,
    required this.capacityBytes,
    this.targetPath,
    this.capacityNote,
  });

  final String id;
  final String label;
  final DestinationKind kind;
  final int capacityBytes;
  final String? targetPath;
  final String? capacityNote;
}

class StagedDesignItem {
  const StagedDesignItem({
    required this.entry,
    required this.fileSizeBytes,
  });

  final FileEntry entry;
  final int fileSizeBytes;
}

class StagedDesign {
  const StagedDesign({
    required this.entry,
    required this.sizeBytes,
  });

  final FileEntry entry;
  final int sizeBytes;
}

class DesignTransferScreen extends StatefulWidget {
  const DesignTransferScreen({
    super.key,
    required this.db,
    required this.sourceTitle,
    required this.sourceFiles,
    required this.destinations,
  });

  final AppDatabase db;
  final String sourceTitle; // e.g., "Stitch Queue" or "Project: Baby Quilt"
  final List<FileEntry> sourceFiles;
  final List<TransferDestination> destinations;

  @override
  State<DesignTransferScreen> createState() => _DesignTransferScreenState();
}

class _DesignTransferScreenState extends State<DesignTransferScreen> {
  late TransferDestination _selectedDestination;
  String? _activeTargetPath;
  bool _targetExists = false;
  int _activeCapacityBytes = 0;
  final Map<int, int> _fileSizes = {};
  final List<StagedDesign> _staged = [];
  bool _loadingSizes = true;
  bool _writing = false;

  @override
  void initState() {
    super.initState();
    _selectedDestination = widget.destinations.first;
    _syncDestinationState(_selectedDestination);
    _resolveFileSizes();
  }

  void _syncDestinationState(TransferDestination dest) {
    _selectedDestination = dest;
    _activeTargetPath = dest.targetPath;
    _activeCapacityBytes = dest.capacityBytes;
    _refreshTargetStatus();
  }

  Future<void> _refreshTargetStatus() async {
    final rawPath = _activeTargetPath?.trim();
    if (rawPath == null || rawPath.isEmpty) {
      if (!mounted) return;
      setState(() {
        _targetExists = false;
        if (_selectedDestination.kind == DestinationKind.jumpDrive) {
          _activeCapacityBytes = 0;
        }
      });
      return;
    }

    final exists = await Directory(rawPath).exists();
    int? detectedBytes;
    if (exists && _selectedDestination.kind == DestinationKind.jumpDrive) {
      detectedBytes = await _tryGetAvailableSpaceBytes(rawPath);
    }

    if (!mounted) return;
    setState(() {
      _targetExists = exists;
      if (detectedBytes != null) {
        _activeCapacityBytes = detectedBytes;
      }
    });
  }
  int get _effectiveCapacityBytes {
    if (_selectedDestination.kind == DestinationKind.jumpDrive) {
      return _activeCapacityBytes;
    }
    return _selectedDestination.capacityBytes;
  }
  Future<void> _pickJumpDriveFolder() async {
    final selectedPath = await FilePicker.getDirectoryPath(
      dialogTitle: 'Select Jump Drive or Target Folder',
    );
    if (selectedPath == null || !mounted) return;

    setState(() {
      _activeTargetPath = selectedPath;
    });
    await _refreshTargetStatus();
  }

  Future<void> _resolveFileSizes() async {
    final sizes = <int, int>{};
    for (final file in widget.sourceFiles) {
      try {
        final len = await File(file.absolutePath).length();
        sizes[file.id] = len;
      } catch (_) {
        sizes[file.id] = 0;
      }
    }
    if (!mounted) return;
    setState(() {
      _fileSizes
        ..clear()
        ..addAll(sizes);
      _loadingSizes = false;
    });
  }

  Future<int?> _tryGetAvailableSpaceBytes(String folderPath) async {
    if (Platform.isWindows) {
      final match = RegExp(r'^([A-Za-z]):').firstMatch(folderPath.trim());
      if (match == null) return null;

      final driveLetter = match.group(1)!.toUpperCase();
      try {
        final result = await Process.run(
          'powershell',
          [
            '-NoProfile',
            '-NonInteractive',
            '-Command',
            "([System.IO.DriveInfo]::new('${driveLetter}:')).AvailableFreeSpace",
          ],
        );
        if (result.exitCode != 0) return null;
        final parsed = int.tryParse(result.stdout.toString().trim());
        return (parsed != null && parsed > 0) ? parsed : null;
      } catch (_) {
        return null;
      }
    }

    if (Platform.isMacOS) {
      try {
        final result = await Process.run('df', ['-k', folderPath]);
        if (result.exitCode != 0) return null;

        final lines = result.stdout
            .toString()
            .split('\n')
            .map((l) => l.trim())
            .where((l) => l.isNotEmpty)
            .toList();

        // df -k header is line 0; filesystem row is line 1 (or last non-empty line)
        if (lines.length < 2) return null;
        final tokens = lines.last.split(RegExp(r'\s+'));
        // Columns in macOS `df -k`: Filesystem, 1024-blocks, Used, Available, Capacity, ...
        if (tokens.length < 4) return null;

        final availKb = int.tryParse(tokens[3]);
        return (availKb != null && availKb > 0) ? availKb * 1024 : null;
      } catch (_) {
        return null;
      }
    }

    return null;
  }

  int get _stagedBytes =>
      _staged.fold<int>(0, (sum, item) => sum + item.sizeBytes);

  bool get _hasKnownCapacity =>
      _selectedDestination.kind == DestinationKind.pedBasic ||
          (_activeTargetPath != null &&
              _activeTargetPath!.trim().isNotEmpty &&
              _targetExists &&
              _effectiveCapacityBytes > 0);

  int get _remainingBytes => _effectiveCapacityBytes - _stagedBytes;

  bool get _canWrite {
    if (_writing || _staged.isEmpty || _remainingBytes < 0) return false;

    if (_selectedDestination.kind == DestinationKind.jumpDrive) {
      final path = _activeTargetPath?.trim();
      return _targetExists && path != null && path.isNotEmpty;
    }

    // Enable once PED-Basic card/writer validation is added
    return false;
  }

  String _formatBytes(int bytes) {
    final isNegative = bytes < 0;
    final abs = bytes.abs();
    String formatted;
    if (abs >= 1024 * 1024) {
      formatted = '${(abs / (1024 * 1024)).toStringAsFixed(2)} MB';
    } else if (abs >= 1024) {
      formatted = '${(abs / 1024).toStringAsFixed(1)} KB';
    } else {
      formatted = '$abs B';
    }
    return isNegative ? '-$formatted' : formatted;
  }

  void _addToStaged(FileEntry entry) {
    final alreadyStaged = _staged.any((s) => s.entry.id == entry.id);
    if (alreadyStaged) return;

    final size = _fileSizes[entry.id] ?? 0;
    if (_hasKnownCapacity && size > _remainingBytes) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Not enough space on ${_selectedDestination.label} '
                '(${_formatBytes(size)} needed, ${_formatBytes(_remainingBytes)} left).',
          ),
        ),
      );
      return;
    }

    setState(() {
      _staged.add(StagedDesign(entry: entry, sizeBytes: size));
    });
  }

  void _removeFromStaged(int index) {
    setState(() {
      _staged.removeAt(index);
    });
  }

  void _onDestinationChanged(TransferDestination? next) {
    if (next == null) return;
    _syncDestinationState(next);
  }

  Future<Directory> _resolveValidatedDirectory(TransferDestination dest) async {
    final rawPath = (dest.kind == DestinationKind.jumpDrive
        ? _activeTargetPath
        : dest.targetPath)
        ?.trim();

    if (rawPath == null || rawPath.isEmpty) {
      throw StateError('No folder selected for ${dest.label}.');
    }

    final dir = Directory(rawPath);
    if (!await dir.exists()) {
      throw FileSystemException(
        'Destination folder does not exist. Please check that the drive is connected.',
        rawPath,
      );
    }

    return dir;
  }

  Future<void> _writeToDestination() async {
    if (!_canWrite) return;

    setState(() => _writing = true);
    try {
      if (_selectedDestination.kind == DestinationKind.jumpDrive) {
        final targetDir = await _resolveValidatedDirectory(_selectedDestination);

        for (final item in _staged) {
          final srcFile = File(item.entry.absolutePath);
          if (!await srcFile.exists()) {
            throw FileSystemException(
              'Source file not found: ${item.entry.fileName}',
              item.entry.absolutePath,
            );
          }

          final destPath = '${targetDir.path}${Platform.pathSeparator}${item.entry.fileName}';
          await srcFile.copy(destPath);
        }

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Wrote ${_staged.length} design(s) to ${targetDir.path}',
            ),
          ),
        );
      } else {
        // PED-Basic requires explicit hardware/card transfer logic rather than blind folder copy.
        throw UnsupportedError(
          'PED-Basic write integration is not configured yet.',
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Write failed: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _writing = false);
      }
    }
  }
  @override
  Widget build(BuildContext context) {
    final effectiveCapacity = _effectiveCapacityBytes;
    final progress = effectiveCapacity > 0
        ? (_stagedBytes / effectiveCapacity).clamp(0.0, 1.0)
        : 0.0;
    return Scaffold(
      appBar: AppBar(
        title: Text('Send to Device >>>> ${widget.sourceTitle}'),
      ),
      body: _loadingSizes
          ? const Center(child: CircularProgressIndicator())
          : Column(
        children: [
          // Top bar: Destination picker + Capacity & Remaining meter
          Container(
            padding: const EdgeInsets.all(12),
            color: Theme.of(context).colorScheme.surfaceContainerLow,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_selectedDestination.kind == DestinationKind.jumpDrive) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _activeTargetPath != null && _activeTargetPath!.trim().isNotEmpty
                              ? (_targetExists
                              ? 'Folder: $_activeTargetPath'
                              : 'Folder not found: $_activeTargetPath')
                              : 'No jump drive folder selected',
                          style: Theme.of(context).textTheme.bodySmall,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton.icon(
                        onPressed: _pickJumpDriveFolder,
                        icon: const Icon(Icons.folder_open, size: 18),
                        label: const Text('Choose Folder'),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Text(
                      'Destination:',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<TransferDestination>(
                        initialValue: _selectedDestination,
                        decoration: const InputDecoration(
                          isDense: true,
                          border: OutlineInputBorder(),
                        ),
                        items: widget.destinations
                            .map(
                              (d) => DropdownMenuItem(
                            value: d,
                            child: Text(d.label),
                          ),
                        )
                            .toList(),
                        onChanged: _onDestinationChanged,
                      ),
                    ),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Staged: ${_formatBytes(_stagedBytes)} / '
                          'Capacity: ${_formatBytes(_effectiveCapacityBytes)}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      'Remaining: ${_formatBytes(_remainingBytes)}',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: _remainingBytes < 0
                            ? Theme.of(context).colorScheme.error
                            : Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                LinearProgressIndicator(value: progress),
                if (_selectedDestination.capacityNote != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    _selectedDestination.capacityNote!,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ],
            ),
          ),
          const Divider(height: 1),

          // Two-column body: Left = Source files, Right = Staged list + Write button
          Expanded(
            child: Row(
              children: [
                // Left: Source designs from Queue or Project
                Expanded(
                  flex: 1,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(
                          'Available (${widget.sourceFiles.length})',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                      ),
                      const Divider(height: 1),
                      Expanded(
                        child: ListView.separated(
                          itemCount: widget.sourceFiles.length,
                          separatorBuilder: (_, _) =>
                          const Divider(height: 1),
                          itemBuilder: (context, index) {
                            final file = widget.sourceFiles[index];
                            final size = _fileSizes[file.id] ?? 0;
                            final alreadyStaged =
                            _staged.any((s) => s.entry.id == file.id);
                            final fits = !_hasKnownCapacity || size <= _remainingBytes;

                            return ListTile(
                              title: Text(file.fileName),
                              subtitle: Text(_formatBytes(size)),
                              trailing: alreadyStaged
                                  ? const Icon(Icons.check_circle)
                                  : IconButton(
                                icon: const Icon(Icons.arrow_forward),
                                tooltip: 'Stage for transfer',
                                onPressed: fits
                                    ? () => _addToStaged(file)
                                    : null,
                              ),
                              onTap: (alreadyStaged || !fits)
                                  ? null
                                  : () => _addToStaged(file),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                const VerticalDivider(width: 1),

                // Right: Staged items to write
                Expanded(
                  flex: 1,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(
                          'Selected to Write (${_staged.length})',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                      ),
                      const Divider(height: 1),
                      Expanded(
                        child: _staged.isEmpty
                            ? const Center(
                          child: Text(
                            'Select designs on the left to stage them.',
                          ),
                        )
                            : ListView.separated(
                          itemCount: _staged.length,
                          separatorBuilder: (_, _) =>
                          const Divider(height: 1),
                          itemBuilder: (context, index) {
                            final item = _staged[index];
                            return ListTile(
                              title: Text(item.entry.fileName),
                              subtitle:
                              Text(_formatBytes(item.sizeBytes)),
                              trailing: IconButton(
                                icon: const Icon(Icons.remove_circle_outline),
                                tooltip: 'Remove from staged list',
                                onPressed: () =>
                                    _removeFromStaged(index),
                              ),
                            );
                          },
                        ),
                      ),
                      const Divider(height: 1),
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: FilledButton.icon(
                          onPressed: _canWrite ? _writeToDestination : null,
                          icon: _writing
                              ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          )
                              : const Icon(Icons.usb),
                          label: Text(
                            _writing
                                ? 'Writing...'
                                : 'Write to ${_selectedDestination.label}',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}