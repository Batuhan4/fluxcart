import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/config/app_constants.dart';
import '../../../domain/entities/product.dart';
import '../../../domain/usecases/add_product_to_cart.dart';
import '../../../domain/usecases/clear_cart.dart';
import '../../../domain/usecases/get_cart_items.dart';
import '../../../domain/usecases/remove_product_from_cart.dart';
import 'cart_state.dart';

class CartCubit extends Cubit<CartState> {
  CartCubit({
    required GetCartItems getCartItems,
    required AddProductToCart addProductToCart,
    required RemoveProductFromCart removeProductFromCart,
    required ClearCart clearCart,
  }) : _getCartItems = getCartItems,
       _addProductToCart = addProductToCart,
       _removeProductFromCart = removeProductFromCart,
       _clearCart = clearCart,
       super(const CartState());

  final GetCartItems _getCartItems;
  final AddProductToCart _addProductToCart;
  final RemoveProductFromCart _removeProductFromCart;
  final ClearCart _clearCart;

  Future<void> loadCart() async {
    emit(state.copyWith(status: CartStatus.loading));
    try {
      final items = await _getCartItems();
      emit(
        state.copyWith(
          status: CartStatus.success,
          items: items,
          couponErrorMessage: null,
          couponCode: items.isEmpty && state.hasCoupon
              ? null
              : state.couponCode,
          couponDiscountPercent: items.isEmpty && state.hasCoupon
              ? null
              : state.couponDiscountPercent,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: CartStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  Future<void> addProduct(Product product) async {
    try {
      final items = await _addProductToCart(product);
      emit(
        state.copyWith(
          status: CartStatus.success,
          items: items,
          couponErrorMessage: null,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: CartStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  Future<void> removeProduct(String productId) async {
    try {
      final items = await _removeProductFromCart(productId);
      if (items.isEmpty && state.hasCoupon) {
        emit(
          state.copyWith(
            status: CartStatus.success,
            items: items,
            couponErrorMessage: null,
            couponCode: null,
            couponDiscountPercent: null,
          ),
        );
      } else {
        emit(
          state.copyWith(
            status: CartStatus.success,
            items: items,
            couponErrorMessage: null,
          ),
        );
      }
    } catch (error) {
      emit(
        state.copyWith(
          status: CartStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  Future<void> clear() async {
    try {
      final items = await _clearCart();
      emit(
        state.copyWith(
          status: CartStatus.success,
          items: items,
          couponErrorMessage: null,
          couponCode: null,
          couponDiscountPercent: null,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: CartStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  void applyCoupon(String code) {
    final normalized = code.trim().toLowerCase();
    if (normalized.isEmpty) {
      emit(state.copyWith(couponErrorMessage: 'Enter a coupon code to apply'));
      return;
    }

    final discount = AppConstants.coupons[normalized];
    if (discount == null) {
      emit(state.copyWith(couponErrorMessage: 'Coupon not valid'));
      return;
    }

    emit(
      state.copyWith(
        couponCode: normalized,
        couponDiscountPercent: discount,
        couponErrorMessage: null,
      ),
    );
  }

  void removeCoupon() {
    if (!state.hasCoupon && state.couponErrorMessage == null) {
      return;
    }
    emit(
      state.copyWith(
        couponCode: null,
        couponDiscountPercent: null,
        couponErrorMessage: null,
      ),
    );
  }
}
