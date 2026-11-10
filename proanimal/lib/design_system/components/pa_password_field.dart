import 'package:flutter/material.dart';

import 'pa_icon_button.dart';
import 'pa_text_field.dart';

/// Campo de senha com botão para mostrar ou ocultar o que foi digitado.
class PaPasswordField extends StatefulWidget {
  const PaPasswordField({
    super.key,
    required this.label,
    this.onChanged,
    this.onSubmitted,
    this.errorText,
    this.enabled = true,
    this.textInputAction,
  });

  final String label;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final String? errorText;
  final bool enabled;
  final TextInputAction? textInputAction;

  @override
  State<PaPasswordField> createState() => _PaPasswordFieldState();
}

class _PaPasswordFieldState extends State<PaPasswordField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) {
    return PaTextField(
      label: widget.label,
      obscureText: _hidden,
      enabled: widget.enabled,
      errorText: widget.errorText,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      textInputAction: widget.textInputAction,
      autofillHints: const [AutofillHints.password],
      suffixIcon: PaIconButton(
        icon: _hidden
            ? Icons.visibility_outlined
            : Icons.visibility_off_outlined,
        tooltip: _hidden ? 'Mostrar senha' : 'Ocultar senha',
        onPressed: widget.enabled
            ? () => setState(() => _hidden = !_hidden)
            : null,
      ),
    );
  }
}
