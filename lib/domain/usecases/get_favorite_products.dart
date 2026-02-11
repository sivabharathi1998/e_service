import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../entities/product.dart';
import '../repositories/i_product_repository.dart';

class GetFavoriteProducts {
  final IProductRepository repository;
  GetFavoriteProducts(this.repository);

  Future<Either<Failure, List<Product>>> call() async {
    return await repository.getFavoriteProducts();
  }
}
