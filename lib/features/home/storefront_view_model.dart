import 'package:flutter/foundation.dart';

import '../products/product.dart';
import '../products/product_repository.dart';

enum StorefrontStatus { loading, ready, error }

/// ViewModel da vitrine: carrega o catálogo do repositório, mantém a busca e
/// expõe o estado de UI (carregando / pronto / erro).
class StorefrontViewModel extends ChangeNotifier {
  StorefrontViewModel(this._repository) {
    load();
  }

  final ProductRepository _repository;

  StorefrontStatus _status = StorefrontStatus.loading;
  List<Product> _all = const [];
  String _query = '';

  StorefrontStatus get status => _status;
  String get query => _query;
  bool get hasQuery => _query.isNotEmpty;

  List<Product> get products {
    if (_query.isEmpty) return _all;
    final q = _query.toLowerCase();
    return _all.where((p) => p.name.toLowerCase().contains(q)).toList();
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
}
