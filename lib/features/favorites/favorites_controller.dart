import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Favoritos do usuário (wishlist), persistidos localmente por dispositivo.
class FavoritesController extends ChangeNotifier {
  static const _key = 'favorite_product_ids';

  final Set<String> _ids = <String>{};
  bool _loaded = false;

  Set<String> get ids => _ids;
  int get count => _ids.length;
  bool isFavorite(String id) => _ids.contains(id);

  Future<void> ensureLoaded() async {
    if (_loaded) return;
    _loaded = true;
    final prefs = await SharedPreferences.getInstance();
    _ids.addAll(prefs.getStringList(_key) ?? const <String>[]);
    notifyListeners();
  }

  Future<void> toggle(String id) async {
    if (!_ids.add(id)) {
      _ids.remove(id);
    }
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, _ids.toList());
  }
}
