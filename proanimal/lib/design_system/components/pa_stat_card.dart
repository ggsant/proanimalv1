import 'package:flutter/material.dart';

import '../theme/pa_theme.dart';
import '../tokens/colors.dart';
import '../tokens/radii.dart';
import '../tokens/sizes.dart';
import '../tokens/spacing.dart';

/// Cor do cartão-resumo: neutra, verde (entrada) ou vermelha (saída). O
/// significado continua no rótulo; a cor só reforça.
enum PaStatTone { neutral, positive, negative }

/// Cartão-resumo: um rótulo pequeno e um valor grande (ex.: "A confirmar" e
/// "2"). Lido como uma frase só ("A confirmar: 2").
class PaStatCard extends StatelessWidget {
  const PaStatCard({
    super.key,
    required this.label,
    required this.value,
    this.tone = PaStatTone.neutral,
  });

  final String label;
  final String value;
  final PaStatTone tone;

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    final (Color bg, Color fg, Color border) = switch (tone) {
      PaStatTone.neutral => (pa.colors.surface, pa.colors.ink, pa.colors.line),
      PaStatTone.positive => (
        PaColors.successSoft,
        PaColors.onSuccessSoft,
        PaColors.success,
      ),
      PaStatTone.negative => (
        PaColors.dangerSoft,
        PaColors.onDangerSoft,
        PaColors.dangerLine,
      ),
    };
    return Semantics(
      container: true,
      label: '$label: $value',
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: bg,
          borderRadius: PaRadii.lgAll,
          border: Border.all(color: border, width: PaSizes.borderThin),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: PaSpace.lg,
            vertical: PaSpace.md + 2,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label, style: pa.text.caption.copyWith(color: fg)),
              const SizedBox(height: PaSpace.xs),
              Text(value, style: pa.text.headline.copyWith(color: fg)),
            ],
          ),
        ),
      ),
    );
  }
}
