import 'dart:typed_data';

import '../../domain/entities/product.dart';
import '../../domain/entities/virtual_try_on_result.dart';
import '../../domain/repositories/virtual_try_on_repository.dart';
import '../sources/virtual_try_on_remote_data_source.dart';

class VirtualTryOnRepositoryImpl implements VirtualTryOnRepository {
  VirtualTryOnRepositoryImpl({
    required VirtualTryOnRemoteDataSource remoteDataSource,
  }) : _remoteDataSource = remoteDataSource;

  final VirtualTryOnRemoteDataSource _remoteDataSource;

  @override
  Future<VirtualTryOnResult> generatePreview({
    required Product product,
    required Uint8List userImageBytes,
    required String userImageMimeType,
    String? stylePrompt,
  }) {
    return _remoteDataSource.generatePreview(
      product: product,
      userImageBytes: userImageBytes,
      userImageMimeType: userImageMimeType,
      stylePrompt: stylePrompt,
    );
  }
}
