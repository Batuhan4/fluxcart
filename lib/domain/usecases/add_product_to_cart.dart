import '../entities/cart_item.dart';
import '../entities/product.dart';
import '../repositories/cart_repository.dart';

class AddProductToCart {
  const AddProductToCart(this.repository);

  final CartRepository repository;

  Future<List<CartItem>> call(Product product) {
    return repository.addProduct(product);
  }
}
