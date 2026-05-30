import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_shimmer.dart';
import '../../core/widgets/centered_state.dart';
import '../../core/widgets/product_image.dart';
import '../cart/cart_provider.dart';
import '../favorites/favorite_button.dart';
import '../products/product.dart';
import '../products/product_detail_page.dart';
import '../products/product_repository.dart';
import 'storefront_view_model.dart';

class StorefrontSection extends StatelessWidget {
  const StorefrontSection({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (ctx) => StorefrontViewModel(ctx.read<ProductRepository>()),
      child: const _StorefrontView(),
    );
  }
}

class _StorefrontView extends StatelessWidget {
  const _StorefrontView();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<StorefrontViewModel>();
    final scheme = Theme.of(context).colorScheme;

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
            onChanged: vm.search,
            decoration: const InputDecoration(
              hintText: 'Pesquisar produtos...',
              prefixIcon: Icon(Icons.search),
            ),
          ),
        ),
        if (vm.status == StorefrontStatus.ready) _FilterBar(vm: vm),
        Expanded(
          child: switch (vm.status) {
            StorefrontStatus.loading => const _StorefrontShimmer(),
            StorefrontStatus.error => CenteredState(
              icon: Icons.cloud_off,
              title: 'Erro ao carregar',
              message: 'Não foi possível buscar o catálogo de produtos.',
              iconColor: scheme.error,
              action: FilledButton.tonalIcon(
                onPressed: vm.load,
                icon: const Icon(Icons.refresh),
                label: const Text('Tentar novamente'),
              ),
            ),
            StorefrontStatus.ready =>
              vm.products.isEmpty
                  ? CenteredState(
                      icon: vm.hasQuery
                          ? Icons.search_off
                          : Icons.inventory_2_outlined,
                      title: vm.hasQuery
                          ? 'Nenhum produto encontrado'
                          : 'Catálogo vazio',
                      message: vm.hasQuery
                          ? 'Tente outro termo ou ajuste os filtros.'
                          : 'Cadastre produtos na área de administração.',
                    )
                  : RefreshIndicator(
                      onRefresh: vm.load,
                      child: _ProductGrid(products: vm.products),
                    ),
          },
        ),
      ],
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({required this.vm});

  final StorefrontViewModel vm;

  static const _sortLabels = {
    ProductSort.padrao: 'Relevância',
    ProductSort.precoAsc: 'Menor preço',
    ProductSort.precoDesc: 'Maior preço',
    ProductSort.nome: 'Nome (A-Z)',
  };

  @override
  Widget build(BuildContext context) {
    final brands = vm.brands;

    return SizedBox(
      height: 44,
      child: Row(
        children: [
          const SizedBox(width: AppSpacing.lg),
          PopupMenuButton<ProductSort>(
            initialValue: vm.sort,
            onSelected: vm.setSort,
            tooltip: 'Ordenar',
            icon: const Icon(Icons.swap_vert),
            itemBuilder: (context) => [
              for (final entry in _sortLabels.entries)
                PopupMenuItem(value: entry.key, child: Text(entry.value)),
            ],
          ),
          Expanded(
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
              children: [
                _BrandChip(
                  label: 'Todas',
                  selected: vm.brand == null,
                  onSelected: () => vm.setBrand(null),
                ),
                for (final brand in brands)
                  _BrandChip(
                    label: brand,
                    selected: vm.brand == brand,
                    onSelected: () =>
                        vm.setBrand(vm.brand == brand ? null : brand),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BrandChip extends StatelessWidget {
  const _BrandChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: AppSpacing.sm),
      child: FilterChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onSelected(),
      ),
    );
  }
}

class _ProductGrid extends StatelessWidget {
  const _ProductGrid({required this.products});

  final List<Product> products;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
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
      itemCount: products.length,
      itemBuilder: (context, index) =>
          OpenContainer(
            tappable: false,
            closedElevation: 0,
            closedColor: Colors.transparent,
            closedShape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(AppRadius.lg)),
            ),
            transitionType: ContainerTransitionType.fadeThrough,
            closedBuilder: (context, open) =>
                _ProductCard(product: products[index], onOpen: open),
            openBuilder: (context, _) =>
                ProductDetailPage(product: products[index]),
          ).animate().fadeIn(
            duration: 280.ms,
            delay: ((index % 12) * 40).ms,
          ).slideY(begin: 0.12, end: 0, curve: Curves.easeOut),
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({required this.product, required this.onOpen});

  final Product product;
  final VoidCallback onOpen;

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

    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 5,
            child: InkWell(
              onTap: onOpen,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ProductImage(
                    source: product.imageUrl,
                    fallbackIcon: Icons.satellite_alt_outlined,
                  ),
                  Positioned(
                    top: 4,
                    left: 4,
                    child: FavoriteButton(productId: product.id),
                  ),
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
                        Money.format(product.price),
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
            style: Theme.of(
              context,
            ).textTheme.titleSmall?.copyWith(color: scheme.onSecondaryContainer),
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
    return GridView.builder(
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
      itemBuilder: (context, index) => const ShimmerBox(radius: AppRadius.lg),
    );
  }
}
