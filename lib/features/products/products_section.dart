import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';
import 'product.dart';
import 'product_form_sheet.dart';
import 'product_repository.dart';

class ProductsSection extends StatefulWidget {
  const ProductsSection({super.key});

  @override
  State<ProductsSection> createState() => _ProductsSectionState();
}

class _ProductsSectionState extends State<ProductsSection> {
  final ProductRepository _repository = ProductRepository();
  final Map<String, int> _cart = <String, int>{};

  late Future<List<Product>> _productsFuture;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _productsFuture = _repository.listProducts();
  }

  int get _cartCount => _cart.values.fold(0, (acc, value) => acc + value);

  void _reloadProducts() {
    setState(() {
      _productsFuture = _repository.listProducts();
    });
  }

  double _cartTotal(List<Product> products) {
    var total = 0.0;
    for (final product in products) {
      total += product.price * (_cart[product.id] ?? 0);
    }
    return total;
  }

  String _formatPrice(double value) {
    return 'R\$ ${value.toStringAsFixed(2).replaceAll('.', ',')}';
  }

  void _addToCart(Product product) {
    setState(() {
      _cart.update(product.id, (value) => value + 1, ifAbsent: () => 1);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${product.name} adicionado ao carrinho.')),
    );
  }

  Future<void> _openCreateProduct() async {
    final payload = await showProductFormSheet(context);
    if (payload == null) {
      return;
    }

    await _performCatalogAction(
      action: () => _repository.createProduct(payload),
      successMessage: 'Produto cadastrado com sucesso.',
      defaultErrorMessage: 'Nao foi possivel cadastrar o produto.',
    );
  }

  Future<void> _openEditProduct(Product product) async {
    final payload = await showProductFormSheet(context, initial: product);
    if (payload == null) {
      return;
    }

    await _performCatalogAction(
      action: () => _repository.updateProduct(product, payload),
      successMessage: 'Produto atualizado com sucesso.',
      defaultErrorMessage: 'Nao foi possivel atualizar o produto.',
    );
  }

  Future<void> _deleteProduct(Product product) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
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
        );
      },
    );

    if (shouldDelete != true) {
      return;
    }

    setState(() {
      _cart.remove(product.id);
    });

    await _performCatalogAction(
      action: () => _repository.deleteProduct(product),
      successMessage: 'Produto excluido com sucesso.',
      defaultErrorMessage: 'Nao foi possivel excluir o produto.',
    );
  }

  Future<void> _checkout(List<Product> products) async {
    final itemCount = _cartCount;
    if (itemCount == 0) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Seu carrinho esta vazio.')));
      return;
    }

    final total = _cartTotal(products);

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Resumo da compra'),
          content: Text(
            'Itens: $itemCount\n'
            'Total: ${_formatPrice(total)}\n\n'
            'Compra simulada concluida com sucesso.',
          ),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Ok'),
            ),
          ],
        );
      },
    );

    if (!mounted) {
      return;
    }

    setState(() {
      _cart.clear();
    });
  }

  Future<void> _performCatalogAction({
    required Future<void> Function() action,
    required String successMessage,
    required String defaultErrorMessage,
  }) async {
    setState(() {
      _isProcessing = true;
    });

    try {
      await action();

      if (!mounted) {
        return;
      }

      _reloadProducts();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(successMessage)));
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_readableError(error, defaultErrorMessage))),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  String _readableError(Object error, String fallbackMessage) {
    final raw = error.toString().trim();
    if (raw.isEmpty) {
      return fallbackMessage;
    }
    if (raw.startsWith('Bad state: ')) {
      return raw.replaceFirst('Bad state: ', '');
    }
    if (raw.startsWith('Exception: ')) {
      return raw.replaceFirst('Exception: ', '');
    }
    if (raw.startsWith('FormatException: ')) {
      return raw.replaceFirst('FormatException: ', '');
    }
    return raw;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Product>>(
      future: _productsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Erro ao carregar produtos: ${_readableError(snapshot.error!, 'Falha ao carregar catalogo MockAPI.')}',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          );
        }

        final products = snapshot.data ?? const <Product>[];

        return Stack(
          children: [
            ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.xxl,
              ),
              children: [
                _ProductsHeader(
                  cartCount: _cartCount,
                  cartTotal: _formatPrice(_cartTotal(products)),
                  onCreate: _openCreateProduct,
                  onReload: _reloadProducts,
                  onCheckout: () => _checkout(products),
                ),
                const SizedBox(height: 12),
                if (products.isEmpty)
                  Card(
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
                  )
                else
                  ...products.map(
                    (product) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _ProductCard(
                        product: product,
                        quantity: _cart[product.id] ?? 0,
                        priceLabel: _formatPrice(product.price),
                        onBuy: () => _addToCart(product),
                        onEdit: () => _openEditProduct(product),
                        onDelete: () => _deleteProduct(product),
                      ),
                    ),
                  ),
              ],
            ),
            if (_isProcessing)
              Positioned.fill(
                child: ColoredBox(
                  color: Colors.black45,
                  child: Center(
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 14,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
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
              ),
          ],
        );
      },
    );
  }
}

