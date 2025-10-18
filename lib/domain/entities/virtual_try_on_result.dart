import 'dart:typed_data';

import 'package:equatable/equatable.dart';

/// Result returned by the virtual try-on generation pipeline.
class VirtualTryOnResult extends Equatable {
  const VirtualTryOnResult({required this.previewBytes, this.description});

  /// Binary data for the synthesized preview image.
  final Uint8List previewBytes;

  /// Optional natural-language description provided by the model.
  final String? description;

  @override
  List<Object?> get props => [previewBytes, description];
}
