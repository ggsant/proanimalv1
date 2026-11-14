import 'package:flutter_test/flutter_test.dart';
import 'package:proanimal/shared/formatters.dart';

void main() {
  test('formatBrl usa vírgula nos centavos e ponto nos milhares', () {
    expect(formatBrl(0), 'R\$ 0,00');
    expect(formatBrl(5), 'R\$ 0,05');
    expect(formatBrl(15000), 'R\$ 150,00');
    expect(formatBrl(123456), 'R\$ 1.234,56');
    expect(formatBrl(10000000), 'R\$ 100.000,00');
  });

  test('parseCents e formatCentsField (máscara do campo de valor)', () {
    expect(parseCents(''), isNull);
    expect(parseCents('abc'), isNull);
    expect(parseCents('1.234,56'), 123456);
    expect(formatCentsField(null), '');
    expect(formatCentsField(5), '0,05');
    expect(formatCentsField(123456), '1.234,56');
  });

  test('formatShortDate: ano só quando difere do corrente', () {
    final now = DateTime(2026, 11, 10);
    expect(formatShortDate(DateTime(2026, 11, 10), now: now), '10 de nov');
    expect(formatShortDate(DateTime(2026, 10, 27), now: now), '27 de out');
    expect(
      formatShortDate(DateTime(2025, 12, 1), now: now),
      '1 de dez de 2025',
    );
    expect(formatFullDate(DateTime(2026, 11, 1)), '01/11/2026');
  });

  test('foldText ignora maiúsculas e acentos', () {
    expect(foldText('Ração Çá Ñ'), 'racao ca n');
    expect(foldText('ANÔNIMO'), 'anonimo');
  });
}
