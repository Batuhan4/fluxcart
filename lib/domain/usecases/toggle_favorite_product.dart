import '../entities/product.dart';
import '../repositories/product_repository.dart';

class ToggleFavoriteProduct {
  const ToggleFavoriteProduct(this.repository);

  final ProductRepository repository;

  Future<Product> call(String productId) {
    return repository.toggleFavorite(productId);
  }
}
