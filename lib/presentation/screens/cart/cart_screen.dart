import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/app_constants.dart';
import '../../../core/utils/image_resolver.dart';
import '../../../domain/entities/cart_item.dart';
import '../../blocs/cart/cart_cubit.dart';
import '../../blocs/cart/cart_state.dart';
import '../../widgets/app_shell.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShell(
      title: 'Cart',
      currentIndex: 2,
      child: BlocBuilder<CartCubit, CartState>(
        builder: (context, state) {
          switch (state.status) {
            case CartStatus.loading:
              return const Center(child: CircularProgressIndicator());
            case CartStatus.failure:
              return _ErrorView(message: state.errorMessage);
            case CartStatus.success:
              if (state.isEmpty) {
                return const _EmptyCartView();
              }
              return _CartItemsView(state: state);
            case CartStatus.initial:
              return const SizedBox.shrink();
          }
        },
      ),
    );
  }
}

class _CartItemsView extends StatelessWidget {
  const _CartItemsView({required this.state});

  final CartState state;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate((context, index) {
              final item = state.items[index];
              return Column(
                children: [
                  if (index != 0) const Divider(height: 1),
                  _CartListItem(item: item),
                ],
              );
            }, childCount: state.items.length),
          ),
        ),
        SliverToBoxAdapter(child: _CartSummary(state: state)),
      ],
    );
  }
}

class _CartListItem extends StatelessWidget {
  const _CartListItem({required this.item});

  final CartItem item;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image(
            image: resolveProductImage(item.product.imageUrl),
            width: 56,
            height: 56,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => Container(
              width: 56,
              height: 56,
              alignment: Alignment.center,
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              child: const Icon(Icons.image_not_supported_outlined),
            ),
          ),
        ),
        title: Text(item.product.name),
        subtitle: Text(
          'Qty ${item.quantity} x ${item.product.price.toStringAsFixed(0)} each',
        ),
        trailing: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '\$${item.totalPrice.toStringAsFixed(0)}',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            TextButton(
              onPressed: () =>
                  context.read<CartCubit>().removeProduct(item.product.id),
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text('Remove'),
            ),
          ],
        ),
      ),
    );
  }
}

class _CartSummary extends StatefulWidget {
  const _CartSummary({required this.state});

  final CartState state;

  @override
  State<_CartSummary> createState() => _CartSummaryState();
}

class _CartSummaryState extends State<_CartSummary> {
  late final TextEditingController _couponController;

  @override
  void initState() {
    super.initState();
    _couponController = TextEditingController(
      text: widget.state.couponCode?.toUpperCase() ?? '',
    );
  }

  @override
  void didUpdateWidget(covariant _CartSummary oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldCode = oldWidget.state.couponCode;
    final newCode = widget.state.couponCode;
    if (oldCode != newCode) {
      if (newCode == null) {
        _couponController.clear();
      } else if (_couponController.text.trim().toLowerCase() != newCode) {
        _couponController.text = newCode.toUpperCase();
      }
    }
  }

  @override
  void dispose() {
    _couponController.dispose();
    super.dispose();
  }

  void _applyCoupon() {
    context.read<CartCubit>().applyCoupon(_couponController.text);
  }

  void _removeCoupon() {
    context.read<CartCubit>().removeCoupon();
    _couponController.clear();
  }

  String _formatCurrency(double value) {
    return '${AppConstants.currencySymbol}${value.toStringAsFixed(2)}';
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final theme = Theme.of(context);

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextField(
                    controller: _couponController,
                    textCapitalization: TextCapitalization.characters,
                    decoration: InputDecoration(
                      labelText: 'Coupon code',
                      hintText: 'offer',
                      errorText: state.couponErrorMessage,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                FilledButton(
                  onPressed: _applyCoupon,
                  child: Text(state.hasCoupon ? 'Update' : 'Apply'),
                ),
              ],
            ),
            if (state.hasCoupon)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _removeCoupon,
                  child: const Text('Remove coupon'),
                ),
              ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Subtotal', style: theme.textTheme.titleMedium),
                Text(
                  _formatCurrency(state.total),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            if (state.discountAmount > 0)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Discount (${state.couponCode!.toUpperCase()})',
                      style: theme.textTheme.bodyLarge,
                    ),
                    Text(
                      '-${_formatCurrency(state.discountAmount)}',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  _formatCurrency(state.grandTotal),
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => context.push('/checkout'),
              child: const Text('Proceed to checkout'),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => context.read<CartCubit>().clear(),
              child: const Text('Clear cart'),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyCartView extends StatelessWidget {
  const _EmptyCartView();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.shopping_bag_outlined, size: 64),
          const SizedBox(height: 16),
          Text(
            'Your cart is empty',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          const Text(
            'Browse the catalog and add items to your cart to see them here.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => context.go('/shop'),
            child: const Text('Start shopping'),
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
          Text(message ?? 'Could not load cart'),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: () => context.read<CartCubit>().loadCart(),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}
