import 'dart:io';
import 'dart:typed_data';

import 'package:edesigns/features/preview/thumbnail_renderer.dart';
import 'package:edesigns_reader/edesigns_reader.dart';

/// Reads, decodes, and renders a thumbnail for a design file, caching
/// the result in memory for the life of the app run.
///
/// This is deliberately the simple version: an in-memory `Map`, not a
/// disk cache keyed by content hash. That's the right next step once
/// real libraries are big enough to make repeated app launches feel
/// slow — see the note in the README this shipped with. Until then,
/// this avoids the actually-expensive part (re-decoding a file's whole
/// stitch list every time a list scrolls past it) with the least code.
class ThumbnailCache {
  ThumbnailCache._();
  static final ThumbnailCache instance = ThumbnailCache._();

  final Map<String, Future<Uint8List>> _cache = {};

  /// Returns a small PNG thumbnail for the design file at [absolutePath].
  /// Throws if the file is missing, unreadable, or fails to decode —
  /// callers should catch this (a moved/deleted file in her library
  /// shouldn't crash the whole list, just that one row).
  Future<Uint8List> thumbnailFor(String absolutePath, {int size = 96}) {
    return _cache.putIfAbsent(absolutePath, () async {
      final bytes = await File(absolutePath).readAsBytes();
      final design = readEmbroideryDesign(bytes);
      return renderThumbnailPng(design, size: size);
    });
  }

  /// Drops one file's cached thumbnail — call this after a rescan
  /// notices the file changed (different hash), so a stale thumbnail
  /// doesn't linger for the rest of the session.
  void invalidate(String absolutePath) {
    _cache.remove(absolutePath);
  }

  void clear() => _cache.clear();
}
