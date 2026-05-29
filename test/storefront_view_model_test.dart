import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_boer/features/home/storefront_view_model.dart';

import 'fakes.dart';

void main() {
  group('StorefrontViewModel', () {
    test('carrega catalogo e filtra pela busca', () async {
      final vm = StorefrontViewModel(
        FakeProductRepository(products: [productOf('1', 'Sol'), productOf('2', 'Lua')]),
      );
      await vm.load();

      expect(vm.status, StorefrontStatus.ready);
      expect(vm.products.length, 2);

      vm.search('lu');
      expect(vm.hasQuery, isTrue);
      expect(vm.products.single.name, 'Lua');
    });

    test('falha no repositorio vira status error', () async {
      final vm = StorefrontViewModel(FakeProductRepository(throwOnList: true));
      await vm.load();
      expect(vm.status, StorefrontStatus.error);
    });
  });
}
