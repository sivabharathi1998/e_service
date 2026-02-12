import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../data/models/product_model.dart';
import '../../data/repositories/product_repository_impl.dart';
import '../../data/sources/product_local_data_source.dart';
import '../../data/sources/product_remote_data_source.dart';
import '../../domain/repositories/i_product_repository.dart';
import '../../domain/usecases/get_favorite_products.dart';
import '../../domain/usecases/get_product_reviews.dart';
import '../../domain/usecases/get_products.dart';
import '../../domain/usecases/toggle_favorite.dart';
import '../../logic/blocs/product/product_bloc.dart';
import '../../logic/blocs/favorites/favorites_bloc.dart';
import '../../logic/blocs/product_detail/product_detail_bloc.dart';
import '../constants/app_constants.dart';

final sl = GetIt.instance;

Future<void> initDI() async {
  // External
  await Hive.initFlutter();
  Hive.registerAdapter(ProductModelAdapter());

  final favoritesBox = await Hive.openBox<ProductModel>(
    AppConstants.favoritesBox,
  );
  final productsBox = await Hive.openBox<ProductModel>(
    AppConstants.productsBox,
  );

  sl.registerLazySingleton(
    () => Dio(
      BaseOptions(
        baseUrl: AppConstants.baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        // headers: {
        //   'User-Agent':
        //       'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/91.0.4472.124 Safari/537.36',
        //   'Accept': 'application/json',
        //   'Content-Type': 'application/json',
        // },
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    )..interceptors.add(LogInterceptor(responseBody: true, requestBody: true)),
  );

  // Data Sources
  sl.registerLazySingleton<IProductRemoteDataSource>(
    () => ProductRemoteDataSource(sl()),
  );
  sl.registerLazySingleton<IProductLocalDataSource>(
    () => ProductLocalDataSource(
      favoritesBox: favoritesBox,
      productsBox: productsBox,
    ),
  );

  // Repository
  sl.registerLazySingleton<IProductRepository>(
    () => ProductRepositoryImpl(remoteDataSource: sl(), localDataSource: sl()),
  );

  // Use Cases
  sl.registerLazySingleton(() => GetProducts(sl()));
  sl.registerLazySingleton(() => GetProductReviews(sl()));
  sl.registerLazySingleton(() => ToggleFavorite(sl()));
  sl.registerLazySingleton(() => GetFavoriteProducts(sl()));

  // Blocs
  sl.registerFactory(
    () => ProductBloc(getProducts: sl(), searchProducts: sl()),
  );
  sl.registerFactory(
    () => FavoritesBloc(getFavorites: sl(), toggleFavorite: sl()),
  );
  sl.registerFactory(() => ProductDetailBloc(getProductReviews: sl()));
}
