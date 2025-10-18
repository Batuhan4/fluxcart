import '../entities/product.dart';
import '../repositories/product_repository.dart';

class SearchProducts {
  const SearchProducts(this.repository);

  final ProductRepository repository;

  Future<List<Product>> call(String query) {
    return repository.searchProducts(query);
  }
}
