import 'package:cloud_firestore/cloud_firestore.dart';

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.createdAt,
    required this.updatedAt,
    this.imageUrl,
    this.brand,
  });

  final String id;
  final String name;
  final String description;
  final double price;
  final String? imageUrl;
  final String? brand;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory Product.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    return Product(
      id: doc.id,
      name: (data['nome'] as String?)?.trim() ?? '',
      description: (data['descricao'] as String?)?.trim() ?? '',
      price: _toDouble(data['preco']),
      imageUrl: (data['imagemUrl'] as String?)?.trim(),
      brand: (data['marca'] as String?)?.trim(),
      createdAt: (data['criadoEm'] as Timestamp?)?.toDate(),
      updatedAt: (data['atualizadoEm'] as Timestamp?)?.toDate(),
    );
  }

  factory Product.fromJsonRecord(Map<String, dynamic> data) {
    final parsedId =
        _readOptionalString(data, const ['id']) ?? 'produto-${data.hashCode}';
    return Product(
      id: parsedId,
      name: _readOptionalString(data, const ['nome', 'name']) ?? '',
      description:
          _readOptionalString(data, const ['descricao', 'description']) ?? '',
      price: _toDouble(data['preco'] ?? data['price']),
      imageUrl: _readOptionalString(data, const [
        'imagem',
        'imagemUrl',
        'image',
        'imageUrl',
      ]),
      brand: _readOptionalString(data, const ['marca', 'brand']),
      createdAt: null,
      updatedAt: null,
    );
  }

  static double _toDouble(Object? value) {
    if (value is num) {
      return value.toDouble();
    }
    if (value is String) {
      final normalized = value.replaceAll(',', '.').trim();
      return double.tryParse(normalized) ?? 0;
    }
    return 0;
  }

  static String? _readOptionalString(
    Map<String, dynamic> data,
    List<String> keys,
  ) {
    for (final key in keys) {
      final value = data[key];
      if (value == null) {
        continue;
      }
      final normalized = value.toString().trim();
      if (normalized.isNotEmpty) {
        return normalized;
      }
    }
    return null;
  }
}
