import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import 'cart_provider.dart';

class CheckoutSheet extends StatefulWidget {
  const CheckoutSheet({super.key});

  @override
  State<CheckoutSheet> createState() => _CheckoutSheetState();
}

class _CheckoutSheetState extends State<CheckoutSheet> {
  int _installments = 1;
  bool _processing = false;
  final TextEditingController _cepController = TextEditingController();
  final TextEditingController _couponController = TextEditingController();

  @override
  void dispose() {
    _cepController.dispose();
    _couponController.dispose();
    super.dispose();
  }

  String _formatPrice(double value) {
    return 'R\$ ${value.toStringAsFixed(2).replaceAll('.', ',')}';
  }

  Future<void> _processPayment() async {
    HapticFeedback.heavyImpact();
    setState(() => _processing = true);

    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;

    context.read<CartProvider>().finalizeCheckout();
    Navigator.of(context).pop();

    final palette = context.palette;
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: Icon(Icons.check_circle, color: palette.success, size: 56),
        title: const Text('Pagamento aprovado'),
        content: const Text(
          'Obrigado por comprar conosco. Seu pedido está em processamento.',
          textAlign: TextAlign.center,
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Continuar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final cart = context.watch<CartProvider>();
    final items = cart.items;

    return Container(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppRadius.xl),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.md,
            AppSpacing.xl,
            AppSpacing.xl,
          ),
          child: items.isEmpty ? _empty(theme) : _content(context, cart),
        ),
      ),
    );
  }

  Widget _empty(ThemeData theme) {
    return SizedBox(
      height: 240,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _DragHandle(),
          const Spacer(),
          Icon(
            Icons.shopping_cart_outlined,
            size: 48,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: AppSpacing.md),
          Text('Seu carrinho está vazio', style: theme.textTheme.titleMedium),
          const Spacer(),
        ],
      ),
    );
  }

  Widget _content(BuildContext context, CartProvider cart) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = context.palette;

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.88,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          _DragHandle(),
          const SizedBox(height: AppSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Seu carrinho', style: theme.textTheme.headlineSmall),
              TextButton.icon(
                onPressed: () {
                  HapticFeedback.lightImpact();
                  cart.clearCart();
                },
                icon: Icon(Icons.delete_sweep_outlined, color: scheme.error),
                label: Text('Limpar', style: TextStyle(color: scheme.error)),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Flexible(
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: cart.items.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.xs),
              itemBuilder: (context, index) =>
                  _CartTile(item: cart.items[index]),
            ),
          ),
          const Divider(),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _cepController,
                  decoration: const InputDecoration(
                    hintText: 'CEP',
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              FilledButton.tonal(
                onPressed: () {
                  HapticFeedback.lightImpact();
                  cart.applyShipping(_cepController.text);
                },
                child: const Text('Frete'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _couponController,
                  decoration: const InputDecoration(
                    hintText: 'Cupom de desconto',
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              FilledButton.tonal(
                onPressed: () {
                  HapticFeedback.lightImpact();
                  cart.applyCoupon(_couponController.text);
                },
                child: const Text('Aplicar'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          _summaryRow(theme, 'Subtotal', _formatPrice(cart.subtotalAmount)),
          if (cart.shippingCost > 0)
            _summaryRow(theme, 'Frete', _formatPrice(cart.shippingCost)),
          if (cart.discount > 0)
            _summaryRow(
              theme,
              'Desconto (${cart.appliedCoupon})',
              '- ${_formatPrice(cart.discount)}',
              color: palette.brand,
            ),
          const Divider(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total', style: theme.textTheme.titleMedium),
              Text(
                _formatPrice(cart.totalAmount),
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: palette.brand,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          _PaymentCard(
            installments: _installments,
            onChanged: (value) => setState(() => _installments = value),
          ),
          const SizedBox(height: AppSpacing.lg),
          SizedBox(
            height: 54,
            child: _processing
                ? Center(
                    child: CircularProgressIndicator(color: scheme.primary),
                  )
                : FilledButton.icon(
                    onPressed: _processPayment,
                    icon: const Icon(Icons.lock_outline),
                    label: Text(
                      'Pagar ${_formatPrice(cart.totalAmount)} em ${_installments}x',
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(
    ThemeData theme,
    String label,
    String value, {
    Color? color,
  }) {
    final style = theme.textTheme.bodyMedium?.copyWith(
      color: color ?? theme.colorScheme.onSurfaceVariant,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text(value, style: style),
        ],
      ),
    );
  }
}

class _DragHandle extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 44,
        height: 4,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.outlineVariant,
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
      ),
    );
  }
}

class _CartTile extends StatelessWidget {
  const _CartTile({required this.item});

  final CartItem item;

  String _formatPrice(double value) {
    return 'R\$ ${value.toStringAsFixed(2).replaceAll('.', ',')}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = context.palette;
    final cart = context.read<CartProvider>();
    final url = item.product.imageUrl;
    final hasNetwork = url != null && url.startsWith('http');

    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          child: Container(
            width: 52,
            height: 52,
            color: scheme.surfaceContainerHighest,
            child: hasNetwork
                ? Image.network(
                    url,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Icon(
                      Icons.image_outlined,
                      color: scheme.onSurfaceVariant,
                    ),
                  )
                : Icon(Icons.image_outlined, color: scheme.onSurfaceVariant),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.product.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall,
              ),
              Text(
                _formatPrice(item.product.price),
                style: theme.textTheme.bodySmall?.copyWith(color: palette.brand),
              ),
            ],
          ),
        ),
        IconButton(
          visualDensity: VisualDensity.compact,
          icon: const Icon(Icons.remove_circle_outline),
          color: scheme.onSurfaceVariant,
          onPressed: () {
            HapticFeedback.lightImpact();
            cart.decreaseQuantity(item.product.id);
          },
        ),
        Text('${item.quantity}', style: theme.textTheme.titleSmall),
        IconButton(
          visualDensity: VisualDensity.compact,
          icon: const Icon(Icons.add_circle_outline),
          color: scheme.primary,
          onPressed: () {
            HapticFeedback.lightImpact();
            cart.addItem(item.product);
          },
        ),
      ],
    );
  }
}

class _PaymentCard extends StatelessWidget {
  const _PaymentCard({required this.installments, required this.onChanged});

  final int installments;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        children: [
          Icon(Icons.credit_card, color: scheme.primary),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Cartão de crédito', style: theme.textTheme.titleSmall),
                Text(
                  '**** **** **** 1234',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          DropdownButton<int>(
            value: installments,
            underline: const SizedBox(),
            borderRadius: BorderRadius.circular(AppRadius.md),
            items: [for (var i = 1; i <= 6; i++) i]
                .map((v) => DropdownMenuItem(value: v, child: Text('${v}x')))
                .toList(),
            onChanged: (value) {
              if (value != null) onChanged(value);
            },
          ),
        ],
      ),
    );
  }
}
