import 'package:dio/dio.dart';
import '../models/product_model.dart';
import '../models/review_model.dart';

abstract class IProductRemoteDataSource {
  Future<List<ProductModel>> getProducts({int page = 1, int limit = 10});
  Future<List<ReviewModel>> getProductReviews(int productId);
  Future<List<ProductModel>> searchProducts(String query);
}

class ProductRemoteDataSource implements IProductRemoteDataSource {
  final Dio dio;

  ProductRemoteDataSource(this.dio);

  @override
  Future<List<ProductModel>> getProducts({int page = 1, int limit = 10}) async {
    final response = await dio.get(
      '/posts',
      queryParameters: {'_page': page, '_limit': limit},
    );

    // Fetch users to map seller names (Interview requirement)
    final usersResponse = await dio.get('/users');
    final users = {
      for (var u in usersResponse.data) u['id']: u['name'] as String,
    };

    return (response.data as List).map((json) {
      return ProductModel.fromJson(
        json,
        sellerName: users[json['userId']] ?? "Unknown Seller",
      );
    }).toList();
  }

  @override
  Future<List<ReviewModel>> getProductReviews(int productId) async {
    final response = await dio.get(
      '/comments',
      queryParameters: {'postId': productId},
    );

    return (response.data as List)
        .map((json) => ReviewModel.fromJson(json))
        .toList();
  }

  @override
  Future<List<ProductModel>> searchProducts(String query) async {
    final response = await dio.get(
      '/posts',
      queryParameters: {'title_like': query},
    );

    // Fetch users for seller names
    final usersResponse = await dio.get('/users');
    final users = {
      for (var u in usersResponse.data) u['id']: u['name'] as String,
    };

    return (response.data as List).map((json) {
      return ProductModel.fromJson(
        json,
        sellerName: users[json['userId']] ?? "Unknown Seller",
      );
    }).toList();
  }
}
