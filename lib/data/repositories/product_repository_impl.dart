import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/review.dart';
import '../../domain/repositories/i_product_repository.dart';
import '../models/product_model.dart';
import '../sources/product_local_data_source.dart';
import '../sources/product_remote_data_source.dart';

class ProductRepositoryImpl implements IProductRepository {
  final IProductRemoteDataSource remoteDataSource;
  final IProductLocalDataSource localDataSource;

  ProductRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<Either<Failure, List<Product>>> getProducts({
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final remoteProducts = await remoteDataSource.getProducts(
        page: page,
        limit: limit,
      );

      // Update with favorite status from local storage
      final products = remoteProducts.map((model) {
        final isFav = localDataSource.isFavorite(model.id);
        return model.copyWith(isFavorite: isFav);
      }).toList();

      // Optionally cache products
      await localDataSource.cacheProducts(remoteProducts);

      return Right(products);
    } on DioException catch (e) {
      // If offline, try to get from cache
      try {
        final cachedModels = await localDataSource.getCachedProducts();
        if (cachedModels.isNotEmpty) {
          final products = cachedModels.map((model) {
            final isFav = localDataSource.isFavorite(model.id);
            return model.copyWith(isFavorite: isFav);
          }).toList();
          return Right(products);
        }
        return Left(NetworkFailure(e.message ?? "Network Error"));
      } catch (_) {
        return Left(ServerFailure(e.message ?? "Server Error"));
      }
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Review>>> getProductReviews(int productId) async {
    try {
      final reviews = await remoteDataSource.getProductReviews(productId);
      return Right(reviews);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> toggleFavorite(Product product) async {
    try {
      final model = ProductModel.fromEntity(product);
      if (product.isFavorite) {
        await localDataSource.removeFromFavorites(product.id);
      } else {
        await localDataSource.addToFavorites(model.copyWith(isFavorite: true));
      }
      return const Right(unit);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Product>>> getFavoriteProducts() async {
    try {
      final favorites = await localDataSource.getFavoriteProducts();
      return Right(favorites);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Product>>> searchProducts(String query) async {
    try {
      final remoteProducts = await remoteDataSource.searchProducts(query);
      final products = remoteProducts.map((model) {
        final isFav = localDataSource.isFavorite(model.id);
        return model.copyWith(isFavorite: isFav);
      }).toList();
      return Right(products);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
