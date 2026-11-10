import 'package:flutter/services.dart';

/// Telefone brasileiro com DDD: `(16) 3333-4444` (10 dígitos) ou
/// `(16) 99999-9999` (11 dígitos), formatado enquanto a pessoa digita.
String formatPhone(String digits) {
  final d = digits.replaceAll(RegExp(r'\D'), '');
  final only = d.length > 11 ? d.substring(0, 11) : d;
  if (only.isEmpty) return '';
  if (only.length <= 2) return '($only';
  final ddd = only.substring(0, 2);
  final rest = only.substring(2);
  if (rest.length <= 4) return '($ddd) $rest';
  // Com 11 dígitos o número tem 9 dígitos (5 + 4); com até 10, 8 dígitos (4 + 4).
  final split = only.length == 11 ? 5 : 4;
  return '($ddd) ${rest.substring(0, split)}-${rest.substring(split)}';
}

/// Máscara de telefone: só aceita números (até 11) e os formata.
class PhoneInputFormatter extends TextInputFormatter {
  const PhoneInputFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = formatPhone(newValue.text);
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

/// E-mail sem espaços e em minúsculas, para evitar erro de digitação (é assim
/// que o e-mail é guardado e comparado).
class EmailInputFormatter extends TextInputFormatter {
  const EmailInputFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text.replaceAll(RegExp(r'\s'), '').toLowerCase();
    if (text == newValue.text) return newValue;
    final offset = newValue.selection.baseOffset.clamp(0, text.length);
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: offset),
    );
  }
}
