import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// Imagem de produto unificada: trata URL http (com cache), base64 (com ou sem
/// prefixo `data:image`) e placeholder. Substitui as cópias espalhadas pelas telas.
class ProductImage extends StatelessWidget {
  const ProductImage({
    super.key,
    required this.source,
    this.fallbackIcon = Icons.image_outlined,
  });

  final String? source;
  final IconData fallbackIcon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    Widget placeholder([IconData? icon]) => ColoredBox(
      color: scheme.surfaceContainerHighest,
      child: Center(
        child: Icon(icon ?? fallbackIcon, size: 40, color: scheme.onSurfaceVariant),
      ),
    );

    final src = source;
    if (src == null || src.isEmpty) return placeholder();

    if (src.startsWith('http')) {
      return CachedNetworkImage(
        imageUrl: src,
        fit: BoxFit.cover,
        placeholder: (_, _) => placeholder(),
        errorWidget: (_, _, _) => placeholder(Icons.broken_image_outlined),
      );
    }

    try {
      final base64Part = src.contains(',') ? src.split(',').last : src;
      return Image.memory(
        base64Decode(base64Part),
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => placeholder(Icons.broken_image_outlined),
      );
    } catch (_) {
      return placeholder(Icons.broken_image_outlined);
    }
  }
}
