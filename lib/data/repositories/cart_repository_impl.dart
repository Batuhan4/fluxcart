import '../../domain/entities/cart_item.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/cart_repository.dart';

class CartRepositoryImpl implements CartRepository {
  final List<CartItem> _items = [];

  @override
  Future<List<CartItem>> addProduct(Product product) async {
    final index = _items.indexWhere((item) => item.product.id == product.id);
    if (index >= 0) {
      final updated = _items[index].copyWith(
        quantity: _items[index].quantity + 1,
      );
      _items[index] = updated;
    } else {
      _items.add(CartItem(product: product, quantity: 1));
    }
    return _snapshot();
  }

  @override
  Future<List<CartItem>> clearCart() async {
    _items.clear();
    return _snapshot();
  }

  @override
  Future<List<CartItem>> getCartItems() async {
    return _snapshot();
  }

  @override
  Future<List<CartItem>> removeProduct(String productId) async {
    final index = _items.indexWhere((item) => item.product.id == productId);
    if (index >= 0) {
      final existing = _items[index];
      if (existing.quantity > 1) {
        _items[index] = existing.copyWith(quantity: existing.quantity - 1);
      } else {
        _items.removeAt(index);
      }
    }
    return _snapshot();
  }

  List<CartItem> _snapshot() => List<CartItem>.unmodifiable(_items);
}
