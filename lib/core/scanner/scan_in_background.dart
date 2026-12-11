import 'dart:isolate';

import 'scan_models.dart';
import 'library_scanner.dart';

/// Runs [scanLibrarySync] on a background isolate. Use this from UI
/// code; use [scanLibrarySync] directly in tests where you want a
/// synchronous, debuggable call stack.
///
/// This is intentionally the simple version: it returns one result
/// after the whole scan finishes, rather than streaming per-file
/// progress. For a library of a few thousand files this is a matter of
/// seconds, not minutes, so a single "Scanning..." spinner is enough
/// for now. If her libraries turn out to be big enough that a progress
/// bar becomes worth it, this is the function to replace with a
/// SendPort-based streaming version — worth doing only if the simple
/// version actually feels slow in practice.
Future<ScanResult> scanLibraryInBackground(String libraryRootPath) {
  return Isolate.run(() => scanLibrarySync(libraryRootPath));
}
