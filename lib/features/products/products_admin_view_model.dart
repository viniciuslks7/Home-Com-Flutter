import 'package:flutter/foundation.dart';

import 'product.dart';
import 'product_repository.dart';

enum AdminStatus { loading, ready, error }

/// ViewModel da administração de produtos: lista o catálogo e executa o CRUD
/// no MockAPI, recarregando a lista após cada operação. Os comandos retornam a
/// mensagem de erro (ou `null` em sucesso) para a View exibir o feedback.
class ProductsAdminViewModel extends ChangeNotifier {
  ProductsAdminViewModel(this._repository) {
    load();
  }

  final ProductRepository _repository;

  AdminStatus _status = AdminStatus.loading;
  List<Product> _products = const [];
  String _errorMessage = '';
  bool _isProcessing = false;

  AdminStatus get status => _status;
  List<Product> get products => _products;
  String get errorMessage => _errorMessage;
  bool get isProcessing => _isProcessing;

  Future<void> load() async {
    _status = AdminStatus.loading;
    notifyListeners();
    try {
      _products = await _repository.listProducts();
      _status = AdminStatus.ready;
    } catch (error) {
      _errorMessage = _readableError(error, 'Falha ao carregar catalogo MockAPI.');
      _status = AdminStatus.error;
    }
    notifyListeners();
  }

  Future<String?> create(ProductFormPayload payload) => _run(
    () => _repository.createProduct(payload),
    'Nao foi possivel cadastrar o produto.',
  );

  Future<String?> update(Product product, ProductFormPayload payload) => _run(
    () => _repository.updateProduct(product, payload),
    'Nao foi possivel atualizar o produto.',
  );

  Future<String?> delete(Product product) => _run(
    () => _repository.deleteProduct(product),
    'Nao foi possivel excluir o produto.',
  );

  Future<String?> _run(Future<void> Function() action, String fallback) async {
    _isProcessing = true;
    notifyListeners();
    try {
      await action();
      _products = await _repository.listProducts();
      _status = AdminStatus.ready;
      return null;
    } catch (error) {
      return _readableError(error, fallback);
    } finally {
      _isProcessing = false;
      notifyListeners();
    }
  }

  String _readableError(Object error, String fallback) {
    final raw = error.toString().trim();
    if (raw.isEmpty) return fallback;
    if (raw.startsWith('Bad state: ')) return raw.replaceFirst('Bad state: ', '');
    if (raw.startsWith('Exception: ')) return raw.replaceFirst('Exception: ', '');
    if (raw.startsWith('FormatException: ')) {
      return raw.replaceFirst('FormatException: ', '');
    }
    return raw;
  }
}
