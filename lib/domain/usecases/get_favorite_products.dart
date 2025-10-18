import '../entities/product.dart';
import '../repositories/product_repository.dart';

class GetFavoriteProducts {
  const GetFavoriteProducts(this.repository);

  final ProductRepository repository;

  Future<List<Product>> call() {
    return repository.getFavoriteProducts();
  }
}
