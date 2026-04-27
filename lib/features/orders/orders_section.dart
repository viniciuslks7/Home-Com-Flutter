import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../cart/cart_provider.dart';

class OrdersSection extends StatelessWidget {
  const OrdersSection({super.key});

  String _formatPrice(double value) {
    return 'R\$ ${value.toStringAsFixed(2).replaceAll('.', ',')}';
  }

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<CartProvider>().orders;

    if (orders.isEmpty) {
      return const Center(
        child: Text(
          'Nenhuma compra realizada ainda.',
          style: TextStyle(color: Colors.white70, fontSize: 16),
        ),
      );
    }

    return ListView.builder(
      itemCount: orders.length,
      itemBuilder: (context, index) {
        final order = orders[index];
        final DateFormat formatter = DateFormat('dd/MM/yyyy HH:mm');
        final formattedDate = formatter.format(order.date);

        // Simular entrega 5 dias depois
        final deliveryDate = order.date.add(const Duration(days: 5));
        final formattedDelivery = DateFormat('dd/MM').format(deliveryDate);

        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          child: ExpansionTile(
            collapsedIconColor: Colors.greenAccent,
            iconColor: Colors.greenAccent,
            title: Text(
              'Pedido: ${order.id}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text(
                  'Data: $formattedDate',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
                Text(
                  'Status: ${order.status} (Prev: $formattedDelivery)',
                  style: const TextStyle(
                    color: Colors.greenAccent,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            trailing: Text(
              _formatPrice(order.total),
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: Colors.white,
              ),
            ),
            children: [
              const Divider(color: Colors.white24),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: order.items.length,
                itemBuilder: (context, i) {
                  final item = order.items[i];
                  return ListTile(
                    title: Text(
                      item.product.name,
                      style: const TextStyle(color: Colors.white),
                    ),
                    subtitle: Text(
                      'Qtd: ${item.quantity}',
                      style: const TextStyle(color: Colors.white54),
                    ),
                    trailing: Text(
                      _formatPrice(item.product.price * item.quantity),
                      style: const TextStyle(color: Colors.white70),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
