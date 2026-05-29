import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/centered_state.dart';
import '../cart/cart_provider.dart';

class OrdersSection extends StatelessWidget {
  const OrdersSection({super.key});

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<CartProvider>().orders;

    if (orders.isEmpty) {
      return const CenteredState(
        icon: Icons.receipt_long_outlined,
        title: 'Nenhuma compra ainda',
        message: 'Seus pedidos finalizados aparecem aqui.',
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.lg),
      itemCount: orders.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
      itemBuilder: (context, index) => _OrderCard(order: orders[index])
          .animate()
          .fadeIn(duration: 280.ms, delay: ((index % 10) * 50).ms)
          .slideX(begin: 0.1, end: 0, curve: Curves.easeOut),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = context.palette;

    final delivery = AppDate.dayMonth(order.date.add(const Duration(days: 5)));

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Theme(
        data: theme.copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.xs,
          ),
          title: Text('Pedido ${order.id}', style: theme.textTheme.titleSmall),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppDate.dateTime(order.date),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Icon(
                      Icons.local_shipping_outlined,
                      size: 14,
                      color: palette.brand,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${order.status} · prev. $delivery',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: palette.brand,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          trailing: Text(
            Money.format(order.total),
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          children: [
            const Divider(height: 1),
            for (final item in order.items)
              ListTile(
                dense: true,
                title: Text(
                  item.product.name,
                  style: theme.textTheme.bodyMedium,
                ),
                subtitle: Text(
                  'Qtd: ${item.quantity}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                trailing: Text(
                  Money.format(item.product.price * item.quantity),
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ),
      ),
    );
  }
}
