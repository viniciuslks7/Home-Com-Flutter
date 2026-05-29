import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_boer/features/products/products_admin_view_model.dart';

import 'fakes.dart';

void main() {
  group('ProductsAdminViewModel', () {
    test('create chama o repo e recarrega sem erro', () async {
      final repo = FakeProductRepository(products: [productOf('1', 'A')]);
      final vm = ProductsAdminViewModel(repo);
      await vm.load();

      final error = await vm.create(payloadFixture);
      expect(error, isNull);
      expect(repo.createCalls, 1);
      expect(vm.status, AdminStatus.ready);
      expect(vm.isProcessing, isFalse);
    });

    test('falha na exclusao retorna mensagem e zera processing', () async {
      final repo = FakeProductRepository(
        products: [productOf('1', 'A')],
        throwOnWrite: true,
      );
      final vm = ProductsAdminViewModel(repo);
      await vm.load();

      final error = await vm.delete(productOf('1', 'A'));
      expect(error, isNotNull);
      expect(vm.isProcessing, isFalse);
    });
  });
}
