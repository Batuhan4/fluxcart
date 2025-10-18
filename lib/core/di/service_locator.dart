import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;

import '../../core/config/app_constants.dart';
import '../../data/repositories/cart_repository_impl.dart';
import '../../data/repositories/product_repository_impl.dart';
import '../../data/repositories/virtual_try_on_repository_impl.dart';
import '../../data/sources/product_local_data_source.dart';
import '../../data/sources/product_remote_data_source.dart';
import '../../data/sources/virtual_try_on_remote_data_source.dart';
import '../../domain/repositories/cart_repository.dart';
import '../../domain/repositories/product_repository.dart';
import '../../domain/repositories/virtual_try_on_repository.dart';
import '../../domain/usecases/add_product_to_cart.dart';
import '../../domain/usecases/clear_cart.dart';
import '../../domain/usecases/get_cart_items.dart';
import '../../domain/usecases/get_favorite_products.dart';
import '../../domain/usecases/get_featured_products.dart';
import '../../domain/usecases/get_product_detail.dart';
import '../../domain/usecases/get_products_by_category.dart';
import '../../domain/usecases/generate_virtual_try_on.dart';
import '../../domain/usecases/remove_product_from_cart.dart';
import '../../domain/usecases/search_products.dart';
import '../../domain/usecases/toggle_favorite_product.dart';
import '../../presentation/blocs/cart/cart_cubit.dart';
import '../../presentation/blocs/favorites/favorites_cubit.dart';
import '../../presentation/blocs/try_on/try_on_cubit.dart';

final sl = GetIt.instance;

/// Configures dependency injection for the entire application.
Future<void> configureDependencies() async {
  /// Data sources
  sl
    ..registerLazySingleton<ProductRemoteDataSource>(
      () => ProductRemoteDataSourcePlaceholder(),
    )
    ..registerLazySingleton<ProductLocalDataSource>(
      () => ProductLocalDataSourceInMemory(),
    );

  final apiKey = AppConstants.googleGenAiApiKey;
  if (apiKey.isEmpty) {
    throw StateError(
      'Google GenAI API key is missing. Provide it via --dart-define=GOOGLE_GENAI_API_KEY.',
    );
  }

  sl
    ..registerLazySingleton<http.Client>(
      () => http.Client(),
      dispose: (client) => client.close(),
    )
    ..registerLazySingleton<VirtualTryOnRemoteDataSource>(
      () => VirtualTryOnRemoteDataSource(
        httpClient: sl(),
        apiKey: apiKey,
        modelName: AppConstants.virtualTryOnModel,
      ),
    );

  /// Repositories
  sl.registerLazySingleton<ProductRepository>(
    () => ProductRepositoryImpl(remoteDataSource: sl(), localDataSource: sl()),
  );
  sl.registerLazySingleton<CartRepository>(() => CartRepositoryImpl());
  sl.registerLazySingleton<VirtualTryOnRepository>(
    () => VirtualTryOnRepositoryImpl(remoteDataSource: sl()),
  );

  /// Use cases
  sl
    ..registerLazySingleton(() => GetCartItems(sl()))
    ..registerLazySingleton(() => AddProductToCart(sl()))
    ..registerLazySingleton(() => RemoveProductFromCart(sl()))
    ..registerLazySingleton(() => ClearCart(sl()))
    ..registerLazySingleton(() => GetFavoriteProducts(sl()))
    ..registerLazySingleton(() => ToggleFavoriteProduct(sl()))
    ..registerLazySingleton(() => GetFeaturedProducts(sl()))
    ..registerLazySingleton(() => GetProductsByCategory(sl()))
    ..registerLazySingleton(() => GetProductDetail(sl()))
    ..registerLazySingleton(() => SearchProducts(sl()))
    ..registerLazySingleton(() => GenerateVirtualTryOn(sl()));

  /// Presentation
  sl.registerFactory(
    () => CartCubit(
      getCartItems: sl(),
      addProductToCart: sl(),
      removeProductFromCart: sl(),
      clearCart: sl(),
    ),
  );
  sl.registerFactory(
    () =>
        FavoritesCubit(getFavoriteProducts: sl(), toggleFavoriteProduct: sl()),
  );
  sl.registerFactory(
    () => TryOnCubit(getProductDetail: sl(), generateVirtualTryOn: sl()),
  );
}
