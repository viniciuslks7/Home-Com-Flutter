import 'dart:convert';
import 'package:flutter/foundation.dart';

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
  static const String _mockApiBase =
      'https://69fe16e28c70b15fa3ca33e9.mockapi.io/products/products';

  /// Lista todos os produtos do MockAPI.
  Future<List<Product>> listProducts() async {
    final uri = Uri.parse(_mockApiBase);
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);
      if (decoded is List) {
        return decoded
            .map((item) => Product.fromJsonRecord(_toStringDynamicMap(item)))
            .toList();
      }
    } else if (response.statusCode == 404) {
      debugPrint(
        'MockAPI: Nenhum produto encontrado (404). '
        'Cadastre produtos pela tela de Produtos do app.',
      );
      return [];
    }

    throw StateError(
      'Falha ao carregar produtos do MockAPI (HTTP ${response.statusCode}).',
    );
  }

  /// Cria um novo produto no MockAPI.
  Future<void> createProduct(ProductFormPayload payload) async {
    final uri = Uri.parse(_mockApiBase);
    final body = jsonEncode(<String, dynamic>{
      'nome': payload.name,
      'marca': payload.brand,
      'descricao': payload.description,
      'preco': payload.price.toString(),
      'imagem': payload.imageUrl ?? '',
    });

    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: body,
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw StateError(
        'Falha ao criar produto no MockAPI (HTTP ${response.statusCode}).',
      );
    }
  }

  /// Atualiza um produto existente no MockAPI.
  Future<void> updateProduct(Product product, ProductFormPayload payload) async {
    final uri = Uri.parse('$_mockApiBase/${product.id}');
    final body = jsonEncode(<String, dynamic>{
      'nome': payload.name,
      'marca': payload.brand,
      'descricao': payload.description,
      'preco': payload.price.toString(),
      'imagem': payload.imageUrl ?? '',
    });

    final response = await http.put(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: body,
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw StateError(
        'Falha ao atualizar produto no MockAPI (HTTP ${response.statusCode}).',
      );
    }
  }

  /// Deleta um produto do MockAPI.
  Future<void> deleteProduct(Product product) async {
    final uri = Uri.parse('$_mockApiBase/${product.id}');
    final response = await http.delete(uri);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw StateError(
        'Falha ao deletar produto no MockAPI (HTTP ${response.statusCode}).',
      );
    }
  }

  Map<String, dynamic> _toStringDynamicMap(Object? item) {
    if (item is! Map) {
      throw const FormatException('Item de produto invalido.');
    }

    final mapped = <String, dynamic>{};
    for (final entry in item.entries) {
      mapped[entry.key.toString()] = entry.value;
    }
    return mapped;
  }
}
