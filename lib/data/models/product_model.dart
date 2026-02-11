import 'package:hive/hive.dart';
import '../../domain/entities/product.dart';

part 'product_model.g.dart';

@HiveType(typeId: 0)
class ProductModel extends Product {
  @override
  @HiveField(0)
  final int id;

  @override
  @HiveField(1)
  final String title;

  @override
  @HiveField(2)
  final String description;

  @override
  @HiveField(3)
  final int userId;

  @override
  @HiveField(4)
  final String sellerName;

  @override
  @HiveField(5)
  final String imageUrl;

  @override
  @HiveField(6)
  final bool isFavorite;

  const ProductModel({
    required this.id,
    required this.title,
    required this.description,
    required this.userId,
    required this.sellerName,
    required this.imageUrl,
    this.isFavorite = false,
  }) : super(
         id: id,
         title: title,
         description: description,
         userId: userId,
         sellerName: sellerName,
         imageUrl: imageUrl,
         isFavorite: isFavorite,
       );

  factory ProductModel.fromJson(
    Map<String, dynamic> json, {
    String sellerName = "Unknown",
  }) {
    return ProductModel(
      id: json['id'],
      title: json['title'],
      description: json['body'],
      userId: json['userId'],
      sellerName: sellerName,
      imageUrl: 'https://picsum.photos/id/${json['id']}/400/300',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'body': description,
      'userId': userId,
      'sellerName': sellerName,
      'imageUrl': imageUrl,
      'isFavorite': isFavorite,
    };
  }

  factory ProductModel.fromEntity(Product product) {
    return ProductModel(
      id: product.id,
      title: product.title,
      description: product.description,
      userId: product.userId,
      sellerName: product.sellerName,
      imageUrl: product.imageUrl,
      isFavorite: product.isFavorite,
    );
  }

  @override
  ProductModel copyWith({
    int? id,
    String? title,
    String? description,
    int? userId,
    String? sellerName,
    String? imageUrl,
    bool? isFavorite,
  }) {
    return ProductModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      userId: userId ?? this.userId,
      sellerName: sellerName ?? this.sellerName,
      imageUrl: imageUrl ?? this.imageUrl,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}
