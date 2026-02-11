import 'package:equatable/equatable.dart';

class Product extends Equatable {
  final int id;
  final String title;
  final String description;
  final int userId;
  final String sellerName;
  final String imageUrl;
  final bool isFavorite;

  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.userId,
    required this.sellerName,
    required this.imageUrl,
    this.isFavorite = false,
  });

  Product copyWith({
    int? id,
    String? title,
    String? description,
    int? userId,
    String? sellerName,
    String? imageUrl,
    bool? isFavorite,
  }) {
    return Product(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      userId: userId ?? this.userId,
      sellerName: sellerName ?? this.sellerName,
      imageUrl: imageUrl ?? this.imageUrl,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  @override
  List<Object?> get props => [
    id,
    title,
    description,
    userId,
    sellerName,
    imageUrl,
    isFavorite,
  ];
}
