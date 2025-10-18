import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';
import '../models/product_model.dart';
import '../sources/product_local_data_source.dart';
import '../sources/product_remote_data_source.dart';

class ProductRepositoryImpl implements ProductRepository {
  ProductRepositoryImpl({
    required ProductRemoteDataSource remoteDataSource,
    required ProductLocalDataSource localDataSource,
  }) : _remoteDataSource = remoteDataSource,
       _localDataSource = localDataSource;

  final ProductRemoteDataSource _remoteDataSource;
  final ProductLocalDataSource _localDataSource;

  List<ProductModel> _memoryCache = const [];

  Future<List<ProductModel>> _resolveProducts() async {
    if (_memoryCache.isNotEmpty) {
      return _memoryCache;
    }

    final cached = await _localDataSource.getCachedProducts();
    if (cached.isNotEmpty) {
      _memoryCache = cached;
      return cached;
    }

    final remote = await _remoteDataSource.fetchProducts();
    _memoryCache = remote;
    await _localDataSource.cacheProducts(remote);
    return remote;
  }

  @override
  Future<List<Product>> getFeaturedProducts() async {
    final products = await _resolveProducts();
    return products.take(4).toList();
  }

  @override
  Future<Product> getProductById(String id) async {
    final products = await _resolveProducts();
    final product = products.firstWhere((item) => item.id == id);
    return product;
  }

  @override
  Future<List<Product>> getProductsByCategory(String category) async {
    final products = await _resolveProducts();
    return products
        .where(
          (product) => product.category.toLowerCase() == category.toLowerCase(),
        )
        .toList();
  }

  @override
  Future<List<Product>> getFavoriteProducts() async {
    final products = await _resolveProducts();
    return products.where((product) => product.isFavorite).toList();
  }

  @override
  Future<List<Product>> searchProducts(String query) async {
    final products = await _resolveProducts();
    if (query.isEmpty) {
      return products;
    }

    final lowerQuery = query.toLowerCase();
    return products
        .where(
          (product) =>
              product.name.toLowerCase().contains(lowerQuery) ||
              product.description.toLowerCase().contains(lowerQuery),
        )
        .toList();
  }

  @override
  Future<Product> toggleFavorite(String productId) async {
    final products = await _resolveProducts();
    final index = products.indexWhere((product) => product.id == productId);
    if (index == -1) {
      throw StateError('Product $productId not found');
    }
    final existing = products[index];
    final updated = ProductModel.fromProduct(
      existing,
    ).copyWithModel(isFavorite: !existing.isFavorite);
    final updatedList = List<ProductModel>.from(products);
    updatedList[index] = updated;
    _memoryCache = updatedList;
    await _localDataSource.cacheProducts(updatedList);
    return updated;
  }
}
