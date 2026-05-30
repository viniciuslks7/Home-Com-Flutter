import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/widgets/centered_state.dart';
import '../../core/widgets/product_image.dart';
import 'apod_view_model.dart';
import 'data/nasa_service.dart';

class DiscoverSection extends StatelessWidget {
  const DiscoverSection({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (ctx) => ApodViewModel(ctx.read<NasaService>()),
      child: const _DiscoverView(),
    );
  }
}

class _DiscoverView extends StatelessWidget {
  const _DiscoverView();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ApodViewModel>();
    final scheme = Theme.of(context).colorScheme;

    return switch (vm.status) {
      ApodStatus.loading => const Center(child: CircularProgressIndicator()),
      ApodStatus.error => CenteredState(
        icon: Icons.public_off,
        title: 'Não foi possível carregar',
        message: 'Tente novamente em instantes.',
        iconColor: scheme.error,
        action: FilledButton.tonalIcon(
          onPressed: vm.load,
          icon: const Icon(Icons.refresh),
          label: const Text('Tentar novamente'),
        ),
      ),
      ApodStatus.ready => _ApodContent(apod: vm.apod!),
    };
  }
}

class _ApodContent extends StatelessWidget {
  const _ApodContent({required this.apod});

  final Apod apod;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          child: AspectRatio(
            aspectRatio: 16 / 10,
            child: apod.imageUrl != null
                ? ProductImage(source: apod.imageUrl)
                : ColoredBox(
                    color: scheme.surfaceContainerHighest,
                    child: Icon(
                      Icons.movie_outlined,
                      size: 48,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          apod.title,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Row(
          children: [
            Icon(
              Icons.auto_awesome_mosaic_outlined,
              size: 14,
              color: scheme.onSurfaceVariant,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                'Foto astronômica do dia · ${apod.date}',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          apod.explanation,
          style: theme.textTheme.bodyLarge?.copyWith(
            height: 1.5,
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        Text(
          'Fonte: NASA — Astronomy Picture of the Day',
          style: theme.textTheme.labelSmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
