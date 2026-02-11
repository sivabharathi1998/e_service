import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../domain/entities/product.dart';
import '../../../domain/usecases/get_products.dart';
import '../../../domain/repositories/i_product_repository.dart';

// Events
abstract class ProductEvent extends Equatable {
  const ProductEvent();
  @override
  List<Object?> get props => [];
}

class FetchProducts extends ProductEvent {
  final bool isRefresh;
  const FetchProducts({this.isRefresh = false});
}

class SearchProductsEvent extends ProductEvent {
  final String query;
  const SearchProductsEvent(this.query);
}

// States
abstract class ProductState extends Equatable {
  const ProductState();
  @override
  List<Object?> get props => [];
}

class ProductInitial extends ProductState {}

class ProductLoading extends ProductState {}

class ProductLoaded extends ProductState {
  final List<Product> products;
  final bool hasReachedMax;
  final int currentPage;

  const ProductLoaded({
    required this.products,
    this.hasReachedMax = false,
    this.currentPage = 1,
  });

  ProductLoaded copyWith({
    List<Product>? products,
    bool? hasReachedMax,
    int? currentPage,
  }) {
    return ProductLoaded(
      products: products ?? this.products,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      currentPage: currentPage ?? this.currentPage,
    );
  }

  @override
  List<Object?> get props => [products, hasReachedMax, currentPage];
}

class ProductError extends ProductState {
  final String message;
  const ProductError(this.message);
  @override
  List<Object?> get props => [message];
}

// Bloc
class ProductBloc extends Bloc<ProductEvent, ProductState> {
  final GetProducts getProducts;
  final IProductRepository searchProducts; // Simple reuse of repo for search

  ProductBloc({required this.getProducts, required this.searchProducts})
    : super(ProductInitial()) {
    on<FetchProducts>(_onFetchProducts);
    on<SearchProductsEvent>(_onSearchProducts);
  }

  Future<void> _onFetchProducts(
    FetchProducts event,
    Emitter<ProductState> emit,
  ) async {
    final currentState = state;
    int page = 1;
    List<Product> oldProducts = [];

    if (currentState is ProductLoaded && !event.isRefresh) {
      if (currentState.hasReachedMax) return;
      page = currentState.currentPage + 1;
      oldProducts = currentState.products;
    }

    if (event.isRefresh || currentState is! ProductLoaded) {
      emit(ProductLoading());
    }

    final result = await getProducts(page: page);

    result.fold((failure) => emit(ProductError(failure.message)), (
      newProducts,
    ) {
      if (newProducts.isEmpty) {
        emit(
          currentState is ProductLoaded
              ? currentState.copyWith(hasReachedMax: true)
              : const ProductLoaded(products: [], hasReachedMax: true),
        );
      } else {
        emit(
          ProductLoaded(
            products: oldProducts + newProducts,
            hasReachedMax: newProducts.length < 10,
            currentPage: page,
          ),
        );
      }
    });
  }

  Future<void> _onSearchProducts(
    SearchProductsEvent event,
    Emitter<ProductState> emit,
  ) async {
    if (event.query.isEmpty) {
      add(const FetchProducts(isRefresh: true));
      return;
    }

    emit(ProductLoading());
    final result = await searchProducts.searchProducts(event.query);

    result.fold(
      (failure) => emit(ProductError(failure.message)),
      (products) => emit(
        ProductLoaded(products: products, hasReachedMax: true, currentPage: 1),
      ),
    );
  }
}
