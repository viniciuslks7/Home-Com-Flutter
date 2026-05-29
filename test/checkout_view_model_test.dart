import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_boer/features/cart/cart_provider.dart';
import 'package:flutter_boer/features/cart/checkout_view_model.dart';
import 'package:flutter_boer/features/cart/data/shipping_service.dart';

import 'fakes.dart';

void main() {
  group('CheckoutViewModel', () {
    test('altera parcelas', () {
      final vm = CheckoutViewModel(CartProvider(), FakeShippingService());
      expect(vm.installments, 1);
      vm.setInstallments(3);
      expect(vm.installments, 3);
    });

    test('calcularFrete aplica frete e label no carrinho', () async {
      final cart = CartProvider();
      final vm = CheckoutViewModel(
        cart,
        FakeShippingService(
          quoteResult: const ShippingQuote(
            cost: 22,
            city: 'Curitiba',
            uf: 'PR',
            freeShipping: false,
          ),
        ),
      );

      final error = await vm.calcularFrete('80000-000');
      expect(error, isNull);
      expect(cart.shippingCost, 22);
      expect(cart.shippingLabel, 'Curitiba-PR');
      expect(cart.hasShipping, isTrue);
    });

    test('calcularFrete com falha retorna mensagem', () async {
      final vm = CheckoutViewModel(
        CartProvider(),
        FakeShippingService(error: const ShippingException('CEP nao encontrado.')),
      );
      final error = await vm.calcularFrete('00000-000');
      expect(error, 'CEP nao encontrado.');
    });

    test('applyCoupon retorna feedback', () {
      final vm = CheckoutViewModel(CartProvider(), FakeShippingService());
      expect(vm.applyCoupon('PROMO10'), contains('sucesso'));
      expect(vm.applyCoupon('INEXISTENTE'), contains('invalido'));
      expect(vm.applyCoupon('   '), contains('Informe'));
    });

    test('processPayment finaliza o pedido e limpa o carrinho', () async {
      final cart = CartProvider()..addItem(productOf('1', 'A', price: 5));
      final vm = CheckoutViewModel(cart, FakeShippingService());

      await vm.processPayment();

      expect(cart.items, isEmpty);
      expect(cart.orders.length, 1);
      expect(vm.processing, isFalse);
    });
  });
}
