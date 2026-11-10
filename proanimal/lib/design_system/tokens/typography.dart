import 'package:flutter/painting.dart';

import 'colors.dart';

/// Escala de textos. Títulos usam a fonte de títulos da marca; o restante, a
/// fonte de textos. As fontes são variáveis: o peso é aplicado também por
/// [FontVariation] para valer em qualquer renderizador.
class PaTextStyles {
  PaTextStyles({
    required String headingFamily,
    required String bodyFamily,
    required PaColors colors,
  }) : displayLarge = _style(headingFamily, 38, 700, 1.1, colors.primary),
       displaySmall = _style(headingFamily, 28, 700, 1.15, colors.primary),
       headline = _style(headingFamily, 24, 700, 1.2, colors.primary),
       title = _style(headingFamily, 20, 700, 1.25, colors.ink),
       subtitle = _style(headingFamily, 17, 700, 1.3, colors.ink),
       bodyLarge = _style(bodyFamily, 16, 400, 1.5, colors.ink),
       body = _style(bodyFamily, 15, 400, 1.5, colors.ink),
       bodySmall = _style(bodyFamily, 14, 400, 1.45, colors.muted),
       label = _style(bodyFamily, 15, 600, 1.3, colors.ink),
       labelSmall = _style(bodyFamily, 13.5, 600, 1.3, colors.ink),
       caption = _style(bodyFamily, 13, 500, 1.4, colors.muted);

  final TextStyle displayLarge;
  final TextStyle displaySmall;
  final TextStyle headline;
  final TextStyle title;
  final TextStyle subtitle;
  final TextStyle bodyLarge;
  final TextStyle body;
  final TextStyle bodySmall;
  final TextStyle label;
  final TextStyle labelSmall;
  final TextStyle caption;

  static TextStyle _style(
    String family,
    double size,
    int weight,
    double height,
    Color color,
  ) => TextStyle(
    fontFamily: family,
    fontSize: size,
    fontWeight: FontWeight.values[(weight ~/ 100) - 1],
    fontVariations: [FontVariation('wght', weight.toDouble())],
    height: height,
    color: color,
  );
}
