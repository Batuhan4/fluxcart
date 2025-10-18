import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/usecases/generate_virtual_try_on.dart';
import '../../../domain/usecases/get_product_detail.dart';
import 'try_on_state.dart';

class TryOnCubit extends Cubit<TryOnState> {
  TryOnCubit({
    required GetProductDetail getProductDetail,
    required GenerateVirtualTryOn generateVirtualTryOn,
  }) : _getProductDetail = getProductDetail,
       _generateVirtualTryOn = generateVirtualTryOn,
       super(const TryOnState());

  final GetProductDetail _getProductDetail;
  final GenerateVirtualTryOn _generateVirtualTryOn;

  Future<void> initialize({String? productId}) async {
    if (productId == null) {
      emit(state.copyWith(status: TryOnStatus.ready, product: null));
      return;
    }

    emit(
      state.copyWith(
        status: TryOnStatus.loadingProduct,
        errorMessage: null,
        product: null,
      ),
    );

    try {
      final product = await _getProductDetail(productId);
      emit(
        state.copyWith(
          status: TryOnStatus.ready,
          product: product,
          errorMessage: null,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: TryOnStatus.failure,
          errorMessage:
              'Unable to load product for try-on. ${error.toString()}',
        ),
      );
    }
  }

  void setUserImage({required Uint8List bytes, required String mimeType}) {
    emit(
      state.copyWith(
        status: TryOnStatus.ready,
        userImageBytes: bytes,
        userImageMimeType: mimeType,
        previewBytes: null,
        description: null,
        errorMessage: null,
      ),
    );
  }

  void updateStylePrompt(String prompt) {
    emit(state.copyWith(stylePrompt: prompt, errorMessage: null));
  }

  Future<void> generatePreview() async {
    final product = state.product;
    final userImage = state.userImageBytes;
    final mimeType = state.userImageMimeType;

    if (product == null) {
      emit(
        state.copyWith(
          errorMessage: 'Select a product before generating a preview.',
        ),
      );
      return;
    }

    if (userImage == null || mimeType == null) {
      emit(
        state.copyWith(errorMessage: 'Upload or capture a photo to continue.'),
      );
      return;
    }

    emit(state.copyWith(status: TryOnStatus.generating, errorMessage: null));

    try {
      final result = await _generateVirtualTryOn(
        GenerateVirtualTryOnParams(
          product: product,
          userImageBytes: userImage,
          userImageMimeType: mimeType,
          stylePrompt: state.stylePrompt.isEmpty ? null : state.stylePrompt,
        ),
      );

      emit(
        state.copyWith(
          status: TryOnStatus.success,
          previewBytes: result.previewBytes,
          description: result.description,
          errorMessage: null,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: TryOnStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  void clearError() {
    if (state.errorMessage != null) {
      emit(state.copyWith(errorMessage: null));
    }
  }
}
