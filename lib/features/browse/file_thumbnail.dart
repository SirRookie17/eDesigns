import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'thumbnail_cache.dart';

/// A single design thumbnail, loaded lazily and cached. Shows a spinner
/// while decoding and a broken-file icon if the source file is missing
/// or fails to parse — a moved or corrupted file in her library
/// shouldn't break the list, just that one tile.
class FileThumbnail extends StatelessWidget {
  final String absolutePath;
  final double size;

  const FileThumbnail({super.key, required this.absolutePath, this.size = 56});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: FutureBuilder<Uint8List>(
        future: ThumbnailCache.instance.thumbnailFor(
          absolutePath,
          size: (size * 2).round(), // render at 2x for crisp scaling
        ),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Tooltip(
              message: 'Could not read this file:\n${snapshot.error}',
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Icon(Icons.broken_image_outlined, color: Colors.red),
              ),
            );
          }
          if (!snapshot.hasData) {
            return const Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            );
          }
          return ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: Image.memory(
              snapshot.data!,
              fit: BoxFit.contain,
              gaplessPlayback: true,
            ),
          );
        },
      ),
    );
  }
}
