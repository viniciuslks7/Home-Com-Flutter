import 'dart:convert';

import 'package:http/http.dart' as http;

import 'product.dart';

class ProductFormPayload {
  const ProductFormPayload({
    required this.name,
    required this.brand,
    required this.description,
    required this.price,
    this.imageUrl,
  });

  final String name;
  final String brand;
  final String description;
  final double price;
  final String? imageUrl;
}

class ProductRepository {
  static const String _jsonBinId = String.fromEnvironment(
    'AURORA_JSONBIN_ID',
    defaultValue: '69e17dd4856a682189414e06',
  );
  static const String _jsonBinMasterKey = String.fromEnvironment(
    'AURORA_JSONBIN_MASTER_KEY',
  );

  Future<List<Product>> listProducts() async {
    final records = await _readJsonBinRecords();
    return records.map(Product.fromJsonRecord).toList(growable: false);
  }

  Future<void> createProduct(ProductFormPayload payload) async {
    final records = await _readJsonBinRecords();
    records.add(<String, dynamic>{
      'id': _nextProductId(),
      'nome': payload.name,
      'marca': payload.brand,
      'descricao': payload.description,
      'preco': payload.price,
      'imagem': payload.imageUrl ?? '',
    });
    await _writeJsonBinRecords(records);
  }

  Future<void> updateProduct(
    Product product,
    ProductFormPayload payload,
  ) async {
    final records = await _readJsonBinRecords();
    final index = records.indexWhere(
      (item) => _normalizeId(item['id']) == product.id,
    );
    if (index < 0) {
      throw StateError('Produto "${product.name}" nao encontrado no JsonBin.');
    }

    records[index] = <String, dynamic>{
      'id': product.id,
      'nome': payload.name,
      'marca': payload.brand,
      'descricao': payload.description,
      'preco': payload.price,
      'imagem': payload.imageUrl ?? '',
    };
    await _writeJsonBinRecords(records);
  }

  Future<void> deleteProduct(Product product) async {
    final records = await _readJsonBinRecords();
    final originalLength = records.length;
    records.removeWhere((item) => _normalizeId(item['id']) == product.id);

    if (records.length == originalLength) {
      throw StateError('Produto "${product.name}" nao encontrado no JsonBin.');
    }

    await _writeJsonBinRecords(records);
  }

  Future<List<Map<String, dynamic>>> _readJsonBinRecords() async {
    _ensureJsonBinConfig();

    final uri = Uri.parse('https://api.jsonbin.io/v3/b/$_jsonBinId/latest');
    final response = await http.get(uri, headers: _jsonBinHeaders);

    if (response.statusCode != 200) {
      throw StateError(
        'Falha ao carregar produtos do JsonBin (HTTP ${response.statusCode}).',
      );
    }

    final decoded = jsonDecode(response.body);
    return _extractRecords(decoded);
  }

  Future<void> _writeJsonBinRecords(List<Map<String, dynamic>> records) async {
    _ensureJsonBinConfig();

    final uri = Uri.parse('https://api.jsonbin.io/v3/b/$_jsonBinId');
    final response = await http.put(
      uri,
      headers: <String, String>{
        ..._jsonBinHeaders,
        'Content-Type': 'application/json',
      },
      body: jsonEncode(records),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw StateError(
        'Falha ao salvar produtos no JsonBin (HTTP ${response.statusCode}).',
      );
    }
  }

  void _ensureJsonBinConfig() {
    if (_jsonBinId.isEmpty) {
      throw StateError('Defina AURORA_JSONBIN_ID para usar o catalogo.');
    }
    if (_jsonBinMasterKey.isEmpty) {
      throw StateError(
        'Defina AURORA_JSONBIN_MASTER_KEY via --dart-define para usar CRUD JsonBin.',
      );
    }
  }

  Map<String, String> get _jsonBinHeaders => <String, String>{
    'X-Master-Key': _jsonBinMasterKey,
  };

  String _nextProductId() {
    final now = DateTime.now().millisecondsSinceEpoch;
    return 'AUR-$now';
  }

  String _normalizeId(Object? value) => (value ?? '').toString().trim();

  List<Map<String, dynamic>> _extractRecords(Object? decoded) {
    if (decoded is List) {
      return decoded.map(_toStringDynamicMap).toList(growable: false);
    }

    if (decoded is Map<String, dynamic>) {
      final record = decoded['record'];
      if (record is List) {
        return record.map(_toStringDynamicMap).toList(growable: true);
      }
      if (record is Map<String, dynamic>) {
        return <Map<String, dynamic>>[_toStringDynamicMap(record)];
      }
    }

    throw const FormatException(
      'Resposta JsonBin invalida. Esperado array de produtos no "record".',
    );
  }

  Map<String, dynamic> _toStringDynamicMap(Object? item) {
    if (item is! Map) {
      throw const FormatException('Item de produto invalido no JsonBin.');
    }

    final mapped = <String, dynamic>{};
    for (final entry in item.entries) {
      mapped[entry.key.toString()] = entry.value;
    }
    return mapped;
  }
}
