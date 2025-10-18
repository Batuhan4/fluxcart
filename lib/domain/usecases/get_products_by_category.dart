import '../entities/product.dart';
import '../repositories/product_repository.dart';

class GetProductsByCategory {
  const GetProductsByCategory(this.repository);

  final ProductRepository repository;

  Future<List<Product>> call(String category) {
    return repository.getProductsByCategory(category);
  }
}
