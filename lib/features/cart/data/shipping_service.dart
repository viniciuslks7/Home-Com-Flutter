import 'dart:convert';

import 'package:http/http.dart' as http;

class ShippingQuote {
  const ShippingQuote({
    required this.cost,
    required this.city,
    required this.uf,
    required this.freeShipping,
  });

  final double cost;
  final String city;
  final String uf;
  final bool freeShipping;

  String get label => '$city-$uf';
}

class ShippingException implements Exception {
  const ShippingException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Calcula o frete a partir do CEP. Consulta o CEP na BrasilAPI (gratuita, sem
/// chave, com CORS liberado p/ web) para obter a UF e estima o frete por
/// região. Frete grátis acima de [freeShippingThreshold].
class ShippingService {
  ShippingService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const double freeShippingThreshold = 200;

  Future<ShippingQuote> quote(String cep, {required double subtotal}) async {
    final digits = cep.replaceAll(RegExp(r'\D'), '');
    if (digits.length != 8) {
      throw const ShippingException('CEP invalido. Use 8 digitos.');
    }

    final http.Response response;
    try {
      response = await _client.get(
        Uri.parse('https://brasilapi.com.br/api/cep/v1/$digits'),
      );
    } catch (_) {
      throw const ShippingException('Sem conexao para consultar o CEP.');
    }

    if (response.statusCode == 404) {
      throw const ShippingException('CEP nao encontrado.');
    }
    if (response.statusCode != 200) {
      throw const ShippingException('Nao foi possivel consultar o CEP.');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final uf = (data['state'] as String? ?? '').toUpperCase();
    final city = (data['city'] as String?) ?? '';

    final free = subtotal >= freeShippingThreshold;
    return ShippingQuote(
      cost: free ? 0 : _regionalCost(uf),
      city: city,
      uf: uf,
      freeShipping: free,
    );
  }

  /// Estimativa de frete por região (UF).
  double _regionalCost(String uf) {
    const sudeste = {'SP', 'RJ', 'MG', 'ES'};
    const sul = {'PR', 'SC', 'RS'};
    const centroOeste = {'DF', 'GO', 'MT', 'MS'};
    const nordeste = {'BA', 'SE', 'AL', 'PE', 'PB', 'RN', 'CE', 'PI', 'MA'};

    if (sudeste.contains(uf)) return 15;
    if (sul.contains(uf)) return 22;
    if (centroOeste.contains(uf)) return 28;
    if (nordeste.contains(uf)) return 32;
    return 42; // Norte e fallback
  }
}
