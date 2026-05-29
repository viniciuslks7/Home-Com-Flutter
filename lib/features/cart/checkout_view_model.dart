import 'package:flutter/foundation.dart';

import 'cart_provider.dart';

/// ViewModel do checkout: parcelas e processamento do pagamento (simulado).
/// Ao concluir, finaliza o pedido no [CartProvider].
class CheckoutViewModel extends ChangeNotifier {
  CheckoutViewModel(this._cart);

  final CartProvider _cart;

  int _installments = 1;
  bool _processing = false;

  int get installments => _installments;
  bool get processing => _processing;

  void setInstallments(int value) {
    _installments = value;
    notifyListeners();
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
