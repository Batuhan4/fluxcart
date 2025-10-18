import 'dart:typed_data';

import '../entities/product.dart';
import '../entities/virtual_try_on_result.dart';

abstract class VirtualTryOnRepository {
  Future<VirtualTryOnResult> generatePreview({
    required Product product,
    required Uint8List userImageBytes,
    required String userImageMimeType,
    String? stylePrompt,
  });
}
