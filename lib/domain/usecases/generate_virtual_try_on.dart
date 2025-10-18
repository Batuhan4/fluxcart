import 'dart:typed_data';

import 'package:equatable/equatable.dart';

import '../entities/product.dart';
import '../entities/virtual_try_on_result.dart';
import '../repositories/virtual_try_on_repository.dart';

class GenerateVirtualTryOn {
  const GenerateVirtualTryOn(this._repository);

  final VirtualTryOnRepository _repository;

  Future<VirtualTryOnResult> call(GenerateVirtualTryOnParams params) {
    return _repository.generatePreview(
      product: params.product,
      userImageBytes: params.userImageBytes,
      userImageMimeType: params.userImageMimeType,
      stylePrompt: params.stylePrompt,
    );
  }
}

class GenerateVirtualTryOnParams extends Equatable {
  const GenerateVirtualTryOnParams({
    required this.product,
    required this.userImageBytes,
    required this.userImageMimeType,
    this.stylePrompt,
  });

  final Product product;
  final Uint8List userImageBytes;
  final String userImageMimeType;
  final String? stylePrompt;

  @override
  List<Object?> get props => [
    product,
    userImageBytes,
    userImageMimeType,
    stylePrompt,
  ];
}
