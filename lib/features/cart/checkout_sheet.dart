import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/product_image.dart';
import 'cart_provider.dart';
import 'checkout_view_model.dart';
import 'data/shipping_service.dart';

class CheckoutSheet extends StatelessWidget {
  const CheckoutSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (ctx) => CheckoutViewModel(
        ctx.read<CartProvider>(),
        ctx.read<ShippingService>(),
      ),
      child: const _CheckoutView(),
    );
  }
}

class _CheckoutView extends StatefulWidget {
  const _CheckoutView();

  @override
  State<_CheckoutView> createState() => _CheckoutViewState();
}

class _CheckoutViewState extends State<_CheckoutView> {
  final _cepController = TextEditingController();
  final _couponController = TextEditingController();
  final _cepMask = MaskTextInputFormatter(
    mask: '#####-###',
    filter: {'#': RegExp(r'[0-9]')},
  );

  @override
  void dispose() {
    _cepController.dispose();
    _couponController.dispose();
    super.dispose();
  }

  Future<void> _pay() async {
    HapticFeedback.heavyImpact();
    await context.read<CheckoutViewModel>().processPayment();
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final cart = context.watch<CartProvider>();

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
          child: cart.items.isEmpty
              ? const _EmptyCart()
              : _CartContent(
                  cart: cart,
                  cepController: _cepController,
                  couponController: _couponController,
                  cepMask: _cepMask,
                  onPay: _pay,
                ),
        ),
      ),
    );
  }
}

class _EmptyCart extends StatelessWidget {
  const _EmptyCart();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      height: 240,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const _DragHandle(),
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
}

class _CartContent extends StatelessWidget {
  const _CartContent({
    required this.cart,
    required this.cepController,
    required this.couponController,
    required this.cepMask,
    required this.onPay,
  });

  final CartProvider cart;
  final TextEditingController cepController;
  final TextEditingController couponController;
  final MaskTextInputFormatter cepMask;
  final VoidCallback onPay;

  Future<void> _calcularFrete(BuildContext context) async {
    HapticFeedback.lightImpact();
    final messenger = ScaffoldMessenger.of(context);
    final error = await context.read<CheckoutViewModel>().calcularFrete(
      cepController.text,
    );
    if (!context.mounted) return;
    final message =
        error ??
        (cart.shippingCost == 0
            ? 'Frete gratis para ${cart.shippingLabel}!'
            : 'Frete para ${cart.shippingLabel}: ${Money.format(cart.shippingCost)}');
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  void _aplicarCupom(BuildContext context) {
    HapticFeedback.lightImpact();
    final message = context.read<CheckoutViewModel>().applyCoupon(
      couponController.text,
    );
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = context.palette;
    final checkout = context.watch<CheckoutViewModel>();

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.88,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          const _DragHandle(),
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
          _FieldAction(
            controller: cepController,
            hint: 'CEP',
            buttonLabel: 'Frete',
            loading: checkout.shippingLoading,
            keyboardType: TextInputType.number,
            inputFormatters: [cepMask],
            onPressed: () => _calcularFrete(context),
          ),
          const SizedBox(height: AppSpacing.sm),
          _FieldAction(
            controller: couponController,
            hint: 'Cupom (ex.: PROMO10, AURORA)',
            buttonLabel: 'Aplicar',
            onPressed: () => _aplicarCupom(context),
          ),
          const SizedBox(height: AppSpacing.lg),
          _SummaryRow(label: 'Subtotal', value: Money.format(cart.subtotalAmount)),
          if (cart.hasShipping)
            _SummaryRow(
              label: 'Frete (${cart.shippingLabel})',
              value: cart.shippingCost == 0
                  ? 'Gratis'
                  : Money.format(cart.shippingCost),
            ),
          if (cart.discount > 0)
            _SummaryRow(
              label: 'Desconto (${cart.appliedCoupon})',
              value: '- ${Money.format(cart.discount)}',
              color: palette.brand,
            ),
          const Divider(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total', style: theme.textTheme.titleMedium),
              Text(
                Money.format(cart.totalAmount),
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: palette.brand,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          _PaymentCard(
            installments: checkout.installments,
            onChanged: context.read<CheckoutViewModel>().setInstallments,
          ),
          const SizedBox(height: AppSpacing.lg),
          SizedBox(
            height: 54,
            child: checkout.processing
                ? Center(child: CircularProgressIndicator(color: scheme.primary))
                : FilledButton.icon(
                    onPressed: onPay,
                    icon: const Icon(Icons.lock_outline),
                    label: Text(
                      'Pagar ${Money.format(cart.totalAmount)} em ${checkout.installments}x',
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _DragHandle extends StatelessWidget {
  const _DragHandle();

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

class _FieldAction extends StatelessWidget {
  const _FieldAction({
    required this.controller,
    required this.hint,
    required this.buttonLabel,
    required this.onPressed,
    this.loading = false,
    this.inputFormatters,
    this.keyboardType,
  });

  final TextEditingController controller;
  final String hint;
  final String buttonLabel;
  final VoidCallback onPressed;
  final bool loading;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            inputFormatters: inputFormatters,
            decoration: InputDecoration(hintText: hint, isDense: true),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        FilledButton.tonal(
          onPressed: loading ? null : onPressed,
          child: loading
              ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(buttonLabel),
        ),
      ],
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.value, this.color});

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.bodyMedium?.copyWith(
      color: color ?? theme.colorScheme.onSurfaceVariant,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text(label, style: style), Text(value, style: style)],
      ),
    );
  }
}

class _CartTile extends StatelessWidget {
  const _CartTile({required this.item});

  final CartItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = context.palette;
    final cart = context.read<CartProvider>();

    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          child: SizedBox(
            width: 52,
            height: 52,
            child: ProductImage(source: item.product.imageUrl),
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
                Money.format(item.product.price),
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
