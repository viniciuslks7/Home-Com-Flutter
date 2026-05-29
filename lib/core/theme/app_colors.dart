import 'package:flutter/material.dart';

/// Tokens de cor crus e paleta estendida da marca.
///
/// Os papéis semânticos do Material (primary, surface, onSurface, etc.)
/// são gerados pelo `ColorScheme.fromSeed` em [AppTheme]. Aqui ficam apenas
/// o seed da marca e os papéis extras que o M3 não cobre nativamente
/// (acento de marca/CTA, estados semânticos e gradientes de destaque).
class AppColors {
  AppColors._();

  /// Seed da marca. Ajuste este valor para regenerar todo o esquema M3.
  static const Color seed = Color(0xFF5B5BD6); // indigo-violeta

  // Acento de marca — verde aurora, usado em CTAs e destaques de preço.
  static const Color brand = Color(0xFF10B981);

  // Estados semânticos (base).
  static const Color success = Color(0xFF12B76A);
  static const Color warning = Color(0xFFF79009);
  static const Color danger = Color(0xFFF04438);
  static const Color info = Color(0xFF2E90FA);
}

/// Papéis de cor da marca que estendem o [ColorScheme] do Material.
///
/// Acessível em qualquer widget via
/// `Theme.of(context).extension<AppPalette>()!`.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.brand,
    required this.onBrand,
    required this.brandContainer,
    required this.onBrandContainer,
    required this.success,
    required this.warning,
    required this.info,
    required this.heroGradient,
  });

  final Color brand;
  final Color onBrand;
  final Color brandContainer;
  final Color onBrandContainer;
  final Color success;
  final Color warning;
  final Color info;
  final List<Color> heroGradient;

  static const AppPalette light = AppPalette(
    brand: Color(0xFF059669),
    onBrand: Color(0xFFFFFFFF),
    brandContainer: Color(0xFFD1FADF),
    onBrandContainer: Color(0xFF03543F),
    success: AppColors.success,
    warning: AppColors.warning,
    info: AppColors.info,
    heroGradient: [Color(0xFF6366F1), Color(0xFF8B5CF6), Color(0xFF22D3EE)],
  );

  static const AppPalette dark = AppPalette(
    brand: Color(0xFF34D8A6),
    onBrand: Color(0xFF00322A),
    brandContainer: Color(0xFF065F46),
    onBrandContainer: Color(0xFFD1FADF),
    success: Color(0xFF3DDC97),
    warning: Color(0xFFFDB022),
    info: Color(0xFF53B1FD),
    heroGradient: [Color(0xFF312E81), Color(0xFF6D28D9), Color(0xFF0E7490)],
  );

  @override
  AppPalette copyWith({
    Color? brand,
    Color? onBrand,
    Color? brandContainer,
    Color? onBrandContainer,
    Color? success,
    Color? warning,
    Color? info,
    List<Color>? heroGradient,
  }) {
    return AppPalette(
      brand: brand ?? this.brand,
      onBrand: onBrand ?? this.onBrand,
      brandContainer: brandContainer ?? this.brandContainer,
      onBrandContainer: onBrandContainer ?? this.onBrandContainer,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      info: info ?? this.info,
      heroGradient: heroGradient ?? this.heroGradient,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      brand: Color.lerp(brand, other.brand, t)!,
      onBrand: Color.lerp(onBrand, other.onBrand, t)!,
      brandContainer: Color.lerp(brandContainer, other.brandContainer, t)!,
      onBrandContainer: Color.lerp(onBrandContainer, other.onBrandContainer, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      info: Color.lerp(info, other.info, t)!,
      heroGradient: [
        for (var i = 0; i < heroGradient.length; i++)
          Color.lerp(heroGradient[i], other.heroGradient[i], t)!,
      ],
    );
  }
}

/// Acesso null-safe à [AppPalette] a partir do contexto. Faz fallback para a
/// paleta da brightness atual quando a extensão não está registrada (ex.: testes).
extension AppPaletteX on BuildContext {
  AppPalette get palette {
    final theme = Theme.of(this);
    return theme.extension<AppPalette>() ??
        (theme.brightness == Brightness.dark
            ? AppPalette.dark
            : AppPalette.light);
  }
}
