import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:flutter_boer/features/cart/data/shipping_service.dart';

void main() {
  group('ShippingService', () {
    test('CEP valido (SP) retorna frete regional do Sudeste', () async {
      final service = ShippingService(
        client: MockClient(
          (req) async => http.Response(
            '{"state":"SP","city":"Sao Paulo"}',
            200,
          ),
        ),
      );

      final quote = await service.quote('01001-000', subtotal: 50);
      expect(quote.uf, 'SP');
      expect(quote.city, 'Sao Paulo');
      expect(quote.cost, 15);
      expect(quote.freeShipping, isFalse);
      expect(quote.label, 'Sao Paulo-SP');
    });

    test('frete gratis acima do limite', () async {
      final service = ShippingService(
        client: MockClient(
          (req) async => http.Response('{"state":"AM","city":"Manaus"}', 200),
        ),
      );

      final quote = await service.quote('69000-000', subtotal: 250);
      expect(quote.cost, 0);
      expect(quote.freeShipping, isTrue);
    });

    test('CEP com formato invalido lanca ShippingException', () async {
      final service = ShippingService(
        client: MockClient((req) async => http.Response('', 200)),
      );
      expect(
        () => service.quote('123', subtotal: 10),
        throwsA(isA<ShippingException>()),
      );
    });

    test('CEP nao encontrado (404) lanca ShippingException', () async {
      final service = ShippingService(
        client: MockClient((req) async => http.Response('not found', 404)),
      );
      expect(
        () => service.quote('00000-000', subtotal: 10),
        throwsA(isA<ShippingException>()),
      );
    });
  });
}
