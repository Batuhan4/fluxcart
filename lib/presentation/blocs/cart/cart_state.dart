import 'package:equatable/equatable.dart';

import '../../../domain/entities/cart_item.dart';

enum CartStatus { initial, loading, success, failure }

class CartState extends Equatable {
  static const Object _notSpecified = Object();

  const CartState({
    this.status = CartStatus.initial,
    this.items = const [],
    this.errorMessage,
    this.couponCode,
    this.couponDiscountPercent,
    this.couponErrorMessage,
  });

  final CartStatus status;
  final List<CartItem> items;
  final String? errorMessage;
  final String? couponCode;
  final double? couponDiscountPercent;
  final String? couponErrorMessage;

  double get total =>
      items.fold<double>(0, (sum, item) => sum + item.totalPrice);

  bool get isEmpty => items.isEmpty;
  bool get hasCoupon => couponCode != null && couponDiscountPercent != null;
  double get discountAmount =>
      hasCoupon ? total * (couponDiscountPercent ?? 0.0) : 0.0;
  double get grandTotal {
    final value = total - discountAmount;
    return value < 0 ? 0.0 : value;
  }

  CartState copyWith({
    CartStatus? status,
    List<CartItem>? items,
    String? errorMessage,
    Object? couponCode = _notSpecified,
    Object? couponDiscountPercent = _notSpecified,
    Object? couponErrorMessage = _notSpecified,
  }) {
    return CartState(
      status: status ?? this.status,
      items: items ?? this.items,
      errorMessage: errorMessage ?? this.errorMessage,
      couponCode: identical(couponCode, _notSpecified)
          ? this.couponCode
          : couponCode as String?,
      couponDiscountPercent: identical(couponDiscountPercent, _notSpecified)
          ? this.couponDiscountPercent
          : couponDiscountPercent as double?,
      couponErrorMessage: identical(couponErrorMessage, _notSpecified)
          ? this.couponErrorMessage
          : couponErrorMessage as String?,
    );
  }

  @override
  List<Object?> get props => [
    status,
    items,
    errorMessage,
    couponCode,
    couponDiscountPercent,
    couponErrorMessage,
  ];
}
