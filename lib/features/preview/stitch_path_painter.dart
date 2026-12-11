import 'package:edesigns_reader/edesigns_reader.dart';
import 'package:flutter/material.dart';

/// Draws an [EmbroideryDesign] as a stitch-accurate line drawing, in the
/// real thread colors, scaled to fit the paint area.
///
/// Jump and trim moves are never drawn as lines — only the segments
/// between two consecutive [StitchKind.stitch] points are, so the
/// picture looks like the finished embroidery rather than a scribble
/// with travel lines crossing it.
class StitchPathPainter extends CustomPainter {
  final EmbroideryDesign design;

  /// Stroke width in logical pixels, before design-to-canvas scaling.
  /// Real embroidery stitches are roughly 0.3-0.5mm of thread width;
  /// this is a display choice, not a physical measurement.
  final double strokeWidth;

  /// Background painted behind the stitches. Embroidery is usually
  /// digitized against a light fabric, so white is the sane default;
  /// pass null to leave it transparent (e.g. when compositing over a
  /// fabric-colored container already).
  final Color? background;

  StitchPathPainter({
    required this.design,
    this.strokeWidth = 1.2,
    this.background = Colors.white,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (background != null) {
      canvas.drawRect(Offset.zero & size, Paint()..color = background!);
    }
    if (design.stitches.isEmpty) return;

    final transform = _fitTransform(design, size);

    // Group stitches into runs of one color each, split at every
    // colorChange marker (and there's always at least one run, for the
    // first thread, even with zero explicit color-change markers).
    var threadIndex = 0;
    Path? currentPath;
    Offset? lastPoint;
    var havePenDown = false;

    void flush() {
      if (currentPath == null) return;
      final color = threadIndex < design.threads.length
          ? _colorFromHex(design.threads[threadIndex].hex)
          : Colors.black;
      final paint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      canvas.drawPath(currentPath!, paint);
      currentPath = null;
    }

    for (final s in design.stitches) {
      final p = transform(Offset(s.x.toDouble(), s.y.toDouble()));

      switch (s.kind) {
        case StitchKind.stitch:
          currentPath ??= Path();
          if (havePenDown && lastPoint != null) {
            currentPath!.lineTo(p.dx, p.dy);
          } else {
            currentPath!.moveTo(p.dx, p.dy);
          }
          havePenDown = true;
          lastPoint = p;
          break;

        case StitchKind.jump:
        case StitchKind.trim:
          // Travel move: don't draw a line, just relocate the pen so
          // the next stitch starts fresh instead of connecting across
          // the gap.
          havePenDown = false;
          lastPoint = p;
          break;

        case StitchKind.colorChange:
          flush();
          threadIndex++;
          havePenDown = false;
          lastPoint = p;
          break;

        case StitchKind.end:
          break;
      }
    }
    flush();
  }

  @override
  bool shouldRepaint(covariant StitchPathPainter oldDelegate) {
    return oldDelegate.design != design ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.background != background;
  }
}

/// Builds a function mapping design-space points (0.1mm units) into
/// canvas-space points, scaled to fit [size] with a small margin, and
/// centered. Uniform scale on both axes, so the design never looks
/// stretched.
Offset Function(Offset) _fitTransform(EmbroideryDesign design, Size size) {
  const marginFraction = 0.06; // 6% breathing room on each side

  final minX = design.stitches.map((s) => s.x).reduce((a, b) => a < b ? a : b);
  final maxX = design.stitches.map((s) => s.x).reduce((a, b) => a > b ? a : b);
  final minY = design.stitches.map((s) => s.y).reduce((a, b) => a < b ? a : b);
  final maxY = design.stitches.map((s) => s.y).reduce((a, b) => a > b ? a : b);

  final designW = (maxX - minX).toDouble();
  final designH = (maxY - minY).toDouble();

  final usableW = size.width * (1 - 2 * marginFraction);
  final usableH = size.height * (1 - 2 * marginFraction);

  final scaleX = designW > 0 ? usableW / designW : 1.0;
  final scaleY = designH > 0 ? usableH / designH : 1.0;
  final scale = scaleX < scaleY ? scaleX : scaleY;

  final scaledW = designW * scale;
  final scaledH = designH * scale;
  final offsetX = (size.width - scaledW) / 2;
  final offsetY = (size.height - scaledH) / 2;

  return (Offset p) {
    final x = offsetX + (p.dx - minX) * scale;
    final y = offsetY + (p.dy - minY) * scale;
    return Offset(x, y);
  };
}

Color _colorFromHex(String hex) {
  final cleaned = hex.replaceFirst('#', '');
  final value = int.parse(cleaned, radix: 16);
  return Color(0xFF000000 | value);
}
