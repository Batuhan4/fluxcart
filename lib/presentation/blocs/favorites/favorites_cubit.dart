import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/product.dart';
import '../../../domain/usecases/get_favorite_products.dart';
import '../../../domain/usecases/toggle_favorite_product.dart';
import 'favorites_state.dart';

class FavoritesCubit extends Cubit<FavoritesState> {
  FavoritesCubit({
    required GetFavoriteProducts getFavoriteProducts,
    required ToggleFavoriteProduct toggleFavoriteProduct,
  }) : _getFavoriteProducts = getFavoriteProducts,
       _toggleFavoriteProduct = toggleFavoriteProduct,
       super(const FavoritesState());

  final GetFavoriteProducts _getFavoriteProducts;
  final ToggleFavoriteProduct _toggleFavoriteProduct;

  Future<void> loadFavorites() async {
    emit(state.copyWith(status: FavoritesStatus.loading));
    try {
      final items = await _getFavoriteProducts();
      emit(state.copyWith(status: FavoritesStatus.success, items: items));
    } catch (error) {
      emit(
        state.copyWith(
          status: FavoritesStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  Future<Product> toggleFavorite(String productId) async {
    try {
      final product = await _toggleFavoriteProduct(productId);
      await loadFavorites();
      return product;
    } catch (error) {
      emit(
        state.copyWith(
          status: FavoritesStatus.failure,
          errorMessage: error.toString(),
        ),
      );
      rethrow;
    }
  }
}
