import 'package:flutter/foundation.dart';

import 'cart_provider.dart';
import 'data/shipping_service.dart';

/// ViewModel do checkout: frete (via CEP), parcelas e processamento do
/// pagamento (simulado). Ao concluir, finaliza o pedido no [CartProvider].
class CheckoutViewModel extends ChangeNotifier {
  CheckoutViewModel(this._cart, this._shipping);

  final CartProvider _cart;
  final ShippingService _shipping;

  int _installments = 1;
  bool _processing = false;
  bool _shippingLoading = false;

  int get installments => _installments;
  bool get processing => _processing;
  bool get shippingLoading => _shippingLoading;

  void setInstallments(int value) {
    _installments = value;
    notifyListeners();
  }

  /// Calcula o frete pelo CEP e aplica no carrinho. Retorna mensagem de erro
  /// (ou `null` em sucesso).
  Future<String?> calcularFrete(String cep) async {
    _shippingLoading = true;
    notifyListeners();
    try {
      final quote = await _shipping.quote(cep, subtotal: _cart.subtotalAmount);
      _cart.setShipping(quote.cost, quote.label);
      return null;
    } on ShippingException catch (e) {
      return e.message;
    } catch (_) {
      return 'Nao foi possivel calcular o frete.';
    } finally {
      _shippingLoading = false;
      notifyListeners();
    }
  }

  /// Aplica um cupom. Retorna a mensagem de feedback para a View.
  String applyCoupon(String code) {
    if (code.trim().isEmpty) return 'Informe um cupom.';
    return _cart.applyCoupon(code)
        ? 'Cupom aplicado com sucesso!'
        : 'Cupom invalido.';
  }

  Future<void> processPayment() async {
    _processing = true;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 2));
    _cart.finalizeCheckout();

    _processing = false;
    notifyListeners();
  }
}
