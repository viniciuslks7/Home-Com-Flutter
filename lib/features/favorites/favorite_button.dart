import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'favorites_controller.dart';

/// Botão de favoritar (coração) reutilizável no card e no detalhe do produto.
class FavoriteButton extends StatelessWidget {
  const FavoriteButton({super.key, required this.productId});

  final String productId;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isFavorite = context.watch<FavoritesController>().isFavorite(productId);

    return IconButton.filledTonal(
      iconSize: 20,
      visualDensity: VisualDensity.compact,
      tooltip: isFavorite ? 'Remover dos favoritos' : 'Adicionar aos favoritos',
      icon: Icon(
        isFavorite ? Icons.favorite : Icons.favorite_border,
        color: isFavorite ? scheme.error : scheme.onSurfaceVariant,
      ),
      onPressed: () {
        HapticFeedback.lightImpact();
        context.read<FavoritesController>().toggle(productId);
      },
    );
  }
}
