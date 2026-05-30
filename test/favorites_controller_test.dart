import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_boer/features/favorites/favorites_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('toggle adiciona e remove favorito', () async {
    final controller = FavoritesController();
    await controller.ensureLoaded();

    expect(controller.isFavorite('1'), isFalse);
    await controller.toggle('1');
    expect(controller.isFavorite('1'), isTrue);
    expect(controller.count, 1);

    await controller.toggle('1');
    expect(controller.isFavorite('1'), isFalse);
  });

  test('persiste entre instancias', () async {
    final first = FavoritesController();
    await first.ensureLoaded();
    await first.toggle('42');

    final second = FavoritesController();
    await second.ensureLoaded();
    expect(second.isFavorite('42'), isTrue);
  });
}
