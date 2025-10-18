import '../entities/cart_item.dart';
import '../entities/product.dart';

abstract class CartRepository {
  Future<List<CartItem>> getCartItems();

  Future<List<CartItem>> addProduct(Product product);

  Future<List<CartItem>> removeProduct(String productId);

  Future<List<CartItem>> clearCart();
}
