import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:proanimal/features/adoptions/widgets/adoption_input_formatters.dart';

void main() {
  const phone = PhoneInputFormatter();
  const email = EmailInputFormatter();
  TextEditingValue typed(String text) => TextEditingValue(
    text: text,
    selection: TextSelection.collapsed(offset: text.length),
  );

  group('máscara de telefone', () {
    test('formata enquanto digita, com 10 e com 11 dígitos', () {
      expect(formatPhone(''), '');
      expect(formatPhone('1'), '(1');
      expect(formatPhone('16'), '(16');
      expect(formatPhone('163'), '(16) 3');
      expect(formatPhone('163333'), '(16) 3333');
      expect(formatPhone('1633334'), '(16) 3333-4');
      expect(formatPhone('1633334444'), '(16) 3333-4444');
      expect(formatPhone('16933334444'), '(16) 93333-4444');
    });

    test('ignora letras e símbolos e limita a 11 dígitos', () {
      expect(formatPhone('(16) 9a3333-4444 99'), '(16) 93333-4444');
      expect(formatPhone('+55'), '(55');
    });

    test(
      'o formatador mantém o cursor no fim e aceita colar um número pronto',
      () {
        final result = phone.formatEditUpdate(
          TextEditingValue.empty,
          typed('16933334444'),
        );
        expect(result.text, '(16) 93333-4444');
        expect(result.selection.baseOffset, result.text.length);
      },
    );

    test(
      'apagar o último dígito remove só ele, sem deixar separador sobrando',
      () {
        var value = typed('(16) 93333-4444');
        for (final expected in [
          '(16) 9333-3444',
          '(16) 9333-344',
          '(16) 9333-34',
          '(16) 9333-3',
          '(16) 9333',
          '(16) 933',
          '(16) 93',
          '(16) 9',
          '(16',
          '(1',
          '',
        ]) {
          final shorter = typed(value.text.substring(0, value.text.length - 1));
          value = phone.formatEditUpdate(value, shorter);
          // Se sobrou um separador no fim, apagar mais um caractere equivale a
          // apagar o dígito anterior (o formatador não deixa separador solto).
          expect(value.text, expected);
        }
      },
    );

    test('o número formatado continua válido para o formulário', () {
      expect(
        formatPhone('16933334444').replaceAll(RegExp(r'\D'), ''),
        '16933334444',
      );
    });
  });

  group('formatação do e-mail', () {
    test('tira espaços e põe em minúsculas', () {
      final result = email.formatEditUpdate(
        TextEditingValue.empty,
        typed(' Ana.Teste@exemplo.test '),
      );
      expect(result.text, 'ana.teste@exemplo.test');
    });

    test('não mexe no que já está certo', () {
      final value = typed('ana@exemplo.test');
      expect(identical(email.formatEditUpdate(value, value), value), isTrue);
    });
  });
}
