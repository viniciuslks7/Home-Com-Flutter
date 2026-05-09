import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/theme/glassmorphism.dart';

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

  void _processPayment() async {
    HapticFeedback.heavyImpact();
    setState(() {
      _processing = true;
    });

    // Simulate payment delay
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    // Finalize order
    context.read<CartProvider>().finalizeCheckout();

    Navigator.of(context).pop(); // Close sheet

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1B2E1C),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Icon(
          Icons.check_circle,
          color: Colors.greenAccent,
          size: 60,
        ),
        content: const Text(
          'Pagamento aprovado!\nObrigado por comprar conosco.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white, fontSize: 18),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(
              'Continuar',
              style: TextStyle(color: Colors.greenAccent),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final items = cart.items;
    final subtotal = cart.subtotalAmount;
    final total = cart.totalAmount;

    if (items.isEmpty) {
      return GlassContainer(
        blur: 30,
        opacity: 0.15,
        padding: EdgeInsets.zero,
        child: SizedBox(
          height: 250,
        child: const Center(
          child: Text(
            'Seu carrinho está vazio 🍃',
            style: TextStyle(fontSize: 18, color: Colors.white70),
          ),
        ),
        ),
      );
    }

    return GlassContainer(
      blur: 30,
      opacity: 0.15,
      padding: const EdgeInsets.all(24),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.85,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 50,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(5),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Seu Carrinho',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              TextButton.icon(
                onPressed: () {
                  HapticFeedback.lightImpact();
                  cart.clearCart();
                },
                icon: const Icon(Icons.delete_sweep, color: Colors.redAccent),
                label: const Text('Limpar Tudo', style: TextStyle(color: Colors.redAccent)),
              )
            ],
          ),
          const SizedBox(height: 16),
          // List of items
          Expanded(
            child: ListView.builder(
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      width: 50,
                      height: 50,
                      color: Colors.white12,
                      child: (item.product.imageUrl != null && item.product.imageUrl!.startsWith('http'))
                        ? Image.network(item.product.imageUrl!, fit: BoxFit.cover, errorBuilder: (context, error, stackTrace) => const Icon(Icons.image, color: Colors.white54))
                        : const Icon(Icons.image, color: Colors.white54),
                    ),
                  ),
                  title: Text(
                    item.product.name,
                    style: const TextStyle(color: Colors.white),
                  ),
                  subtitle: Text(
                    _formatPrice(item.product.price),
                    style: const TextStyle(color: Colors.greenAccent),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove_circle_outline, color: Colors.white54),
                        onPressed: () {
                          HapticFeedback.lightImpact();
                          cart.decreaseQuantity(item.product.id);
                        },
                      ),
                      Text('${item.quantity}', style: const TextStyle(color: Colors.white)),
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline, color: Colors.white54),
                        onPressed: () {
                          HapticFeedback.lightImpact();
                          cart.addItem(item.product);
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.redAccent),
                        onPressed: () {
                          HapticFeedback.lightImpact();
                          cart.removeItem(item.product.id);
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const Divider(color: Colors.white24),
          // Shipping and Coupon
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _cepController,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    hintText: 'CEP',
                    hintStyle: TextStyle(color: Colors.white54),
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: () {
                  HapticFeedback.lightImpact();
                  cart.applyShipping(_cepController.text);
                },
                child: const Text('Calcular Frete'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _couponController,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    hintText: 'Cupom de Desconto',
                    hintStyle: TextStyle(color: Colors.white54),
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: () {
                  HapticFeedback.lightImpact();
                  cart.applyCoupon(_couponController.text);
                },
                child: const Text('Aplicar'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Totalization Advanced
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Subtotal:', style: TextStyle(color: Colors.white70)),
              Text(_formatPrice(subtotal), style: const TextStyle(color: Colors.white70)),
            ],
          ),
          if (cart.shippingCost > 0)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Frete:', style: TextStyle(color: Colors.white70)),
                Text(_formatPrice(cart.shippingCost), style: const TextStyle(color: Colors.white70)),
              ],
            ),
          if (cart.discount > 0)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Desconto (${cart.appliedCoupon}):', style: const TextStyle(color: Colors.greenAccent)),
                Text('- ${_formatPrice(cart.discount)}', style: const TextStyle(color: Colors.greenAccent)),
              ],
            ),
          const Divider(color: Colors.white24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total:',
                style: TextStyle(fontSize: 18, color: Colors.white),
              ),
              Text(
                _formatPrice(total),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.greenAccent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          // Mockup Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF1B2E1C),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Colors.greenAccent.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.credit_card, color: Colors.greenAccent),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Cartão de Crédito',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '**** **** **** 1234',
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                DropdownButton<int>(
                  dropdownColor: const Color(0xFF1B2E1C),
                  value: _installments,
                  underline: const SizedBox(),
                  icon: const Icon(
                    Icons.keyboard_arrow_down,
                    color: Colors.greenAccent,
                  ),
                  items: [1, 2, 3, 4, 5, 6].map((int value) {
                    return DropdownMenuItem<int>(
                      value: value,
                      child: Text(
                        '${value}x',
                        style: const TextStyle(color: Colors.white),
                      ),
                    );
                  }).toList(),
                  onChanged: (newValue) {
                    if (newValue != null) {
                      setState(() {
                        _installments = newValue;
                      });
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _processing
              ? const Center(
                  child: CircularProgressIndicator(color: Colors.greenAccent),
                )
              : ElevatedButton(
                  onPressed: _processPayment,
                  child: Text(
                    'Pagar ${_formatPrice(total)} em ${_installments}x',
                  ),
                ),
        ],
      ),
      ),
    );
  }
}
