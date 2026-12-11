import 'package:edesigns_reader/edesigns_reader.dart';
import 'package:flutter/material.dart';

import 'stitch_path_painter.dart';

enum SizeUnit { mm, inches, both }

/// A ready-to-use single-file preview: the stitch drawing, the design
/// size (in mm, inches, or both), and the thread color sequence. This
/// is requirement 7 from the spec — "open a single file preview,
/// showing design size and design colors."
///
/// Drop this into a screen or a dialog; it doesn't do any file I/O
/// itself, so it works the same whether the design came from disk, a
/// network share, or an in-memory test fixture.
class DesignPreview extends StatelessWidget {
  final EmbroideryDesign design;
  final SizeUnit unit;

  const DesignPreview({
    super.key,
    required this.design,
    this.unit = SizeUnit.both,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(color: Theme.of(context).dividerColor),
              borderRadius: BorderRadius.circular(4),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: CustomPaint(
                painter: StitchPathPainter(design: design),
                child: const SizedBox.expand(),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              _sizeLabel(design, unit),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text(
              '${design.stitchCount} stitches · ${design.threads.length} colors',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        const SizedBox(height: 8),
        _ColorSequence(threads: design.threads),
      ],
    );
  }
}

String _sizeLabel(EmbroideryDesign design, SizeUnit unit) {
  final mm = '${design.widthMm.toStringAsFixed(1)} × '
      '${design.heightMm.toStringAsFixed(1)} mm';
  final inches = '${design.widthInches.toStringAsFixed(2)} × '
      '${design.heightInches.toStringAsFixed(2)} in';
  switch (unit) {
    case SizeUnit.mm:
      return mm;
    case SizeUnit.inches:
      return inches;
    case SizeUnit.both:
      return '$mm  ($inches)';
  }
}

/// The ordered strip of thread swatches — shows the sequence she'd load
/// thread in, not just a jumbled set of colors used.
class _ColorSequence extends StatelessWidget {
  final List<ThreadColor> threads;
  const _ColorSequence({required this.threads});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (var i = 0; i < threads.length; i++)
          Tooltip(
            message: '${i + 1}. ${threads[i].name}',
            child: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: _colorFromHex(threads[i].hex),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.black26, width: 0.5),
              ),
            ),
          ),
      ],
    );
  }
}

Color _colorFromHex(String hex) {
  final cleaned = hex.replaceFirst('#', '');
  final value = int.parse(cleaned, radix: 16);
  return Color(0xFF000000 | value);
}
