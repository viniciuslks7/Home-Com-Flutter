import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_boer/features/home/storefront_view_model.dart';

import 'fakes.dart';

void main() {
  group('StorefrontViewModel', () {
    test('carrega catalogo e filtra pela busca', () async {
      final vm = StorefrontViewModel(
        FakeProductRepository(
          products: [productOf('1', 'Sol'), productOf('2', 'Lua')],
        ),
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

    test('ordena por preco asc/desc e por nome', () async {
      final vm = StorefrontViewModel(
        FakeProductRepository(
          products: [
            productOf('1', 'C', price: 30),
            productOf('2', 'A', price: 10),
            productOf('3', 'B', price: 20),
          ],
        ),
      );
      await vm.load();

      vm.setSort(ProductSort.precoAsc);
      expect(vm.products.map((p) => p.price).toList(), [10, 20, 30]);

      vm.setSort(ProductSort.precoDesc);
      expect(vm.products.first.price, 30);

      vm.setSort(ProductSort.nome);
      expect(vm.products.map((p) => p.name).toList(), ['A', 'B', 'C']);
    });

    test('lista marcas e filtra por marca', () async {
      final vm = StorefrontViewModel(
        FakeProductRepository(
          products: [
            productOf('1', 'A', brand: 'Nike'),
            productOf('2', 'B', brand: 'Adidas'),
          ],
        ),
      );
      await vm.load();

      expect(vm.brands, ['Adidas', 'Nike']);
      vm.setBrand('Nike');
      expect(vm.products.single.id, '1');
    });
  });
}
