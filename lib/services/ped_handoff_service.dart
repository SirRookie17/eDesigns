
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class PedHandoffResult {
  const PedHandoffResult({
    required this.success,
    required this.stagingPath,
    required this.message,
  });

  final bool success;
  final String stagingPath;
  final String message;
}

class PedHandoffService {
  static const List<String> _defaultExeCandidates = [
    r'C:\Program Files (x86)\Brother\PED-Basic\PED-Basic.exe',
    r'C:\Program Files\Brother\PED-Basic\PED-Basic.exe',
    r'C:\Program Files (x86)\Brother\PED-BASIC\PED-Basic.exe',
    r'C:\Program Files\Brother\PED-BASIC\PED-Basic.exe',
  ];

  Future<Directory> getOrCreateStagingDirectory({String? customFolder}) async {
    final Directory dir;
    if (customFolder != null && customFolder.trim().isNotEmpty) {
      dir = Directory(customFolder.trim());
    } else {
      final docsDir = await getApplicationDocumentsDirectory();
      dir = Directory(p.join(docsDir.path, 'eDesigns', 'PED_Staging'));
    }

    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<String?> resolvePedBasicExecutable({String? savedExePath}) async {
    final candidates = <String>[
      if (savedExePath != null && savedExePath.trim().isNotEmpty)
        savedExePath.trim(),
      ..._defaultExeCandidates,
    ];

    for (final candidate in candidates) {
      if (await File(candidate).exists()) {
        return candidate;
      }
    }
    return null;
  }

  Future<PedHandoffResult> stageFilesAndLaunchPedBasic({
    required List<File> sourceFiles,
    String? customStagingFolder,
    String? savedPedBasicExePath,
    bool clearExistingFirst = true,
  }) async {
    if (!Platform.isWindows) {
      return const PedHandoffResult(
        success: false,
        stagingPath: '',
        message: 'PED-Basic launching is only supported on Windows.',
      );
    }

    final stagingDir =
    await getOrCreateStagingDirectory(customFolder: customStagingFolder);

    if (clearExistingFirst) {
      await for (final entity in stagingDir.list()) {
        await entity.delete(recursive: true);
      }
    }

    for (final source in sourceFiles) {
      if (!await source.exists()) {
        return PedHandoffResult(
          success: false,
          stagingPath: stagingDir.path,
          message: 'Source design not found: ${source.path}',
        );
      }
      final targetPath = p.join(stagingDir.path, p.basename(source.path));
      await source.copy(targetPath);
    }

    final exePath =
    await resolvePedBasicExecutable(savedExePath: savedPedBasicExePath);
    if (exePath == null) {
      return PedHandoffResult(
        success: false,
        stagingPath: stagingDir.path,
        message:
        'Exported ${sourceFiles.length} file(s) to ${stagingDir.path}, but PED-Basic.exe was not found automatically.',
      );
    }

    try {
      await Process.start(
        exePath,
        const [],
        workingDirectory: p.dirname(exePath),
        mode: ProcessStartMode.detached,
      );
      return PedHandoffResult(
        success: true,
        stagingPath: stagingDir.path,
        message:
        'Exported ${sourceFiles.length} file(s) to ${stagingDir.path} and launched PED-Basic.',
      );
    } on ProcessException catch (e) {
      return PedHandoffResult(
        success: false,
        stagingPath: stagingDir.path,
        message:
        'Files staged in ${stagingDir.path}, but PED-Basic failed to start (${e.message}).',
      );
    } catch (e) {
      return PedHandoffResult(
        success: false,
        stagingPath: stagingDir.path,
        message:
        'Files staged in ${stagingDir.path}, but an unexpected error occurred: $e',
      );
    }
  }

  Future<void> openFolderInExplorer(String folderPath) async {
    if (!Platform.isWindows || folderPath.isEmpty) return;
    await Process.start(
      'explorer.exe',
      [folderPath],
      mode: ProcessStartMode.detached,
    );
  }
}