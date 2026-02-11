import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../entities/product.dart';
import '../repositories/i_product_repository.dart';

class ToggleFavorite {
  final IProductRepository repository;
  ToggleFavorite(this.repository);

  Future<Either<Failure, Unit>> call(Product product) async {
    return await repository.toggleFavorite(product);
  }
}
