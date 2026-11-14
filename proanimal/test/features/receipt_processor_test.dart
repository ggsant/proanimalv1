import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:proanimal/features/finance/models/receipt_rules.dart';
import 'package:proanimal/features/finance/state/receipt_picker.dart';
import 'package:proanimal/features/finance/state/receipt_processor.dart';

import '../support/fakes.dart';

PickedReceiptFile file(String name, Uint8List bytes, {int? size}) =>
    PickedReceiptFile(
      name: name,
      sizeInBytes: size ?? bytes.length,
      readBytes: () async => bytes,
    );

Uint8List pdf([int length = 100]) {
  final bytes = Uint8List(length);
  bytes.setAll(0, [0x25, 0x50, 0x44, 0x46]); // %PDF
  return bytes;
}

void main() {
  group('ReceiptRules (RF-08)', () {
    test(
      'reconhece PDF e imagens pela extensão, sem diferenciar maiúsculas',
      () {
        expect(ReceiptRules.contentTypeFor('a.PDF'), 'application/pdf');
        expect(ReceiptRules.contentTypeFor('a.jpeg'), 'image/jpeg');
        expect(ReceiptRules.contentTypeFor('a.png'), 'image/png');
        expect(ReceiptRules.contentTypeFor('a.webp'), 'image/webp');
        expect(ReceiptRules.contentTypeFor('a.docx'), isNull);
        expect(ReceiptRules.contentTypeFor('semextensao'), isNull);
      },
    );

    test('recusa formato, PDF acima de 700 KB e imagem acima de 10 MB', () {
      expect(
        ReceiptRules.check(fileName: 'a.docx', sizeInBytes: 10),
        contains('formato não aceito'),
      );
      expect(
        ReceiptRules.check(fileName: 'a.pdf', sizeInBytes: 700001),
        contains('700 KB'),
      );
      expect(
        ReceiptRules.check(fileName: 'a.pdf', sizeInBytes: 700000),
        isNull,
      );
      expect(
        ReceiptRules.check(
          fileName: 'a.png',
          sizeInBytes: 10 * 1024 * 1024 + 1,
        ),
        contains('10 MB'),
      );
      expect(
        ReceiptRules.check(fileName: 'a.png', sizeInBytes: 5000000),
        isNull,
      );
    });
  });

  group('ReceiptProcessor (CA-10, CA-17, CA-18)', () {
    final compressor = FakePhotoCompressor();
    final processor = ReceiptProcessor(compressor);

    test('PDF válido segue como veio', () async {
      final receipt = await processor.process(file('nota.pdf', pdf()));
      expect(receipt.name, 'nota.pdf');
      expect(receipt.contentType, 'application/pdf');
      expect(receipt.bytes.length, 100);
    });

    test('PDF que não é PDF é recusado', () async {
      expect(
        () => processor.process(file('nota.pdf', Uint8List(50))),
        throwsA(
          isA<ReceiptException>().having(
            (e) => e.message,
            'message',
            contains('não parece um PDF'),
          ),
        ),
      );
    });

    test('PDF acima de 700 KB é recusado com sugestão de foto', () async {
      expect(
        () => processor.process(file('grande.pdf', pdf(10), size: 700001)),
        throwsA(
          isA<ReceiptException>().having(
            (e) => e.message,
            'message',
            contains('foto do comprovante'),
          ),
        ),
      );
    });

    test('formato não aceito é recusado sem ler o arquivo', () async {
      var read = false;
      final f = PickedReceiptFile(
        name: 'nota.docx',
        sizeInBytes: 10,
        readBytes: () async {
          read = true;
          return Uint8List(1);
        },
      );
      await expectLater(processor.process(f), throwsA(isA<ReceiptException>()));
      expect(read, isFalse);
    });

    test('imagem é reduzida (JPEG) e o nome ganha .jpg', () async {
      final before = compressor.calls;
      final receipt = await processor.process(
        file('foto.PNG', Uint8List.fromList([1, 2, 3])),
      );
      expect(compressor.calls, before + 1);
      expect(receipt.contentType, 'image/jpeg');
      expect(receipt.name, 'foto.jpg');
    });

    test('falha ao reduzir a imagem vira mensagem para a tela', () async {
      final failing = ReceiptProcessor(FakePhotoCompressor(fail: true));
      await expectLater(
        failing.process(file('foto.png', Uint8List(5))),
        throwsA(isA<ReceiptException>()),
      );
    });

    test(
      'nome comprido é limitado a 120 caracteres, mantendo a extensão',
      () async {
        final longName = '${'a' * 200}.pdf';
        final receipt = await processor.process(file(longName, pdf()));
        expect(receipt.name.length, 120);
        expect(receipt.name.endsWith('.pdf'), isTrue);
      },
    );
  });
}
