import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../entities/review.dart';
import '../repositories/i_product_repository.dart';

class GetProductReviews {
  final IProductRepository repository;
  GetProductReviews(this.repository);

  Future<Either<Failure, List<Review>>> call(int productId) async {
    return await repository.getProductReviews(productId);
  }
}
