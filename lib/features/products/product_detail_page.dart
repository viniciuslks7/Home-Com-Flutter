import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/product_image.dart';
import '../cart/cart_provider.dart';
import '../favorites/favorite_button.dart';
import 'product.dart';

class ProductDetailPage extends StatelessWidget {
  const ProductDetailPage({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = context.palette;

    final cart = context.watch<CartProvider>();
    final quantity =
        cart.items
            .where((item) => item.product.id == product.id)
            .firstOrNull
            ?.quantity ??
        0;

    return Scaffold(
      appBar: AppBar(
        title: Text(product.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          FavoriteButton(productId: product.id),
          const SizedBox(width: AppSpacing.sm),
        ],
      ),
      body: ListView(
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: ProductImage(
              source: product.imageUrl,
              fallbackIcon: Icons.satellite_alt_outlined,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (product.brand != null && product.brand!.isNotEmpty)
                  Text(
                    product.brand!.toUpperCase(),
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.primary,
                      letterSpacing: 0.6,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  product.name,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  Money.format(product.price),
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: palette.brand,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                Text('Descrição', style: theme.textTheme.titleMedium),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  product.description,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: quantity == 0
              ? FilledButton.icon(
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    cart.addItem(product);
                  },
                  icon: const Icon(Icons.add_shopping_cart),
                  label: const Text('Adicionar ao carrinho'),
                )
              : Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 54,
                        decoration: BoxDecoration(
                          color: scheme.secondaryContainer,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove),
                              color: scheme.onSecondaryContainer,
                              onPressed: () {
                                HapticFeedback.lightImpact();
                                cart.decreaseQuantity(product.id);
                              },
                            ),
                            Text(
                              '$quantity no carrinho',
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: scheme.onSecondaryContainer,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.add),
                              color: scheme.onSecondaryContainer,
                              onPressed: () {
                                HapticFeedback.lightImpact();
                                cart.addItem(product);
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
