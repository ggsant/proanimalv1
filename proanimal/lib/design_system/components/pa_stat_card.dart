import 'package:flutter/material.dart';

import '../theme/pa_theme.dart';
import '../tokens/radii.dart';
import '../tokens/sizes.dart';
import '../tokens/spacing.dart';

/// Cartão-resumo: um rótulo pequeno e um valor grande (ex.: "A confirmar" e
/// "2"). Lido como uma frase só ("A confirmar: 2").
class PaStatCard extends StatelessWidget {
  const PaStatCard({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    return Semantics(
      container: true,
      label: '$label: $value',
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: pa.colors.surface,
          borderRadius: PaRadii.lgAll,
          border: Border.all(color: pa.colors.line, width: PaSizes.borderThin),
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
              Text(label, style: pa.text.caption),
              const SizedBox(height: PaSpace.xs),
              Text(value, style: pa.text.headline),
            ],
          ),
        ),
      ),
    );
  }
}
