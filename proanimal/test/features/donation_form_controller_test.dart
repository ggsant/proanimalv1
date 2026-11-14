import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:proanimal/features/donations/models/donation_status.dart';
import 'package:proanimal/features/donations/models/donation_type.dart';
import 'package:proanimal/features/donations/state/donation_form_controller.dart';
import 'package:proanimal/shared/app_clock.dart';

import 'package:proanimal/features/finance/state/receipt_processor.dart';

import '../support/donation_fakes.dart';
import '../support/fakes.dart';
import '../support/finance_fakes.dart';

void main() {
  var now = DateTime(2026, 11, 10, 12);
  late InMemoryDonationRepository repo;
  final clock = AppClock(() => now);

  const payments = ['Pix', 'Transferência', 'Boleto'];
  const deliveries = ['Entrega no abrigo', 'Retirada pela equipe'];
  const items = ['Ração para filhotes', 'Areia sanitária'];

  setUp(() {
    now = DateTime(2026, 11, 10, 12);
    repo = InMemoryDonationRepository(clock: () => now);
  });

  DonationFormController publicForm({
    DonationType type = DonationType.money,
    String? item,
    int? amount,
    bool receipt = true,
  }) => DonationFormController(
    repo,
    receiptPicker: FakeReceiptPicker(fakeReceiptFile('comprovante.pdf')),
    receiptProcessor: ReceiptProcessor(FakePhotoCompressor()),
    origin: DonationOrigin.public,
    type: type,
    paymentMethods: payments,
    deliveryOptions: deliveries,
    itemOptions: items,
    initialItem: item,
    initialAmountCents: amount,
    clock: clock,
  )..receipt = type == DonationType.money && receipt ? fakeReceipt() : null;

  DonationFormController manualForm({DonationType type = DonationType.money}) =>
      DonationFormController(
        repo,
        receiptPicker: FakeReceiptPicker(fakeReceiptFile('comprovante.pdf')),
        receiptProcessor: ReceiptProcessor(FakePhotoCompressor()),
        origin: DonationOrigin.manual,
        type: type,
        paymentMethods: payments,
        deliveryOptions: deliveries,
        clock: clock,
      )..receipt = type == DonationType.money ? fakeReceipt() : null;

  /// Passa do tempo mínimo de preenchimento.
  void waitOneMinute() => now = now.add(const Duration(minutes: 1));

  group('aviso público de Pix', () {
    test(
      'CA-03: grava pendente, financeira, forma Pix e a autorização',
      () async {
        final c = publicForm(amount: 5000)
          ..setName('  Doador Teste ')
          ..setPhone('(16) 90000-0000')
          ..setShowName(true);
        waitOneMinute();
        expect(await c.submit(), isNull);
        expect(c.isSent, isTrue);
        final d = repo.submitted.single;
        expect(d.type, DonationType.money);
        expect(d.origin, DonationOrigin.public);
        expect(d.status, DonationStatus.pending);
        expect(d.method, 'Pix');
        expect(d.amountCents, 5000);
        expect(d.donorName, 'Doador Teste');
        expect(d.phone, '16900000000');
        expect(d.showName, isTrue);
        expect(d.itemName, isNull);
        expect(d.donatedAt, isNull); // vem do servidor
      },
    );

    test(
      'CA-04: valor, nome e telefone inválidos não gravam e apontam o primeiro',
      () async {
        final c = publicForm();
        waitOneMinute();
        expect(await c.submit(), DonationField.amount);
        expect(c.errorFor(DonationField.amount), isNotNull);
        expect(repo.submitCalls, 0);

        c.setAmountCents(0);
        expect(await c.submit(), DonationField.amount);
        c.setAmountCents(5000);
        c.setName('A');
        expect(await c.submit(), DonationField.name);
        c.setName('Ana Teste');
        c.setPhone('123456789'); // 9 dígitos
        expect(await c.submit(), DonationField.phone);
        expect(c.errorFor(DonationField.phone), contains('DDD'));
        c.setPhone('1634567890'); // 10 dígitos
        expect(await c.submit(), isNull);
        expect(repo.submitCalls, 1);
      },
    );

    test(
      'valores nos limites: R\$ 1,00 e R\$ 100.000,00 passam; fora deles não',
      () async {
        for (final (cents, ok) in [
          (99, false),
          (100, true),
          (10000000, true),
          (10000001, false),
        ]) {
          final c = publicForm(amount: cents)
            ..setName('Ana Teste')
            ..setPhone('16900000000');
          waitOneMinute();
          final invalid = await c.submit();
          expect(invalid == null, ok, reason: '$cents centavos');
        }
      },
    );

    test('CA-08: toque duplo grava uma só; falha mantém os dados', () async {
      final c = publicForm(amount: 5000)
        ..setName('Ana Teste')
        ..setPhone('16900000000');
      waitOneMinute();
      repo.failNextSubmit = true;
      expect(await c.submit(), isNull);
      expect(c.isSent, isFalse);
      expect(c.submitError, DonationTexts.unavailable);
      expect(c.name, 'Ana Teste');
      expect(c.amountCents, 5000);

      // Tenta de novo (sai o aviso) e dá dois toques seguidos: grava só uma.
      final gate = repo.submitGate = Completer<void>();
      final first = c.submit();
      final second = c.submit();
      gate.complete();
      await Future.wait([first, second]);
      expect(c.isSent, isTrue);
      expect(repo.submitCalls, 2); // a que falhou e a que gravou
      expect(repo.all, hasLength(1));
    });

    test('recusa das regras mostra a mensagem e mantém os dados', () async {
      final c = publicForm(amount: 5000)
        ..setName('Ana Teste')
        ..setPhone('16900000000');
      waitOneMinute();
      repo.rejectNextSubmit = true;
      await c.submit();
      expect(c.submitError, DonationTexts.notAccepted);
      expect(c.isSent, isFalse);
    });

    test(
      'CA-09: campo-isca e preenchimento rápido fingem sucesso sem gravar',
      () async {
        final fast = publicForm(amount: 5000)
          ..setName('Ana Teste')
          ..setPhone('16900000000');
        expect(await fast.submit(), isNull); // 0 s depois de abrir
        expect(fast.isSent, isTrue);

        final bot = publicForm(amount: 5000)
          ..setName('Ana Teste')
          ..setPhone('16900000000')
          ..setWebsite('http://spam.example');
        waitOneMinute();
        await bot.submit();
        expect(bot.isSent, isTrue);
        expect(repo.submitCalls, 0);
      },
    );
  });

  group('aviso público de materiais', () {
    test('CA-06: item pré-escolhido, quantidade e forma de entrega', () async {
      final c =
          publicForm(type: DonationType.materials, item: 'Areia sanitária')
            ..setQuantity('3 caixas')
            ..setName('Ana Teste')
            ..setPhone('16900000000')
            ..setMethod('Retirada pela equipe');
      waitOneMinute();
      expect(await c.submit(), isNull);
      final d = repo.submitted.single;
      expect(d.type, DonationType.materials);
      expect(d.itemName, 'Areia sanitária');
      expect(d.quantity, '3 caixas');
      expect(d.method, 'Retirada pela equipe');
      expect(d.amountCents, isNull);
      expect(d.status, DonationStatus.pending);
    });

    test(
      'CA-06: quantidade vazia ou com 201 caracteres não grava; 200 passa',
      () async {
        DonationFormController filled(String quantity) =>
            publicForm(type: DonationType.materials, item: 'Areia sanitária')
              ..setQuantity(quantity)
              ..setName('Ana Teste')
              ..setPhone('16900000000')
              ..setMethod('Entrega no abrigo');
        waitOneMinute();
        expect(await filled('').submit(), DonationField.quantity);
        expect(await filled('q' * 201).submit(), DonationField.quantity);
        expect(await filled('q' * 200).submit(), isNull);
      },
    );

    test(
      'CA-07: só aceita itens da lista e exige a forma de entrega',
      () async {
        final c = publicForm(type: DonationType.materials)
          ..setQuantity('3 caixas')
          ..setName('Ana Teste')
          ..setPhone('16900000000');
        waitOneMinute();
        expect(await c.submit(), DonationField.item);
        c.setItem('Item inventado');
        expect(await c.submit(), DonationField.item);
        expect(c.errorFor(DonationField.item), contains('lista'));
        c.setItem('Areia sanitária');
        expect(await c.submit(), DonationField.method);
        expect(repo.submitCalls, 0);
      },
    );

    test('o público não vê os campos de data, mensagem nem situação', () {
      expect(publicForm().fields, [
        DonationField.amount,
        DonationField.receipt,
        DonationField.name,
        DonationField.phone,
      ]);
    });
  });

  group('CA-20: registro manual', () {
    test(
      'situação padrão Confirmada; data de hoje; telefone opcional',
      () async {
        final c = manualForm()
          ..setAmountCents(12000)
          ..setName('Doador Teste')
          ..setMethod('Transferência');
        expect(c.status, DonationStatus.confirmed);
        expect(await c.submit(), isNull);
        final d = repo.submitted.single;
        expect(d.origin, DonationOrigin.manual);
        expect(d.status, DonationStatus.confirmed);
        expect(d.phone, '');
        expect(d.donatedAt, DateTime(2026, 11, 10));
        expect(d.method, 'Transferência');
        expect(repo.all.single.confirmedAt, isNotNull);
      },
    );

    test('situação, data, item livre e mensagem à escolha', () async {
      final c = manualForm(type: DonationType.materials)
        ..setItem('Cobertores')
        ..setQuantity('8 unidades')
        ..setName('Doador Teste')
        ..setPhone('16900000000')
        ..setMethod('Entrega no abrigo')
        ..setDate(DateTime(2026, 11, 1))
        ..setMessage('  Entregue pela equipe  ')
        ..setStatus(DonationStatus.pending);
      expect(await c.submit(), isNull);
      final d = repo.submitted.single;
      expect(d.itemName, 'Cobertores');
      expect(d.donatedAt, DateTime(2026, 11, 1));
      expect(d.message, 'Entregue pela equipe');
      expect(d.status, DonationStatus.pending);
    });

    test(
      'obrigatórios: valor, nome e forma; telefone inválido ainda recusa',
      () async {
        final c = manualForm();
        expect(await c.submit(), DonationField.amount);
        c.setAmountCents(1000);
        expect(await c.submit(), DonationField.name);
        c.setName('Doador Teste');
        expect(await c.submit(), DonationField.method);
        c.setMethod('Pix');
        c.setPhone('123');
        expect(await c.submit(), DonationField.phone);
        c.setPhone('');
        expect(await c.submit(), isNull);
      },
    );

    test('mudar o tipo limpa a forma e troca os campos', () {
      final c = manualForm()..setMethod('Pix');
      c.setType(DonationType.materials);
      expect(c.method, '');
      expect(c.methods, deliveries);
      expect(c.fields, contains(DonationField.item));
      expect(c.fields, isNot(contains(DonationField.amount)));
    });

    test('data futura e mensagem longa são recusadas', () async {
      final c = manualForm()
        ..setAmountCents(1000)
        ..setName('Doador Teste')
        ..setMethod('Pix')
        ..setDate(DateTime(2026, 12, 1));
      expect(await c.submit(), DonationField.date);
      c.setDate(DateTime(2026, 11, 10));
      c.setMessage('m' * 501);
      expect(await c.submit(), DonationField.message);
    });
  });

  group('comprovante (CA-17, CA-18, CA-36)', () {
    test(
      'CA-17: sem comprovante o aviso não é enviado e o erro aponta o campo',
      () async {
        final c = publicForm(amount: 5000, receipt: false)
          ..setName('Ana Teste')
          ..setPhone('16900000000');
        waitOneMinute();
        expect(await c.submit(), DonationField.receipt);
        expect(c.errorFor(DonationField.receipt), DonationTexts.receiptMissing);
        expect(repo.submitCalls, 0);
      },
    );

    test('CA-17: o comprovante escolhido segue no aviso', () async {
      final c = publicForm(amount: 5000, receipt: false)
        ..setName('Ana Teste')
        ..setPhone('16900000000');
      await c.pickReceipt();
      expect(c.receipt?.name, 'comprovante.pdf');
      waitOneMinute();
      expect(await c.submit(), isNull);
      expect(repo.submitted.single.receipt?.name, 'comprovante.pdf');
    });

    test(
      'CA-18: arquivo recusado mostra o erro na hora e não vira comprovante',
      () async {
        final c = DonationFormController(
          repo,
          receiptPicker: FakeReceiptPicker(fakeReceiptFile('nota.docx')),
          receiptProcessor: ReceiptProcessor(FakePhotoCompressor()),
          origin: DonationOrigin.public,
          clock: clock,
        );
        await c.pickReceipt();
        expect(c.receipt, isNull);
        expect(
          c.errorFor(DonationField.receipt),
          contains('formato não aceito'),
        );
      },
    );

    test('remover o comprovante volta ao erro de campo obrigatório', () async {
      final c = publicForm(amount: 5000)..removeReceipt();
      expect(c.receipt, isNull);
    });

    test(
      'CA-36: registro manual financeiro exige comprovante; materiais não',
      () async {
        final money = manualForm()
          ..removeReceipt()
          ..setAmountCents(5000)
          ..setName('Doador Manual')
          ..setMethod('Pix');
        expect(await money.submit(), DonationField.receipt);
        expect(repo.submitCalls, 0);

        final materials = manualForm(type: DonationType.materials)
          ..setItem('Cobertores')
          ..setQuantity('8 unidades')
          ..setName('Doador Manual')
          ..setMethod('Entrega no abrigo');
        expect(materials.fields, isNot(contains(DonationField.receipt)));
        expect(await materials.submit(), isNull);
        expect(repo.submitted.single.receipt, isNull);
      },
    );
  });
}
