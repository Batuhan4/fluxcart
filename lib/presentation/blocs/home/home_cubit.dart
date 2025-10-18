import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/usecases/get_featured_products.dart';
import '../../../domain/usecases/get_products_by_category.dart';
import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit({
    required GetFeaturedProducts getFeaturedProducts,
    required GetProductsByCategory getProductsByCategory,
  }) : _getFeaturedProducts = getFeaturedProducts,
       _getProductsByCategory = getProductsByCategory,
       super(const HomeState());

  final GetFeaturedProducts _getFeaturedProducts;
  final GetProductsByCategory _getProductsByCategory;

  Future<void> load() async {
    emit(state.copyWith(status: HomeStatus.loading));
    try {
      final results = await Future.wait([
        _getFeaturedProducts(),
        _getProductsByCategory('apparel'),
      ]);

      emit(
        state.copyWith(
          status: HomeStatus.success,
          featured: results[0],
          trending: results[1],
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: HomeStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }
}
