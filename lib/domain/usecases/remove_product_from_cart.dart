import '../entities/cart_item.dart';
import '../repositories/cart_repository.dart';

class RemoveProductFromCart {
  const RemoveProductFromCart(this.repository);

  final CartRepository repository;

  Future<List<CartItem>> call(String productId) {
    return repository.removeProduct(productId);
  }
}
