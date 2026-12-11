/// One file found while scanning a source folder to import into the
/// Master Library. Every file in the source gets one of these — not
/// just .pec/.pes files — since the import copies/moves everything
/// (ART, DST, HUS, JEF, PCS, SEW, VIP, etc. included), even though only
/// .pec/.pes files are decoded, hashed, and checked for duplicates.
class ImportCandidate {
  final String absolutePath;

  /// Folder segments between the picked source root and this file,
  /// e.g. ["BC_Butterflies_Applique"] — this is exactly what gets
  /// mirrored under the Master root, so the folder structure a
  /// download or a NAS folder already has is preserved automatically.
  final List<String> relativeFolderPath;

  final String fileName;

  /// The file's own last-modified time on disk. Used as a tiebreak
  /// when deciding which of several within-source duplicates to keep.
  final DateTime fileModifiedAt;

  /// True only for files that sniffed as a real PEC or PES file.
  final bool isEmbroideryFile;

  /// Set only when [isEmbroideryFile] is true and it decoded
  /// successfully.
  final String? format; // 'pec' or 'pes'
  final String? sha256;
  final String? contentFingerprint;

  /// Set when this looked like a PEC/PES file by extension but failed
  /// to decode (corrupt, or a false-positive extension). The file is
  /// still imported as a plain pass-through — nothing purchased gets
  /// silently dropped — it just can't be checked against the Master
  /// for duplicates.
  final String? decodeError;

  const ImportCandidate({
    required this.absolutePath,
    required this.relativeFolderPath,
    required this.fileName,
    required this.fileModifiedAt,
    required this.isEmbroideryFile,
    this.format,
    this.sha256,
    this.contentFingerprint,
    this.decodeError,
  });
}

class ImportScanResult {
  final List<ImportCandidate> files;
  final Duration elapsed;
  const ImportScanResult({required this.files, required this.elapsed});
}

/// The outcome of actually running an import (copying/moving files and
/// re-syncing the database), shown to the person as a final summary.
class ImportSummary {
  final int imported;
  final int replaced;
  final int skipped;
  final List<String> failures; // human-readable, one per failed file

  const ImportSummary({
    required this.imported,
    required this.replaced,
    required this.skipped,
    required this.failures,
  });
}
