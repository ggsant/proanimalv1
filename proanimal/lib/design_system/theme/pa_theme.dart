import 'package:flutter/material.dart';

import '../brand/brand_config.dart';
import '../tokens/breakpoints.dart';
import '../tokens/colors.dart';
import '../tokens/radii.dart';
import '../tokens/typography.dart';

/// Valores do design system resolvidos para a marca atual. Os componentes os
/// leem por `context.pa`; nenhum componente lê cores ou fontes da marca
/// diretamente.
@immutable
class PaTheme extends ThemeExtension<PaTheme> {
  const PaTheme({
    required this.brand,
    required this.colors,
    required this.text,
  });

  factory PaTheme.fromBrand(BrandConfig brand) {
    final colors = PaColors.fromBrand(brand.palette);
    return PaTheme(
      brand: brand,
      colors: colors,
      text: PaTextStyles(
        headingFamily: brand.headingFontFamily,
        bodyFamily: brand.bodyFontFamily,
        colors: colors,
      ),
    );
  }

  final BrandConfig brand;
  final PaColors colors;
  final PaTextStyles text;

  @override
  PaTheme copyWith({
    BrandConfig? brand,
    PaColors? colors,
    PaTextStyles? text,
  }) => PaTheme(
    brand: brand ?? this.brand,
    colors: colors ?? this.colors,
    text: text ?? this.text,
  );

  // A marca é escolhida por configuração, não animada.
  @override
  PaTheme lerp(ThemeExtension<PaTheme>? other, double t) =>
      other is PaTheme && t >= 0.5 ? other : this;
}

extension PaThemeContext on BuildContext {
  /// Tokens e marca da árvore atual.
  PaTheme get pa => Theme.of(this).extension<PaTheme>()!;

  /// Classe de largura da janela (compacto, médio ou expandido).
  PaWindowSize get windowSize =>
      PaBreakpoints.of(MediaQuery.sizeOf(this).width);
}

/// Monta o `ThemeData` do app a partir da configuração da marca.
ThemeData buildPaTheme(BrandConfig brand) {
  final pa = PaTheme.fromBrand(brand);
  final c = pa.colors;
  final t = pa.text;

  final scheme = ColorScheme(
    brightness: Brightness.light,
    primary: c.primary,
    onPrimary: c.onPrimary,
    secondary: c.accent,
    onSecondary: c.onAccent,
    error: PaColors.danger,
    onError: PaColors.onDanger,
    surface: c.surface,
    onSurface: c.ink,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: c.background,
    fontFamily: brand.bodyFontFamily,
    textTheme: TextTheme(
      displayLarge: t.displayLarge,
      displaySmall: t.displaySmall,
      headlineMedium: t.headline,
      titleLarge: t.title,
      titleMedium: t.subtitle,
      bodyLarge: t.bodyLarge,
      bodyMedium: t.body,
      bodySmall: t.bodySmall,
      labelLarge: t.label,
      labelMedium: t.labelSmall,
      labelSmall: t.caption,
    ),
    // Em computadores o Flutter usa densidade "compacta" por padrão, que
    // encolhe botões para 40 px. Fixamos a padrão para manter alvos de 44 px.
    visualDensity: VisualDensity.standard,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    dividerColor: c.line,
    textSelectionTheme: TextSelectionThemeData(cursorColor: c.primary),
    drawerTheme: DrawerThemeData(
      backgroundColor: c.primary,
      shape: const RoundedRectangleBorder(),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: c.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(PaRadii.xl),
      ),
    ),
    extensions: [pa],
  );
}
