import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/centered_state.dart';
import '../../core/widgets/product_image.dart';
import 'product.dart';
import 'product_form_sheet.dart';
import 'product_repository.dart';
import 'products_admin_view_model.dart';

class ProductsSection extends StatelessWidget {
  const ProductsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (ctx) => ProductsAdminViewModel(ctx.read<ProductRepository>()),
      child: const _ProductsView(),
    );
  }
}

class _ProductsView extends StatelessWidget {
  const _ProductsView();

  Future<void> _create(BuildContext context) async {
    final payload = await showProductFormSheet(context);
    if (payload == null || !context.mounted) return;
    final error = await context.read<ProductsAdminViewModel>().create(payload);
    if (!context.mounted) return;
    _toast(context, error ?? 'Produto cadastrado com sucesso.');
  }

  Future<void> _edit(BuildContext context, Product product) async {
    final payload = await showProductFormSheet(context, initial: product);
    if (payload == null || !context.mounted) return;
    final error = await context.read<ProductsAdminViewModel>().update(
      product,
      payload,
    );
    if (!context.mounted) return;
    _toast(context, error ?? 'Produto atualizado com sucesso.');
  }

  Future<void> _delete(BuildContext context, Product product) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Excluir produto'),
        content: Text('Deseja excluir "${product.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton.tonal(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (shouldDelete != true || !context.mounted) return;
    final error = await context.read<ProductsAdminViewModel>().delete(product);
    if (!context.mounted) return;
    _toast(context, error ?? 'Produto excluido com sucesso.');
  }

  void _toast(BuildContext context, String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ProductsAdminViewModel>();
    final scheme = Theme.of(context).colorScheme;

    return Stack(
      children: [
        switch (vm.status) {
          AdminStatus.loading => const Center(child: CircularProgressIndicator()),
          AdminStatus.error => CenteredState(
            icon: Icons.cloud_off,
            title: 'Erro ao carregar',
            message: vm.errorMessage,
            iconColor: scheme.error,
            action: FilledButton.tonalIcon(
              onPressed: vm.load,
              icon: const Icon(Icons.refresh),
              label: const Text('Tentar novamente'),
            ),
          ),
          AdminStatus.ready => ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.xxl,
            ),
            children: [
              _AdminHeader(
                onCreate: () => _create(context),
                onReload: vm.load,
              ),
              const SizedBox(height: 12),
              if (vm.products.isEmpty)
                const _EmptyCatalog()
              else
                ...vm.products.map(
                  (product) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _AdminProductCard(
                      product: product,
                      onEdit: () => _edit(context, product),
                      onDelete: () => _delete(context, product),
                    ),
                  ),
                ),
            ],
          ),
        },
        if (vm.isProcessing) const _ProcessingOverlay(),
      ],
    );
  }
}

class _AdminHeader extends StatelessWidget {
  const _AdminHeader({required this.onCreate, required this.onReload});

  final VoidCallback onCreate;
  final VoidCallback onReload;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Loja Astronomica Aurora',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            const Text('CRUD de produtos via MockAPI para gestao do catalogo.'),
            const SizedBox(height: 14),
            const Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                Chip(
                  avatar: Icon(Icons.cloud_done_outlined, size: 18),
                  label: Text('Fonte: MockAPI'),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                ElevatedButton.icon(
                  onPressed: onCreate,
                  icon: const Icon(Icons.add_circle_outline),
                  label: const Text('Novo produto'),
                ),
                OutlinedButton.icon(
                  onPressed: onReload,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Atualizar lista'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyCatalog extends StatelessWidget {
  const _EmptyCatalog();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Icon(Icons.inventory_2_outlined, size: 36),
            const SizedBox(height: 10),
            Text(
              'Nenhum produto cadastrado no MockAPI.',
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            const Text(
              'Use "Novo produto" para criar o primeiro item.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _AdminProductCard extends StatelessWidget {
  const _AdminProductCard({
    required this.product,
    required this.onEdit,
    required this.onDelete,
  });

  final Product product;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: ProductImage(source: product.imageUrl),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              product.name,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            if (product.brand != null && product.brand!.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(
                'Marca: ${product.brand!}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 4),
            Text(product.description),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: theme.colorScheme.primaryContainer,
              ),
              child: Text(
                Money.format(product.price),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Editar'),
                ),
                OutlinedButton.icon(
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Excluir'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ProcessingOverlay extends StatelessWidget {
  const _ProcessingOverlay();

  @override
  Widget build(BuildContext context) {
    return const Positioned.fill(
      child: ColoredBox(
        color: Colors.black45,
        child: Center(
          child: Card(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  SizedBox(width: 12),
                  Text('Salvando...'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
