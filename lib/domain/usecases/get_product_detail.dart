import '../entities/product.dart';
import '../repositories/product_repository.dart';

class GetProductDetail {
  const GetProductDetail(this.repository);

  final ProductRepository repository;

  Future<Product> call(String id) {
    return repository.getProductById(id);
  }
}
