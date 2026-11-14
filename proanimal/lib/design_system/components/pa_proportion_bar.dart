import 'package:flutter/material.dart';

import '../theme/pa_theme.dart';
import '../tokens/colors.dart';
import '../tokens/radii.dart';
import '../tokens/spacing.dart';

/// Cor da barra de proporção.
enum PaBarTone { positive, negative }

/// Linha com rótulo, valor em texto e uma barra proporcional (ex.: "Eventos",
/// "R$ 1.250 · 77%"). O valor está sempre em texto: a barra só reforça.
class PaProportionBar extends StatelessWidget {
  const PaProportionBar({
    super.key,
    required this.label,
    required this.valueText,
    required this.fraction,
    this.tone = PaBarTone.positive,
  });

  final String label;
  final String valueText;

  /// De 0 a 1.
  final double fraction;
  final PaBarTone tone;

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    final color = tone == PaBarTone.positive
        ? PaColors.success
        : PaColors.danger;
    return Semantics(
      container: true,
      label: '$label: $valueText',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(label, style: pa.text.label)),
              const SizedBox(width: PaSpace.md),
              Text(valueText, style: pa.text.bodySmall),
            ],
          ),
          const SizedBox(height: PaSpace.xs + 2),
          ClipRRect(
            borderRadius: PaRadii.pillAll,
            child: SizedBox(
              height: 10,
              child: Stack(
                children: [
                  Positioned.fill(child: ColoredBox(color: pa.colors.line)),
                  Positioned.fill(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: FractionallySizedBox(
                        widthFactor: fraction.clamp(0.0, 1.0),
                        heightFactor: 1,
                        child: ColoredBox(color: color),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
