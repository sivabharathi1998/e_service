import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import '../../../logic/blocs/product/product_bloc.dart';
import '../../../logic/blocs/favorites/favorites_bloc.dart';
import '../../widgets/product_card.dart';
import '../details/product_detail_screen.dart';
import '../favorites/favorites_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final RefreshController _refreshController = RefreshController();
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<ProductBloc>().add(const FetchProducts());
  }

  @override
  void dispose() {
    _refreshController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onRefresh() {
    context.read<ProductBloc>().add(const FetchProducts(isRefresh: true));
  }

  void _onLoading() {
    context.read<ProductBloc>().add(const FetchProducts());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Store Explorer'),
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite),
            onPressed: () =>
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const FavoritesScreen()),
                ).then((_) {
                  if (mounted) {
                    context.read<ProductBloc>().add(
                      const FetchProducts(isRefresh: true),
                    );
                  }
                }),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search products...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    context.read<ProductBloc>().add(
                      const FetchProducts(isRefresh: true),
                    );
                  },
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.grey[200],
              ),
              onSubmitted: (query) {
                context.read<ProductBloc>().add(SearchProductsEvent(query));
              },
            ),
          ),
        ),
      ),
      body: BlocConsumer<ProductBloc, ProductState>(
        listener: (context, state) {
          if (state is ProductLoaded) {
            _refreshController.refreshCompleted();
            _refreshController.loadComplete();
            if (state.hasReachedMax) {
              _refreshController.loadNoData();
            }
          } else if (state is ProductError) {
            _refreshController.refreshFailed();
            _refreshController.loadFailed();
          }
        },
        builder: (context, state) {
          if (state is ProductLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is ProductError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Error: ${state.message}'),
                  ElevatedButton(
                    onPressed: _onRefresh,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (state is ProductLoaded) {
            if (state.products.isEmpty) {
              return const Center(child: Text('No products found'));
            }

            return SmartRefresher(
              controller: _refreshController,
              enablePullUp: true,
              onRefresh: _onRefresh,
              onLoading: _onLoading,
              header: const WaterDropHeader(),
              footer: const ClassicFooter(loadStyle: LoadStyle.ShowWhenLoading),
              child: GridView.builder(
                padding: const EdgeInsets.all(12),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.7,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: state.products.length,
                itemBuilder: (context, index) {
                  final product = state.products[index];
                  return ProductCard(
                    product: product,
                    onTap: () =>
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                ProductDetailScreen(product: product),
                          ),
                        ).then(
                          (_) => context.read<ProductBloc>().add(
                            const FetchProducts(isRefresh: true),
                          ),
                        ),
                    onFavoriteToggle: () {
                      context.read<FavoritesBloc>().add(
                        ToggleFavoriteEvent(product),
                      );
                      // Optimistic UI update or just rely on Bloc listener to reload
                    },
                  );
                },
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}
