import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/pa_theme.dart';
import '../tokens/colors.dart';
import '../tokens/durations.dart';
import '../tokens/radii.dart';
import '../tokens/sizes.dart';
import '../tokens/spacing.dart';

/// Campo de texto com rótulo sempre visível acima, texto de apoio, estado de
/// erro (texto + ícone, não só cor) e foco com borda destacada.
///
/// Use [initialValue] (campo não controlado) ou [controller].
class PaTextField extends StatelessWidget {
  const PaTextField({
    super.key,
    required this.label,
    this.initialValue,
    this.controller,
    this.onChanged,
    this.hint,
    this.helper,
    this.errorText,
    this.isRequired = false,
    this.enabled = true,
    this.minLines,
    this.maxLines = 1,
    this.maxLength,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.suffixText,
    this.counterText,
    this.obscureText = false,
    this.suffixIcon,
    this.onSubmitted,
    this.autofillHints,
    this.focusNode,
  });

  final String label;
  final String? initialValue;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final String? hint;
  final String? helper;
  final String? errorText;
  final bool isRequired;
  final bool enabled;
  final int? minLines;
  final int? maxLines;
  final int? maxLength;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final List<TextInputFormatter>? inputFormatters;
  final String? suffixText;

  /// Texto de apoio à direita (ex.: contador de caracteres).
  final String? counterText;

  /// Esconde o texto (senha). Use `PaPasswordField` para ter o botão de mostrar.
  final bool obscureText;

  /// Controle no fim do campo (ex.: botão de mostrar a senha).
  final Widget? suffixIcon;
  final ValueChanged<String>? onSubmitted;
  final Iterable<String>? autofillHints;

  /// Permite levar o foco ao campo (ex.: o primeiro campo com erro).
  final FocusNode? focusNode;

  OutlineInputBorder _border(Color color, double width) => OutlineInputBorder(
    borderRadius: PaRadii.mdAll,
    borderSide: BorderSide(color: color, width: width),
  );

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    final c = pa.colors;
    final hasError = errorText != null && errorText!.isNotEmpty;
    final labelText = isRequired ? '$label (obrigatório)' : label;

    return Column(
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
                    style: TextStyle(color: c.accentText),
                  ),
              ],
            ),
            style: pa.text.labelSmall.copyWith(fontSize: 14),
          ),
        ),
        const SizedBox(height: PaSpace.sm - 2),
        Semantics(
          container: true,
          label: labelText,
          child: TextFormField(
            controller: controller,
            focusNode: focusNode,
            initialValue: controller == null ? initialValue : null,
            onChanged: onChanged,
            enabled: enabled,
            minLines: minLines,
            maxLines: maxLines,
            maxLength: maxLength,
            keyboardType: keyboardType,
            textInputAction: textInputAction,
            inputFormatters: inputFormatters,
            obscureText: obscureText,
            onFieldSubmitted: onSubmitted,
            autofillHints: autofillHints,
            style: pa.text.bodyLarge,
            cursorColor: c.primary,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: pa.text.bodyLarge.copyWith(color: c.muted),
              suffixText: suffixText,
              suffixIcon: suffixIcon,
              counterText: '',
              filled: true,
              fillColor: enabled ? c.surface : c.subtle,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: PaSpace.lg - 2,
                vertical: PaSpace.md + 1,
              ),
              constraints: const BoxConstraints(minHeight: PaSizes.control),
              enabledBorder: _border(
                hasError ? PaColors.danger : c.line,
                PaSizes.borderStrong,
              ),
              disabledBorder: _border(c.line, PaSizes.borderThin),
              focusedBorder: _border(
                hasError ? PaColors.danger : c.primary,
                PaSizes.focusRing - 0.5,
              ),
              border: _border(c.line, PaSizes.borderStrong),
            ),
          ),
        ),
        AnimatedSize(
          duration: PaDurations.fast,
          alignment: Alignment.topLeft,
          child: (hasError || helper != null || counterText != null)
              ? Padding(
                  padding: const EdgeInsets.only(top: PaSpace.xs + 2),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: hasError
                            ? Semantics(
                                liveRegion: true,
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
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
                              )
                            : Text(helper ?? '', style: pa.text.caption),
                      ),
                      if (counterText != null) ...[
                        const SizedBox(width: PaSpace.md),
                        Text(counterText!, style: pa.text.caption),
                      ],
                    ],
                  ),
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}
