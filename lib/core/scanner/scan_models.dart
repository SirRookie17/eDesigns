/// One decoded, hashed file found during a scan. Deliberately a plain
/// class with only primitive fields (no drift types, no Flutter types)
/// so it can cross an isolate boundary cleanly and be constructed in
/// tests without touching the database.
class ScannedFile {
  final String absolutePath;

  /// Path segments between the library root and this file, e.g.
  /// ["Animals", "Birds"] for a file at
  /// `<libraryRoot>/Animals/Birds/robin.pes`. Empty for a file sitting
  /// directly in the library root.
  final List<String> folderPath;

  final String fileName;
  final String format; // 'pec' or 'pes'
  final int sizeBytes;
  final String sha256;
  final String contentFingerprint;
  final int? widthTenthsMm;
  final int? heightTenthsMm;
  final int? stitchCount;
  final int? threadCount;
  final DateTime fileModifiedAt;

  const ScannedFile({
    required this.absolutePath,
    required this.folderPath,
    required this.fileName,
    required this.format,
    required this.sizeBytes,
    required this.sha256,
    required this.contentFingerprint,
    required this.widthTenthsMm,
    required this.heightTenthsMm,
    required this.stitchCount,
    required this.threadCount,
    required this.fileModifiedAt,
  });
}

/// A file the scanner found but couldn't decode — still worth showing
/// the user rather than silently dropping, since a corrupt or
/// unrecognized file in her library is something she'd want to know
/// about, not have vanish.
class ScanFailure {
  final String absolutePath;
  final String reason;
  const ScanFailure({required this.absolutePath, required this.reason});
}

class ScanResult {
  final List<ScannedFile> files;
  final List<ScanFailure> failures;
  final Duration elapsed;

  const ScanResult({
    required this.files,
    required this.failures,
    required this.elapsed,
  });

  int get totalFound => files.length + failures.length;
}
