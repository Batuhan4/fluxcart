import 'package:flutter/widgets.dart';

/// Resolves an [ImageProvider] for network or bundled asset paths.
ImageProvider<Object> resolveProductImage(String imageUrl) {
  if (imageUrl.toLowerCase().startsWith('http')) {
    return NetworkImage(imageUrl);
  }
  return AssetImage(imageUrl);
}
