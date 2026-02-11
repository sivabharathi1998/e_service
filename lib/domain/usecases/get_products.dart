import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../entities/product.dart';
import '../repositories/i_product_repository.dart';

class GetProducts {
  final IProductRepository repository;
  GetProducts(this.repository);

  Future<Either<Failure, List<Product>>> call({
    int page = 1,
    int limit = 10,
  }) async {
    return await repository.getProducts(page: page, limit: limit);
  }
}
