import '../models/product_model.dart';
import 'package:hive/hive.dart'; // Added missing import for Box

abstract class IProductLocalDataSource {
  Future<void> cacheProducts(List<ProductModel> products);
  Future<List<ProductModel>> getCachedProducts();
  Future<void> addToFavorites(ProductModel product);
  Future<void> removeFromFavorites(int productId);
  Future<List<ProductModel>> getFavoriteProducts();
  bool isFavorite(int productId);
}

class ProductLocalDataSource implements IProductLocalDataSource {
  final Box<ProductModel> favoritesBox;
  final Box<ProductModel> productsBox;

  ProductLocalDataSource({
    required this.favoritesBox,
    required this.productsBox,
  });

  @override
  Future<void> cacheProducts(List<ProductModel> products) async {
    final Map<int, ProductModel> productMap = {for (var p in products) p.id: p};
    await productsBox.putAll(productMap);
  }

  @override
  Future<List<ProductModel>> getCachedProducts() async {
    return productsBox.values.toList();
  }

  @override
  Future<void> addToFavorites(ProductModel product) async {
    await favoritesBox.put(product.id, product);
  }

  @override
  Future<void> removeFromFavorites(int productId) async {
    await favoritesBox.delete(productId);
  }

  @override
  Future<List<ProductModel>> getFavoriteProducts() async {
    return favoritesBox.values.toList();
  }

  @override
  bool isFavorite(int productId) {
    return favoritesBox.containsKey(productId);
  }
}
