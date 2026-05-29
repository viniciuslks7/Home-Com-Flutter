import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_boer/features/cart/cart_provider.dart';

import 'fakes.dart';

void main() {
  group('CartProvider', () {
    test('adiciona, soma subtotal e diminui quantidade', () {
      final cart = CartProvider();
      final product = productOf('1', 'A', price: 10);

      cart.addItem(product);
      cart.addItem(product);
      expect(cart.itemCount, 2);
      expect(cart.subtotalAmount, 20);

      cart.decreaseQuantity('1');
      expect(cart.itemCount, 1);

      cart.removeItem('1');
      expect(cart.items, isEmpty);
    });

    test('cupom PROMO10 aplica desconto fixo e total nao fica negativo', () {
      final cart = CartProvider();
      cart.addItem(productOf('1', 'A', price: 8));

      cart.applyCoupon('PROMO10');
      expect(cart.discount, 10);
      expect(cart.totalAmount, 0);
    });

    test('cupom AURORA aplica 15%', () {
      final cart = CartProvider();
      cart.addItem(productOf('1', 'A', price: 100));

      cart.applyCoupon('AURORA');
      expect(cart.discount, closeTo(15, 0.001));
      expect(cart.totalAmount, closeTo(85, 0.001));
    });

    test('finalizeCheckout cria pedido e limpa o carrinho', () {
      final cart = CartProvider();
      cart.addItem(productOf('1', 'A', price: 10));

      cart.finalizeCheckout();
      expect(cart.items, isEmpty);
      expect(cart.orders.length, 1);
      expect(cart.orders.first.total, 10);
    });
  });
}
