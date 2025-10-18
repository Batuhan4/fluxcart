import 'dart:typed_data';

import 'package:equatable/equatable.dart';

import '../../../domain/entities/product.dart';

enum TryOnStatus {
  initial,
  loadingProduct,
  ready,
  generating,
  success,
  failure,
}

class TryOnState extends Equatable {
  const TryOnState({
    this.status = TryOnStatus.initial,
    this.product,
    this.userImageBytes,
    this.userImageMimeType,
    this.previewBytes,
    this.description,
    this.errorMessage,
    this.stylePrompt = '',
  });

  final TryOnStatus status;
  final Product? product;
  final Uint8List? userImageBytes;
  final String? userImageMimeType;
  final Uint8List? previewBytes;
  final String? description;
  final String? errorMessage;
  final String stylePrompt;

  bool get hasUserImage => userImageBytes != null;
  bool get canGenerate =>
      product != null &&
      userImageBytes != null &&
      userImageMimeType != null &&
      status != TryOnStatus.generating;

  TryOnState copyWith({
    TryOnStatus? status,
    Object? product = _undefined,
    Object? userImageBytes = _undefined,
    Object? userImageMimeType = _undefined,
    Object? previewBytes = _undefined,
    Object? description = _undefined,
    Object? errorMessage = _undefined,
    String? stylePrompt,
  }) {
    return TryOnState(
      status: status ?? this.status,
      product: identical(product, _undefined)
          ? this.product
          : product as Product?,
      userImageBytes: identical(userImageBytes, _undefined)
          ? this.userImageBytes
          : userImageBytes as Uint8List?,
      userImageMimeType: identical(userImageMimeType, _undefined)
          ? this.userImageMimeType
          : userImageMimeType as String?,
      previewBytes: identical(previewBytes, _undefined)
          ? this.previewBytes
          : previewBytes as Uint8List?,
      description: identical(description, _undefined)
          ? this.description
          : description as String?,
      errorMessage: identical(errorMessage, _undefined)
          ? this.errorMessage
          : errorMessage as String?,
      stylePrompt: stylePrompt ?? this.stylePrompt,
    );
  }

  TryOnState clearPreview() {
    return copyWith(previewBytes: null, description: null);
  }

  @override
  List<Object?> get props => [
    status,
    product,
    userImageBytes,
    userImageMimeType,
    previewBytes,
    description,
    errorMessage,
    stylePrompt,
  ];
}

const _undefined = Object();
