import 'package:flutter/foundation.dart';
import '../products/product.dart';

class CartItem {
  final Product product;
  int quantity;

  CartItem({required this.product, this.quantity = 1});
}

class Order {
  final String id;
  final DateTime date;
  final List<CartItem> items;
  final double total;
  final String status;

  Order({
    required this.id,
    required this.date,
    required this.items,
    required this.total,
    this.status = 'Em processamento',
  });
}

class CartProvider extends ChangeNotifier {
  final List<CartItem> _items = [];
  final List<Order> _orders = []; // Mock history
  
  double _shippingCost = 0.0;
  String _shippingLabel = '';
  double _discount = 0.0;
  String _appliedCoupon = '';

  List<CartItem> get items => _items;
  List<Order> get orders => _orders;
  double get shippingCost => _shippingCost;
  String get shippingLabel => _shippingLabel;
  bool get hasShipping => _shippingLabel.isNotEmpty;
  double get discount => _discount;
  String get appliedCoupon => _appliedCoupon;

  int get itemCount => _items.fold(0, (total, item) => total + item.quantity);

  double get subtotalAmount {
    double total = 0.0;
    for (var item in _items) {
      total += item.product.price * item.quantity;
    }
    return total;
  }

  double get totalAmount {
    double total = subtotalAmount + _shippingCost - _discount;
    return total < 0 ? 0 : total;
  }

  void addItem(Product product) {
    int index = _items.indexWhere((item) => item.product.id == product.id);
    if (index >= 0) {
      _items[index].quantity++;
    } else {
      _items.add(CartItem(product: product));
    }
    notifyListeners();
  }

  void removeItem(String productId) {
    _items.removeWhere((item) => item.product.id == productId);
    notifyListeners();
  }

  void decreaseQuantity(String productId) {
    int index = _items.indexWhere((item) => item.product.id == productId);
    if (index >= 0) {
      if (_items[index].quantity > 1) {
        _items[index].quantity--;
      } else {
        _items.removeAt(index);
      }
      notifyListeners();
    }
  }

  void clearCart() {
    _items.clear();
    _shippingCost = 0.0;
    _shippingLabel = '';
    _discount = 0.0;
    _appliedCoupon = '';
    notifyListeners();
  }

  void setShipping(double cost, String label) {
    _shippingCost = cost;
    _shippingLabel = label;
    notifyListeners();
  }

  bool applyCoupon(String couponCode) {
    final code = couponCode.trim().toUpperCase();
    if (code == 'PROMO10') {
      _discount = 10.00;
      _appliedCoupon = code;
      notifyListeners();
      return true;
    }
    if (code == 'AURORA') {
      _discount = subtotalAmount * 0.15; // 15% off
      _appliedCoupon = code;
      notifyListeners();
      return true;
    }
    _discount = 0.0;
    _appliedCoupon = '';
    notifyListeners();
    return false;
  }

  void finalizeCheckout() {
    if (_items.isEmpty) return;

    final newOrder = Order(
      id: 'PED-${DateTime.now().millisecondsSinceEpoch.toString().substring(5)}',
      date: DateTime.now(),
      items: List.from(_items),
      total: totalAmount,
    );

    _orders.insert(0, newOrder);
    clearCart();
  }
}
