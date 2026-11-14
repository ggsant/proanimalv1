// Formatadores de valores e datas em português do Brasil, sem biblioteca de
// internacionalização.

/// Centavos como "R$ 1.234,56".
String formatBrl(int cents) {
  final negative = cents < 0;
  final abs = cents.abs();
  final reais = (abs ~/ 100).toString();
  final grouped = reais.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => '.',
  );
  final centsText = (abs % 100).toString().padLeft(2, '0');
  return '${negative ? '-' : ''}R\$ $grouped,$centsText';
}

/// Só os dígitos de [text] como centavos ("1.234,56" → 123456). Texto sem
/// dígitos dá `null`.
int? parseCents(String text) {
  final digits = text.replaceAll(RegExp(r'\D'), '');
  if (digits.isEmpty) return null;
  return int.tryParse(digits);
}

/// Centavos como o campo de valor mostra: "1.234,56" (sem o "R$").
String formatCentsField(int? cents) {
  if (cents == null) return '';
  return formatBrl(cents).replaceFirst('R\$ ', '');
}

const List<String> _months = [
  'jan',
  'fev',
  'mar',
  'abr',
  'mai',
  'jun',
  'jul',
  'ago',
  'set',
  'out',
  'nov',
  'dez',
];

/// Data curta: "10 de nov"; com o ano ("10 de nov de 2025") quando não for o
/// ano de [now].
String formatShortDate(DateTime date, {required DateTime now}) {
  final base = '${date.day} de ${_months[date.month - 1]}';
  return date.year == now.year ? base : '$base de ${date.year}';
}

/// Data por extenso curta, sempre com o ano: "09 de nov de 2026".
String formatLongDate(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')} de ${_months[date.month - 1]} '
    'de ${date.year}';

/// Data completa "10/11/2026".
String formatFullDate(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}/'
    '${date.month.toString().padLeft(2, '0')}/${date.year}';

/// Ignora maiúsculas e acentos (para busca).
String foldText(String text) {
  const from = 'áàâãäéèêëíìîïóòôõöúùûüçñ';
  const to = 'aaaaaeeeeiiiiooooouuuucn';
  final lower = text.toLowerCase();
  final buffer = StringBuffer();
  for (final rune in lower.runes) {
    final ch = String.fromCharCode(rune);
    final i = from.indexOf(ch);
    buffer.write(i >= 0 ? to[i] : ch);
  }
  return buffer.toString();
}
