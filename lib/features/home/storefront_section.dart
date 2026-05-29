import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../cart/cart_provider.dart';
import '../products/product.dart';
import '../products/product_repository.dart';

class StorefrontSection extends StatefulWidget {
  const StorefrontSection({super.key});

  @override
  State<StorefrontSection> createState() => _StorefrontSectionState();
}

class _StorefrontSectionState extends State<StorefrontSection> {
  final ProductRepository _repository = ProductRepository();
  late Future<List<Product>> _productsFuture;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  void _refresh() {
    setState(() {
      _productsFuture = _repository.listProducts();
    });
  }

  String _formatPrice(double value) {
    return 'R\$ ${value.toStringAsFixed(2).replaceAll('.', ',')}';
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Product>>(
      future: _productsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const _StorefrontShimmer();
        }

        if (snapshot.hasError) {
          return _StorefrontError(onRetry: _refresh);
        }

        final products = snapshot.data ?? [];
        final query = _searchQuery.toLowerCase();
        final filtered = products
            .where((p) => p.name.toLowerCase().contains(query))
            .toList();

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
                AppSpacing.sm,
              ),
              child: TextField(
                onChanged: (value) => setState(() => _searchQuery = value),
                decoration: const InputDecoration(
                  hintText: 'Pesquisar produtos...',
                  prefixIcon: Icon(Icons.search),
                ),
              ),
            ),
            Expanded(
              child: filtered.isEmpty
                  ? _StorefrontEmpty(hasQuery: _searchQuery.isNotEmpty)
                  : RefreshIndicator(
                      onRefresh: () async => _refresh(),
                      child: GridView.builder(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.lg,
                          AppSpacing.sm,
                          AppSpacing.lg,
                          96,
                        ),
                        gridDelegate:
                            const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 240,
                          childAspectRatio: 0.62,
                          crossAxisSpacing: AppSpacing.lg,
                          mainAxisSpacing: AppSpacing.lg,
                        ),
                        itemCount: filtered.length,
                        itemBuilder: (context, index) => _ProductCard(
                          product: filtered[index],
                          priceFormatted: _formatPrice(filtered[index].price),
                        ),
                      ),
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _ProductImage extends StatelessWidget {
  const _ProductImage({required this.source});

  final String? source;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    Widget fallback([IconData icon = Icons.satellite_alt_outlined]) {
      return ColoredBox(
        color: scheme.surfaceContainerHighest,
        child: Icon(icon, size: 44, color: scheme.onSurfaceVariant),
      );
    }

    if (source == null || source!.isEmpty) {
      return fallback();
    }

    if (source!.startsWith('http')) {
      return Image.network(
        source!,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return ColoredBox(
            color: scheme.surfaceContainerHighest,
            child: const Center(
              child: SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          );
        },
        errorBuilder: (context, error, stack) =>
            fallback(Icons.broken_image_outlined),
      );
    }

    try {
      return Image.memory(
        base64Decode(source!),
        fit: BoxFit.cover,
        errorBuilder: (context, error, stack) =>
            fallback(Icons.broken_image_outlined),
      );
    } catch (_) {
      return fallback(Icons.error_outline);
    }
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({required this.product, required this.priceFormatted});

  final Product product;
  final String priceFormatted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = context.palette;

    final cart = context.watch<CartProvider>();
    final quantity = cart.items
            .where((item) => item.product.id == product.id)
            .firstOrNull
            ?.quantity ??
        0;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: AppDurations.base,
      curve: AppDurations.easeOut,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, (1 - t) * 16),
          child: child,
        ),
      ),
      child: Card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: 5,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _ProductImage(source: product.imageUrl),
                  Positioned(
                    top: AppSpacing.sm,
                    right: AppSpacing.sm,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: palette.brand,
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                      child: Text(
                        priceFormatted,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: palette.onBrand,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 5,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (product.brand != null && product.brand!.isNotEmpty)
                      Text(
                        product.brand!.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.primary,
                          letterSpacing: 0.6,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    Text(
                      product.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall,
                    ),
                    const SizedBox(height: 2),
                    Expanded(
                      child: Text(
                        product.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _CardAction(product: product, quantity: quantity),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CardAction extends StatelessWidget {
  const _CardAction({required this.product, required this.quantity});

  final Product product;
  final int quantity;

  @override
  Widget build(BuildContext context) {
    final cart = context.read<CartProvider>();
    final scheme = Theme.of(context).colorScheme;

    if (quantity == 0) {
      return SizedBox(
        width: double.infinity,
        height: 38,
        child: FilledButton(
          style: FilledButton.styleFrom(
            padding: EdgeInsets.zero,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
          ),
          onPressed: () {
            HapticFeedback.lightImpact();
            cart.addItem(product);
          },
          child: const Text('Adicionar'),
        ),
      );
    }

    return Container(
      height: 38,
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _StepButton(
            icon: Icons.remove,
            onTap: () {
              HapticFeedback.lightImpact();
              cart.decreaseQuantity(product.id);
            },
          ),
          Text(
            '$quantity',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: scheme.onSecondaryContainer,
                ),
          ),
          _StepButton(
            icon: Icons.add,
            onTap: () {
              HapticFeedback.lightImpact();
              cart.addItem(product);
            },
          ),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: SizedBox(
        width: 40,
        height: 38,
        child: Icon(icon, size: 18, color: scheme.onSecondaryContainer),
      ),
    );
  }
}

class _StorefrontShimmer extends StatelessWidget {
  const _StorefrontShimmer();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Widget block(double radius) => Shimmer.fromColors(
          baseColor: scheme.surfaceContainerHighest,
          highlightColor: scheme.surfaceContainerHigh,
          child: Container(
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(radius),
            ),
          ),
        );

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.sm,
          ),
          child: SizedBox(height: 54, child: block(AppRadius.md)),
        ),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              96,
            ),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 240,
              childAspectRatio: 0.62,
              crossAxisSpacing: AppSpacing.lg,
              mainAxisSpacing: AppSpacing.lg,
            ),
            itemCount: 6,
            itemBuilder: (context, index) => block(AppRadius.lg),
          ),
        ),
      ],
    );
  }
}

class _StorefrontEmpty extends StatelessWidget {
  const _StorefrontEmpty({required this.hasQuery});

  final bool hasQuery;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return _CenteredState(
      icon: hasQuery ? Icons.search_off : Icons.inventory_2_outlined,
      title: hasQuery
          ? 'Nenhum produto encontrado'
          : 'Catálogo vazio',
      message: hasQuery
          ? 'Tente outro termo de busca.'
          : 'Cadastre produtos na área de administração.',
      iconColor: scheme.onSurfaceVariant,
    );
  }
}

class _StorefrontError extends StatelessWidget {
  const _StorefrontError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return _CenteredState(
      icon: Icons.cloud_off,
      title: 'Erro ao carregar',
      message: 'Não foi possível buscar o catálogo de produtos.',
      iconColor: scheme.error,
      action: FilledButton.tonalIcon(
        onPressed: onRetry,
        icon: const Icon(Icons.refresh),
        label: const Text('Tentar novamente'),
      ),
    );
  }
}

class _CenteredState extends StatelessWidget {
  const _CenteredState({
    required this.icon,
    required this.title,
    required this.message,
    required this.iconColor,
    this.action,
  });

  final IconData icon;
  final String title;
  final String message;
  final Color iconColor;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: iconColor),
            const SizedBox(height: AppSpacing.lg),
            Text(title, style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.xs),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (action != null) ...[
              const SizedBox(height: AppSpacing.xl),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}
