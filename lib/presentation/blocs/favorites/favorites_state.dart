import 'package:equatable/equatable.dart';

import '../../../domain/entities/product.dart';

enum FavoritesStatus { initial, loading, success, failure }

class FavoritesState extends Equatable {
  const FavoritesState({
    this.status = FavoritesStatus.initial,
    this.items = const [],
    this.errorMessage,
  });

  final FavoritesStatus status;
  final List<Product> items;
  final String? errorMessage;

  FavoritesState copyWith({
    FavoritesStatus? status,
    List<Product>? items,
    String? errorMessage,
  }) {
    return FavoritesState(
      status: status ?? this.status,
      items: items ?? this.items,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, items, errorMessage];
}
