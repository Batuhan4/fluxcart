import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/di/service_locator.dart';
import '../../../domain/entities/product.dart';
import '../../../domain/usecases/search_products.dart';
import '../../blocs/favorites/favorites_cubit.dart';
import '../../widgets/app_shell.dart';
import '../../widgets/cards/product_card.dart';

class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  late final SearchProducts _searchProducts;
  final TextEditingController _controller = TextEditingController();
  List<Product> _results = const [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _searchProducts = sl<SearchProducts>();
    _resolveInitial();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _resolveInitial() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final result = await _searchProducts('');
      setState(() {
        _results = result;
        _isLoading = false;
      });
    } catch (error) {
      setState(() {
        _error = error.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _onSearchChanged(String query) async {
    setState(() => _isLoading = true);
    try {
      final result = await _searchProducts(query);
      setState(() {
        _results = result;
        _isLoading = false;
      });
    } catch (error) {
      setState(() {
        _error = error.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _onToggleFavorite(Product product) async {
    try {
      final updated = await context.read<FavoritesCubit>().toggleFavorite(
        product.id,
      );
      if (!mounted) return;
      setState(() {
        _results = _results
            .map((item) => item.id == updated.id ? updated : item)
            .toList();
      });
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to update favorite')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      title: 'Shop',
      currentIndex: 1,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        child: Column(
          children: [
            SearchBar(
              hintText: 'Search products',
              controller: _controller,
              leading: const Icon(Icons.search),
              onSubmitted: _onSearchChanged,
            ),
            const SizedBox(height: 16),
            Expanded(child: _buildResults()),
          ],
        ),
      ),
    );
  }

  Widget _buildResults() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(child: Text(_error!));
    }

    if (_results.isEmpty) {
      return const Center(child: Text('No products match your search.'));
    }

    return GridView.builder(
      itemCount: _results.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 0.72,
      ),
      itemBuilder: (context, index) {
        final product = _results[index];
        return ProductCard(
          product: product,
          onTap: () => context.push('/product/${product.id}'),
          isFavorite: product.isFavorite,
          onToggleFavorite: () => _onToggleFavorite(product),
        );
      },
    );
  }
}
