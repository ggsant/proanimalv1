import 'package:flutter/material.dart';

import '../theme/pa_theme.dart';
import '../tokens/colors.dart';
import '../tokens/radii.dart';
import '../tokens/sizes.dart';
import '../tokens/spacing.dart';
import 'pa_tappable.dart';

/// Caixa de marcação com rótulo (ex.: "Autorizo divulgar meu nome"). O estado
/// é lido por leitores de tela e aparece com ícone, não só com cor. Alvo ≥ 44 px.
class PaCheckboxField extends StatelessWidget {
  const PaCheckboxField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.autofocus = false,
  });

  final String label;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    final c = pa.colors;
    return Semantics(
      container: true,
      checked: value,
      inMutuallyExclusiveGroup: false,
      child: PaTappable(
        onPressed: onChanged == null ? null : () => onChanged!(!value),
        semanticLabel: label,
        borderRadius: PaRadii.smAll,
        autofocus: autofocus,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: PaSpace.sm),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: value ? c.primary : c.surface,
                  borderRadius: PaRadii.smAll,
                  border: Border.all(
                    color: value ? c.primary : PaColors.disabled,
                    width: PaSizes.borderStrong,
                  ),
                ),
                child: SizedBox(
                  width: PaSizes.iconMd,
                  height: PaSizes.iconMd,
                  child: value
                      ? Icon(
                          Icons.check,
                          size: PaSizes.iconSm,
                          color: c.onPrimary,
                        )
                      : null,
                ),
              ),
              const SizedBox(width: PaSpace.md),
              Expanded(child: Text(label, style: pa.text.body)),
            ],
          ),
        ),
      ),
    );
  }
}
