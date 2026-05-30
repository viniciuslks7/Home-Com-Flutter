import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:flutter_boer/features/discover/data/nasa_service.dart';

void main() {
  group('NasaService', () {
    test('APOD de imagem usa hdurl', () async {
      final service = NasaService(
        client: MockClient(
          (req) async => http.Response(
            '{"media_type":"image","title":"M104","date":"2026-05-29",'
                '"explanation":"galaxia","hdurl":"http://x/hd.jpg","url":"http://x/u.jpg"}',
            200,
          ),
        ),
      );

      final apod = await service.fetchApod();
      expect(apod.isVideo, isFalse);
      expect(apod.imageUrl, 'http://x/hd.jpg');
      expect(apod.title, 'M104');
    });

    test('APOD de video usa thumbnail_url', () async {
      final service = NasaService(
        client: MockClient(
          (req) async => http.Response(
            '{"media_type":"video","title":"V","date":"2026-05-29",'
                '"explanation":"video","thumbnail_url":"http://x/t.jpg","url":"http://y"}',
            200,
          ),
        ),
      );

      final apod = await service.fetchApod();
      expect(apod.isVideo, isTrue);
      expect(apod.imageUrl, 'http://x/t.jpg');
    });

    test('erro HTTP lanca excecao', () async {
      final service = NasaService(
        client: MockClient((req) async => http.Response('erro', 500)),
      );
      expect(() => service.fetchApod(), throwsA(isA<Exception>()));
    });
  });
}
