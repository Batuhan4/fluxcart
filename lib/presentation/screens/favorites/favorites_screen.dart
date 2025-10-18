import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../domain/entities/product.dart';
import '../../blocs/favorites/favorites_cubit.dart';
import '../../blocs/favorites/favorites_state.dart';
import '../../widgets/cards/product_card.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  @override
  void initState() {
    super.initState();
    context.read<FavoritesCubit>().loadFavorites();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Saved items')),
      body: BlocBuilder<FavoritesCubit, FavoritesState>(
        builder: (context, state) {
          switch (state.status) {
            case FavoritesStatus.loading:
              return const Center(child: CircularProgressIndicator());
            case FavoritesStatus.failure:
              return _ErrorView(message: state.errorMessage);
            case FavoritesStatus.success:
              if (state.items.isEmpty) {
                return const _EmptyFavoritesView();
              }
              return _FavoritesGrid(products: state.items);
            case FavoritesStatus.initial:
              return const SizedBox.shrink();
          }
        },
      ),
    );
  }
}

class _FavoritesGrid extends StatelessWidget {
  const _FavoritesGrid({required this.products});

  final List<Product> products;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(20),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 0.72,
      ),
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];
        return ProductCard(
          product: product,
          isFavorite: true,
          onTap: () => context.push('/product/${product.id}'),
          onToggleFavorite: () async {
            await context.read<FavoritesCubit>().toggleFavorite(product.id);
          },
        );
      },
    );
  }
}

class _EmptyFavoritesView extends StatelessWidget {
  const _EmptyFavoritesView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.favorite_outline, size: 56),
          const SizedBox(height: 12),
          Text(
            'No favorites yet',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          const Text('Add products to your favorites to see them here.'),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, size: 48),
          const SizedBox(height: 12),
          Text(message ?? 'Unable to load favorites'),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: () => context.read<FavoritesCubit>().loadFavorites(),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}
