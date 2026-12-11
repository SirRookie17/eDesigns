import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:edesigns_reader/edesigns_reader.dart';
import 'package:flutter/material.dart';

import 'stitch_path_painter.dart';

/// Renders [design] to PNG bytes at [size] pixels square, off-screen —
/// the same drawing [StitchPathPainter] does on-screen, but flattened
/// to an image you can cache to disk next to the source file, so the
/// three library views (by file, by library tree, by folder tree)
/// don't have to re-walk the stitch list every time they scroll.
///
/// Call this once per file the first time it's scanned, write the
/// result under a thumbnail cache directory keyed by the file's content
/// hash, and read the cached PNG on every subsequent view.
Future<Uint8List> renderThumbnailPng(
  EmbroideryDesign design, {
  int size = 160,
}) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final painter = StitchPathPainter(
    design: design,
    strokeWidth: 1.0,
    background: Colors.white,
  );
  painter.paint(canvas, Size(size.toDouble(), size.toDouble()));

  final picture = recorder.endRecording();
  final image = await picture.toImage(size, size);
  final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();

  if (byteData == null) {
    throw StateError('Failed to encode thumbnail PNG for '
        '${design.label ?? "(unlabeled design)"}');
  }
  return byteData.buffer.asUint8List();
}