class _ProductsHeader extends StatelessWidget {
  const _ProductsHeader({
    required this.cartCount,
    required this.cartTotal,
    required this.onCreate,
    required this.onReload,
    required this.onCheckout,
  });

  final int cartCount;
  final String cartTotal;
  final VoidCallback onCreate;
  final VoidCallback onReload;
  final VoidCallback onCheckout;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Loja Astronomica Aurora',
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            const Text(
              'CRUD de produtos via MockAPI para simulacao de compras.',
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                Chip(
                  avatar: const Icon(Icons.shopping_cart_outlined, size: 18),
                  label: Text('Itens no carrinho: $cartCount'),
                ),
                Chip(
                  avatar: const Icon(Icons.payments_outlined, size: 18),
                  label: Text('Total: $cartTotal'),
                ),
                const Chip(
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
                OutlinedButton.icon(
                  onPressed: onCheckout,
                  icon: const Icon(Icons.shopping_bag_outlined),
                  label: const Text('Finalizar compra'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({
    required this.product,
    required this.quantity,
    required this.priceLabel,
    required this.onBuy,
    required this.onEdit,
    required this.onDelete,
  });

  final Product product;
  final int quantity;
  final String priceLabel;
  final VoidCallback onBuy;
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
                child: _ProductImage(imageUrl: product.imageUrl),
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
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: theme.colorScheme.primaryContainer,
                  ),
                  child: Text(
                    priceLabel,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                if (quantity > 0) Chip(label: Text('No carrinho: $quantity')),
              ],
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
                ElevatedButton.icon(
                  onPressed: onBuy,
                  icon: const Icon(Icons.add_shopping_cart_outlined),
                  label: const Text('Comprar'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductImage extends StatelessWidget {
  const _ProductImage({required this.imageUrl});

  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    if (imageUrl == null || imageUrl!.isEmpty) {
      return const _ProductImagePlaceholder();
    }

    if (imageUrl!.startsWith('data:image')) {
      final baseStr = imageUrl!.split(',').last;
      return Image.memory(
        base64Decode(baseStr),
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) =>
            const _ProductImagePlaceholder(),
      );
    }

    return CachedNetworkImage(
      imageUrl: imageUrl!,
      fit: BoxFit.cover,
      placeholder: (context, url) => const _ProductImagePlaceholder(),
      errorWidget: (context, url, error) => const _ProductImagePlaceholder(),
    );
  }
}

class _ProductImagePlaceholder extends StatelessWidget {
  const _ProductImagePlaceholder();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ColoredBox(
      color: scheme.surfaceContainerHighest,
      child: Center(
        child: Icon(
          Icons.image_outlined,
          size: 40,
          color: scheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
