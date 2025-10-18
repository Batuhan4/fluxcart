import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/di/service_locator.dart';
import '../../../domain/entities/product.dart';
import '../../blocs/favorites/favorites_cubit.dart';
import '../../blocs/favorites/favorites_state.dart';
import '../../blocs/home/home_cubit.dart';
import '../../blocs/home/home_state.dart';
import '../../widgets/app_shell.dart';
import '../../widgets/cards/product_card.dart';
import '../../widgets/section_header.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          HomeCubit(getFeaturedProducts: sl(), getProductsByCategory: sl())
            ..load(),
      child: const _HomeView(),
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<FavoritesCubit, FavoritesState>(
      listenWhen: (previous, current) =>
          previous.items != current.items &&
          previous.status != FavoritesStatus.initial &&
          current.status == FavoritesStatus.success,
      listener: (context, state) {
        context.read<HomeCubit>().load();
      },
      child: AppShell(
        title: 'Discover',
        currentIndex: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => _onSearchPressed(context),
          ),
        ],
        child: BlocBuilder<HomeCubit, HomeState>(
          builder: (context, state) {
            switch (state.status) {
              case HomeStatus.loading:
                return const Center(child: CircularProgressIndicator());
              case HomeStatus.failure:
                return _ErrorView(message: state.errorMessage);
              case HomeStatus.success:
                return _HomeContent(
                  featured: state.featured,
                  trending: state.trending,
                );
              case HomeStatus.initial:
                return const SizedBox.shrink();
            }
          },
        ),
      ),
    );
  }

  void _onSearchPressed(BuildContext context) {
    context.go('/shop');
  }
}

class _HomeContent extends StatelessWidget {
  const _HomeContent({required this.featured, required this.trending});

  final List<Product> featured;
  final List<Product> trending;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        const SliverToBoxAdapter(child: SizedBox(height: 16)),
        const SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverToBoxAdapter(child: _HeroBanner()),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverToBoxAdapter(
            child: SectionHeader(
              title: 'Featured',
              onViewAll: () => context.go('/shop'),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 280,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              scrollDirection: Axis.horizontal,
              itemBuilder: (context, index) {
                final product = featured[index];
                return SizedBox(
                  width: 200,
                  child: ProductCard(
                    product: product,
                    onTap: () => context.push('/product/${product.id}'),
                    isFavorite: product.isFavorite,
                    onToggleFavorite: () => _onToggleFavorite(context, product),
                  ),
                );
              },
              separatorBuilder: (_, __) => const SizedBox(width: 16),
              itemCount: featured.length,
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 8)),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverToBoxAdapter(
            child: SectionHeader(
              title: 'Trending in Apparel',
              onViewAll: () => context.go('/shop'),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          sliver: SliverGrid(
            delegate: SliverChildBuilderDelegate((context, index) {
              final product = trending[index];
              return ProductCard(
                product: product,
                onTap: () => context.push('/product/${product.id}'),
                isFavorite: product.isFavorite,
                onToggleFavorite: () => _onToggleFavorite(context, product),
              );
            }, childCount: trending.length),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 0.58,
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _onToggleFavorite(BuildContext context, Product product) async {
    final favoritesCubit = context.read<FavoritesCubit>();
    final messenger = ScaffoldMessenger.of(context);
    try {
      await favoritesCubit.toggleFavorite(product.id);
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Unable to update favorite')),
      );
    }
  }
}

class _HeroBanner extends StatelessWidget {
  const _HeroBanner();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          colors: [
            theme.colorScheme.primary.withValues(alpha: 0.85),
            theme.colorScheme.primaryContainer,
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Autumn Capsule',
            style: theme.textTheme.headlineSmall?.copyWith(
              color: theme.colorScheme.onPrimary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Curated essentials for the new season with effortless layering pieces.',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onPrimary,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => context.go('/shop'),
            child: const Text('Explore collection'),
          ),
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
          Text(message ?? 'Something went wrong'),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: () => context.read<HomeCubit>().load(),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}
