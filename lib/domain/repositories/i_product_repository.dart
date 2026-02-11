import 'package:dartz/dartz.dart';
import '../entities/product.dart';
import '../entities/review.dart';
import '../../core/errors/failures.dart';

abstract class IProductRepository {
  Future<Either<Failure, List<Product>>> getProducts({
    int page = 1,
    int limit = 10,
  });
  Future<Either<Failure, List<Review>>> getProductReviews(int productId);
  Future<Either<Failure, Unit>> toggleFavorite(Product product);
  Future<Either<Failure, List<Product>>> getFavoriteProducts();
  Future<Either<Failure, List<Product>>> searchProducts(String query);
}
