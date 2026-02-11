import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../domain/entities/review.dart';
import '../../../domain/usecases/get_product_reviews.dart';

// Events
abstract class ProductDetailEvent extends Equatable {
  const ProductDetailEvent();
  @override
  List<Object?> get props => [];
}

class LoadProductReviews extends ProductDetailEvent {
  final int productId;
  const LoadProductReviews(this.productId);
}

class AddReviewSimulated extends ProductDetailEvent {
  final Review review;
  const AddReviewSimulated(this.review);
}

// States
abstract class ProductDetailState extends Equatable {
  const ProductDetailState();
  @override
  List<Object?> get props => [];
}

class ProductDetailInitial extends ProductDetailState {}

class ProductDetailLoading extends ProductDetailState {}

class ProductDetailLoaded extends ProductDetailState {
  final List<Review> reviews;
  const ProductDetailLoaded(this.reviews);
  @override
  List<Object?> get props => [reviews];
}

class ProductDetailError extends ProductDetailState {
  final String message;
  const ProductDetailError(this.message);
  @override
  List<Object?> get props => [message];
}

// Bloc
class ProductDetailBloc extends Bloc<ProductDetailEvent, ProductDetailState> {
  final GetProductReviews getProductReviews;

  ProductDetailBloc({required this.getProductReviews})
    : super(ProductDetailInitial()) {
    on<LoadProductReviews>(_onLoadReviews);
    on<AddReviewSimulated>(_onAddReview);
  }

  Future<void> _onLoadReviews(
    LoadProductReviews event,
    Emitter<ProductDetailState> emit,
  ) async {
    emit(ProductDetailLoading());
    final result = await getProductReviews(event.productId);
    result.fold(
      (failure) => emit(ProductDetailError(failure.message)),
      (reviews) => emit(ProductDetailLoaded(reviews)),
    );
  }

  void _onAddReview(
    AddReviewSimulated event,
    Emitter<ProductDetailState> emit,
  ) {
    if (state is ProductDetailLoaded) {
      final currentReviews = (state as ProductDetailLoaded).reviews;
      emit(ProductDetailLoaded([event.review, ...currentReviews]));
    }
  }
}
