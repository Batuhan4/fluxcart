import '../entities/product.dart';
import '../repositories/product_repository.dart';

class GetFeaturedProducts {
  const GetFeaturedProducts(this.repository);

  final ProductRepository repository;

  Future<List<Product>> call() {
    return repository.getFeaturedProducts();
  }
}
