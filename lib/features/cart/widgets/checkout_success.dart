import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// Diálogo de confirmação da compra, exibido pela tela que abriu o checkout
/// (context estável, após o sheet fechar). Na Fase 3 o ícone dá lugar a uma
/// animação Rive de personagem comemorando.
Future<void> showCheckoutSuccess(BuildContext context) {
  final palette = context.palette;
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      icon: Icon(Icons.check_circle, color: palette.success, size: 56),
      title: const Text('Pagamento aprovado'),
      content: const Text(
        'Obrigado por comprar conosco. Seu pedido está em processamento.',
        textAlign: TextAlign.center,
      ),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: const Text('Continuar'),
        ),
      ],
    ),
  );
}
