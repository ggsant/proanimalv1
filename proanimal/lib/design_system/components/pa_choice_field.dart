import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../theme/pa_theme.dart';
import '../tokens/colors.dart';
import '../tokens/durations.dart';
import '../tokens/radii.dart';
import '../tokens/sizes.dart';
import '../tokens/spacing.dart';
import 'pa_tappable.dart';

part 'pa_choice_field.freezed.dart';

/// Opção de um [PaChoiceField].
@freezed
abstract class PaChoiceOption<T> with _$PaChoiceOption<T> {
  const factory PaChoiceOption({required T value, required String label}) =
      _PaChoiceOption<T>;
}

/// Opção em formato de chip. Selecionada = fundo da cor principal e ícone de
/// marcação (não depende só da cor). Alvo mínimo de 44 px.
class PaChoiceChip extends StatelessWidget {
  const PaChoiceChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final bool selected;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    final c = pa.colors;
    final fg = selected ? c.onPrimary : c.ink;
    return PaTappable(
      onPressed: onPressed,
      selected: selected,
      semanticLabel: label,
      borderRadius: PaRadii.pillAll,
      hoverColor: selected ? c.primary.withValues(alpha: 0.85) : c.subtle,
      focusRingColor: c.accentText,
      child: AnimatedContainer(
        duration: PaDurations.fast,
        padding: const EdgeInsets.symmetric(horizontal: PaSpace.lg + 2),
        constraints: const BoxConstraints(minHeight: PaSizes.minTouch),
        decoration: BoxDecoration(
          color: selected ? c.primary : c.surface,
          borderRadius: PaRadii.pillAll,
          border: Border.all(
            color: selected ? c.primary : PaColors.disabled,
            width: PaSizes.borderStrong,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (selected) ...[
              Icon(Icons.check, size: PaSizes.iconSm, color: fg),
              const SizedBox(width: PaSpace.xs + 2),
            ],
            // Flexible: um rótulo longo quebra em duas linhas em vez de estourar.
            Flexible(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: pa.text.labelSmall.copyWith(color: fg, fontSize: 14.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Escolha de um valor entre poucas opções, com rótulo visível. Tocar na
/// opção selecionada a desmarca quando [allowClear] é verdadeiro.
class PaChoiceField<T> extends StatelessWidget {
  const PaChoiceField({
    super.key,
    required this.label,
    required this.options,
    required this.value,
    required this.onChanged,
    this.errorText,
    this.isRequired = false,
    this.allowClear = true,
  });

  final String label;
  final List<PaChoiceOption<T>> options;
  final T? value;
  final ValueChanged<T?> onChanged;
  final String? errorText;
  final bool isRequired;
  final bool allowClear;

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    final hasError = errorText != null && errorText!.isNotEmpty;
    return Semantics(
      container: true,
      label: isRequired ? '$label (obrigatório)' : label,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(
            child: Text.rich(
              TextSpan(
                text: label,
                children: [
                  if (isRequired)
                    TextSpan(
                      text: ' *',
                      style: TextStyle(color: pa.colors.accentText),
                    ),
                ],
              ),
              style: pa.text.labelSmall.copyWith(fontSize: 14),
            ),
          ),
          const SizedBox(height: PaSpace.sm - 2),
          Wrap(
            spacing: PaSpace.sm,
            runSpacing: PaSpace.sm,
            children: [
              for (final option in options)
                PaChoiceChip(
                  label: option.label,
                  selected: option.value == value,
                  onPressed: () {
                    if (option.value == value) {
                      if (allowClear) onChanged(null);
                    } else {
                      onChanged(option.value);
                    }
                  },
                ),
            ],
          ),
          if (hasError)
            Padding(
              padding: const EdgeInsets.only(top: PaSpace.xs + 2),
              child: Semantics(
                liveRegion: true,
                child: Row(
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: PaSizes.iconSm,
                      color: PaColors.danger,
                    ),
                    const SizedBox(width: PaSpace.xs + 2),
                    Expanded(
                      child: Text(
                        errorText!,
                        style: pa.text.labelSmall.copyWith(
                          color: PaColors.danger,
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
