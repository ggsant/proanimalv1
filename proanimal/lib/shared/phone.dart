/// Só os dígitos do telefone.
String normalizePhone(String value) => value.replaceAll(RegExp(r'\D'), '');

/// Telefone brasileiro com DDD: 10 ou 11 dígitos.
bool isValidPhone(String value) {
  final digits = normalizePhone(value);
  return digits.length == 10 || digits.length == 11;
}
