import '../models/product_model.dart';

/// Contract for persisting and retrieving locally cached products.
abstract class ProductLocalDataSource {
  Future<List<ProductModel>> getCachedProducts();

  Future<void> cacheProducts(List<ProductModel> products);
}

/// Simple in-memory cache used for the initial scaffolding.
class ProductLocalDataSourceInMemory implements ProductLocalDataSource {
  List<ProductModel> _products = const [];

  @override
  Future<void> cacheProducts(List<ProductModel> products) async {
    _products = List<ProductModel>.from(products);
  }

  @override
  Future<List<ProductModel>> getCachedProducts() async {
    return List<ProductModel>.from(_products);
  }
}
