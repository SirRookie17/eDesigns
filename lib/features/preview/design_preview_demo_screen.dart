import 'dart:io';

import 'package:edesigns_reader/edesigns_reader.dart';
import 'package:flutter/material.dart';

import 'design_preview.dart';

/// A throwaway screen for trying the preview renderer against real
/// files before the file-browsing UI exists. Paste a full path to a
/// .pec or .pes file and press Load.
///
/// This intentionally doesn't add a file-picker dependency yet — that
/// belongs with the library-browsing feature, not this one. Wire this
/// screen into your app's routing (or just point main() at it directly)
/// to try it out.
class DesignPreviewDemoScreen extends StatefulWidget {
  const DesignPreviewDemoScreen({super.key});

  @override
  State<DesignPreviewDemoScreen> createState() =>
      _DesignPreviewDemoScreenState();
}

class _DesignPreviewDemoScreenState extends State<DesignPreviewDemoScreen> {
  final _pathController = TextEditingController();
  EmbroideryDesign? _design;
  String? _error;

  void _load() {
    final path = _pathController.text.trim();
    setState(() {
      _error = null;
      _design = null;
    });
    try {
      final bytes = File(path).readAsBytesSync();
      final design = readEmbroideryDesign(bytes);
      setState(() => _design = design);
    } catch (e) {
      setState(() => _error = e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('eDesigns — preview test')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _pathController,
                    decoration: const InputDecoration(
                      labelText: 'Full path to a .pec or .pes file',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _load(),
                  ),
                ),
                const SizedBox(width: 12),
                FilledButton(onPressed: _load, child: const Text('Load')),
              ],
            ),
            const SizedBox(height: 16),
            if (_error != null)
              Text(_error!, style: const TextStyle(color: Colors.red)),
            if (_design != null)
              Expanded(child: DesignPreview(design: _design!)),
          ],
        ),
      ),
    );
  }
}
