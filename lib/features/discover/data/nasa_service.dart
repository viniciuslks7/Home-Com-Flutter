import 'dart:convert';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;

/// Astronomy Picture of the Day (NASA APOD).
class Apod {
  const Apod({
    required this.title,
    required this.date,
    required this.explanation,
    required this.imageUrl,
    required this.isVideo,
  });

  final String title;
  final String date;
  final String explanation;
  final String? imageUrl;
  final bool isVideo;
}

/// Consome a NASA APOD (gratuita via DEMO_KEY, com CORS liberado para web).
class NasaService {
  NasaService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const _endpoint =
      'https://api.nasa.gov/planetary/apod?thumbs=true&api_key=DEMO_KEY';

  Future<Apod> fetchApod() async {
    final response = await _client.get(Uri.parse(_endpoint));
    if (response.statusCode != 200) {
      throw Exception('Falha ao consultar a NASA (HTTP ${response.statusCode}).');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final isVideo = (data['media_type'] as String?) == 'video';
    final imageUrl = isVideo
        ? data['thumbnail_url'] as String?
        : (data['hdurl'] as String?) ?? (data['url'] as String?);

    return Apod(
      title: (data['title'] as String?) ?? '',
      date: (data['date'] as String?) ?? '',
      explanation: (data['explanation'] as String?) ?? '',
      imageUrl: _webSafeImage(imageUrl),
      isVideo: isVideo,
    );
  }

  /// Na web, a imagem da APOD (apod.nasa.gov) não envia CORS e não pode ser
  /// desenhada no canvas. Roteamos por um proxy de imagem gratuito com CORS.
  String? _webSafeImage(String? url) {
    if (url == null || url.isEmpty || !kIsWeb) return url;
    final stripped = url.replaceFirst(RegExp(r'^https?://'), '');
    return 'https://images.weserv.nl/?url=ssl:$stripped';
  }
}
