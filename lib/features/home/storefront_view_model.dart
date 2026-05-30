import 'package:flutter/foundation.dart';

import '../products/product.dart';
import '../products/product_repository.dart';

enum StorefrontStatus { loading, ready, error }

enum ProductSort { padrao, precoAsc, precoDesc, nome }

/// ViewModel da vitrine: carrega o catálogo, aplica busca, filtro por marca e
/// ordenação, e expõe o estado de UI (carregando / pronto / erro).
class StorefrontViewModel extends ChangeNotifier {
  StorefrontViewModel(this._repository) {
    load();
  }

  final ProductRepository _repository;

  StorefrontStatus _status = StorefrontStatus.loading;
  List<Product> _all = const [];
  String _query = '';
  String? _brand;
  ProductSort _sort = ProductSort.padrao;

  StorefrontStatus get status => _status;
  String get query => _query;
  String? get brand => _brand;
  ProductSort get sort => _sort;
  bool get hasQuery => _query.isNotEmpty;

  /// Marcas distintas do catálogo, para o filtro.
  List<String> get brands {
    final set = <String>{};
    for (final product in _all) {
      final brand = product.brand?.trim();
      if (brand != null && brand.isNotEmpty) set.add(brand);
    }
    return set.toList()..sort();
  }

  List<Product> get products {
    final query = _query.toLowerCase();
    final list = _all.where((product) {
      final matchesQuery =
          query.isEmpty || product.name.toLowerCase().contains(query);
      final matchesBrand = _brand == null || product.brand?.trim() == _brand;
      return matchesQuery && matchesBrand;
    }).toList();

    switch (_sort) {
      case ProductSort.precoAsc:
        list.sort((a, b) => a.price.compareTo(b.price));
      case ProductSort.precoDesc:
        list.sort((a, b) => b.price.compareTo(a.price));
      case ProductSort.nome:
        list.sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        );
      case ProductSort.padrao:
        break;
    }
    return list;
  }

  Future<void> load() async {
    _status = StorefrontStatus.loading;
    notifyListeners();
    try {
      _all = await _repository.listProducts();
      _status = StorefrontStatus.ready;
    } catch (_) {
      _status = StorefrontStatus.error;
    }
    notifyListeners();
  }

  void search(String value) {
    _query = value;
    notifyListeners();
  }

  void setBrand(String? brand) {
    _brand = brand;
    notifyListeners();
  }

  void setSort(ProductSort sort) {
    _sort = sort;
    notifyListeners();
  }
}
