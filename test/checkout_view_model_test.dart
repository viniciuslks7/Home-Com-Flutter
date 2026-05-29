import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_boer/features/cart/cart_provider.dart';
import 'package:flutter_boer/features/cart/checkout_view_model.dart';

import 'fakes.dart';

void main() {
  group('CheckoutViewModel', () {
    test('altera parcelas', () {
      final vm = CheckoutViewModel(CartProvider());
      expect(vm.installments, 1);
      vm.setInstallments(3);
      expect(vm.installments, 3);
    });

    test('processPayment finaliza o pedido e limpa o carrinho', () async {
      final cart = CartProvider()..addItem(productOf('1', 'A', price: 5));
      final vm = CheckoutViewModel(cart);

      await vm.processPayment();

      expect(cart.items, isEmpty);
      expect(cart.orders.length, 1);
      expect(vm.processing, isFalse);
    });
  });
}
