import 'package:equatable/equatable.dart';

class Review extends Equatable {
  final int id;
  final int productId;
  final String name;
  final String email;
  final String body;

  const Review({
    required this.id,
    required this.productId,
    required this.name,
    required this.email,
    required this.body,
  });

  @override
  List<Object?> get props => [id, productId, name, email, body];
}
