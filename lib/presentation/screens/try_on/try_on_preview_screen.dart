import 'dart:typed_data';

import 'package:flutter/material.dart';

/// Displays the generated try-on image on its own page with zoom support.
class TryOnPreviewScreen extends StatelessWidget {
  const TryOnPreviewScreen({super.key, required this.previewBytes});

  final Uint8List previewBytes;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Try-On Preview')),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Hero(
              tag: 'tryOnPreview',
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: InteractiveViewer(
                  minScale: 0.8,
                  maxScale: 4,
                  child: Image.memory(
                    previewBytes,
                    fit: BoxFit.contain,
                    gaplessPlayback: true,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
