import 'package:flutter/services.dart';

import '../../../shared/formatters.dart';

/// Máscara de valor em reais: cada dígito digitado entra pela direita
/// (`5` → `0,05`, `50` → `0,50`, `5000` → `50,00`). Aceita até 10 dígitos
/// (R$ 99.999.999,99).
class MoneyInputFormatter extends TextInputFormatter {
  const MoneyInputFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return const TextEditingValue();
    if (digits.length > 10) return oldValue;
    final text = formatCentsField(int.parse(digits));
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
