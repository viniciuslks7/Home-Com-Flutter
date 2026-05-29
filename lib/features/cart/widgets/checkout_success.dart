import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:rive/rive.dart' hide Image;

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';

/// Diálogo de compra concluída, exibido pela tela que abriu o checkout (context
/// estável, após o sheet fechar). Mostra o mascote (coelho) com confete.
Future<void> showCheckoutSuccess(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) {
      final theme = Theme.of(dialogContext);
      return Dialog(
        insetPadding: const EdgeInsets.all(AppSpacing.xl),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.lg,
            AppSpacing.xl,
            AppSpacing.xl,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 170, width: 220, child: _Celebration()),
              Text(
                'Compra realizada!',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
                textAlign: TextAlign.center,
              ).animate().fadeIn(delay: 150.ms).slideY(begin: 0.3, end: 0),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Obrigado por comprar conosco. Seu pedido já está em processamento.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xl),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Continuar'),
                ),
              ),
            ],
          ),
        ),
      ).animate().fadeIn(duration: 200.ms).scale(
        begin: const Offset(0.92, 0.92),
        end: const Offset(1, 1),
        curve: Curves.easeOutBack,
        duration: 320.ms,
      );
    },
  );
}

/// Mascote (coelho idle) com uma chuva de confete por cima.
class _Celebration extends StatelessWidget {
  const _Celebration();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final palette = context.palette;
    final colors = [
      palette.brand,
      scheme.primary,
      scheme.tertiary,
      palette.warning,
      scheme.secondary,
    ];

    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        const _MascotRive(),
        ...List.generate(14, (i) {
          final color = colors[i % colors.length];
          final left = (i * 16.0) % 200;
          final delay = (i * 90) % 1200;
          return Positioned(
            top: 0,
            left: left,
            child:
                Container(
                  width: 7,
                  height: 13,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ).animate(onPlay: (c) => c.repeat()).custom(
                  duration: 1500.ms,
                  delay: delay.ms,
                  builder: (context, value, child) => Opacity(
                    opacity: (1 - value).clamp(0.0, 1.0),
                    child: Transform.translate(
                      offset: Offset((value - 0.5) * 20, value * 150),
                      child: Transform.rotate(angle: value * 6.28, child: child),
                    ),
                  ),
                ),
          );
        }),
      ],
    );
  }
}

class _MascotRive extends StatelessWidget {
  const _MascotRive();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 170,
      width: 220,
      child: RiveAnimation.asset('assets/rive/bunny_login.riv', fit: BoxFit.contain),
    );
  }
}
