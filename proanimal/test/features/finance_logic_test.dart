import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:proanimal/features/donations/data/donation_mapper.dart';
import 'package:proanimal/features/donations/models/donation.dart';
import 'package:proanimal/features/donations/models/donation_status.dart';
import 'package:proanimal/features/donations/models/donation_type.dart';
import 'package:proanimal/features/finance/data/ledger_mapper.dart';
import 'package:proanimal/features/finance/models/ledger_entry.dart';
import 'package:proanimal/features/finance/models/ledger_type.dart';
import 'package:proanimal/features/finance/state/finance_controller.dart';
import 'package:proanimal/features/finance/state/public_ledger_controller.dart';
import 'package:proanimal/shared/app_clock.dart';

import '../support/finance_fakes.dart';
import '../support/finance_scenario.dart';

void main() {
  const server = 'SERVER_TIME';
  final clock = AppClock(() => financeToday);

  group('LedgerMapper (RF-07, RF-10, RF-12)', () {
    test('lançamento manual: campos, origem manual e comprovante', () {
      final data = LedgerMapper.toCreateData(
        NewLedgerEntry(
          type: LedgerType.expense,
          description: 'Ração do mês',
          amountCents: 8900,
          category: LedgerCategory.food,
          date: DateTime(2026, 11, 3),
          isPublic: true,
          receipt: fakeReceipt('nota.pdf'),
        ),
        serverTime: server,
      );
      expect(data['type'], 'expense');
      expect(data['category'], 'food');
      expect(data['source'], 'manual');
      expect(data['isPublic'], isTrue);
      expect(data['receiptName'], 'nota.pdf');
      expect(data['receiptType'], 'application/pdf');
      expect(data['createdAt'], server);
      expect(data['date'], isA<Timestamp>());
    });

    test(
      'edição de receita de doação só regrava categoria, público e comprovante',
      () {
        final current = fakeEntry(
          'd1',
          type: LedgerType.income,
          description: 'Doação anônima',
          source: LedgerSource.donation,
          date: DateTime(2026, 11, 9),
        );
        final data = LedgerMapper.toUpdateData(
          current,
          NewLedgerEntry(
            type: LedgerType.expense, // ignorado
            description: 'Outra coisa', // ignorada
            amountCents: 1, // ignorado
            category: LedgerCategory.other,
            date: DateTime(2020), // ignorada
            isPublic: false,
          ),
          serverTime: server,
        );
        expect(data.keys.toSet(), {'category', 'isPublic', 'updatedAt'});
      },
    );

    test(
      'edição manual regrava tudo e mantém o comprovante sem arquivo novo',
      () {
        final data = LedgerMapper.toUpdateData(
          fakeEntry('m1', date: DateTime(2026, 11, 3)),
          NewLedgerEntry(
            type: LedgerType.expense,
            description: 'Nova',
            amountCents: 100,
            category: LedgerCategory.vet,
            date: DateTime(2026, 11, 4),
            isPublic: true,
          ),
          serverTime: server,
        );
        expect(data.containsKey('description'), isTrue);
        expect(data.containsKey('amountCents'), isTrue);
        expect(data.containsKey('receiptName'), isFalse);
      },
    );

    test('receita de doação: nome só se o doador autorizou', () {
      expect(
        LedgerMapper.donationDescription(
          donorName: 'Ana Teste',
          showName: true,
        ),
        'Doação · Ana Teste',
      );
      expect(
        LedgerMapper.donationDescription(
          donorName: 'Ana Teste',
          showName: false,
        ),
        'Doação anônima',
      );
      final data = LedgerMapper.toDonationLedgerData(
        donorName: 'Ana Teste',
        showName: false,
        amountCents: 5000,
        serverTime: server,
        date: DateTime(2026, 11, 9),
        receiptName: 'c.pdf',
        receiptType: 'application/pdf',
      );
      expect(data['description'], 'Doação anônima');
      expect(data.toString(), isNot(contains('Ana Teste')));
      expect(data['source'], 'donation');
      expect(data['category'], 'donations');
      expect(data['isPublic'], isTrue);
    });

    test('dados internos guardam o nome real e a autorização', () {
      final data = LedgerMapper.toPrivateData(
        donorName: 'Ana Teste',
        showName: true,
      );
      expect(data, {
        'donorName': 'Ana Teste',
        'showName': true,
        'authorized': true,
      });
    });

    test('leitura: junta os dados internos; sem eles, só a parte pública', () {
      final now = DateTime(2026, 11, 14);
      final base = {
        'type': 'income',
        'description': 'Doação anônima',
        'amountCents': 5000,
        'category': 'donations',
        'date': Timestamp.fromDate(DateTime(2026, 11, 9)),
        'isPublic': true,
        'source': 'donation',
        'receiptName': 'c.pdf',
        'receiptType': 'application/pdf',
      };
      final withPrivate = LedgerMapper.fromData(
        'd1',
        base,
        private: {
          'donorName': 'Ana Teste',
          'showName': false,
          'authorized': true,
        },
        now: now,
      );
      expect(withPrivate.donorName, 'Ana Teste');
      expect(withPrivate.donorShowName, isFalse);
      expect(withPrivate.donorAuthorized, isTrue);
      expect(withPrivate.createdAt, now); // horário do servidor ainda ausente

      final publicOnly = LedgerMapper.fromData('d1', base, now: now);
      expect(publicOnly.donorName, isNull);
      expect(publicOnly.fromDonation, isTrue);
    });
  });

  group('DonationMapper com comprovante (RF-13)', () {
    test('doação financeira grava o nome do comprovante; materiais não', () {
      final money = DonationMapper.toDonationData(
        NewDonation(
          type: DonationType.money,
          donorName: 'Doador Teste',
          phone: '16900000000',
          showName: false,
          method: 'Pix',
          origin: DonationOrigin.public,
          amountCents: 5000,
          receipt: fakeReceipt('pix.pdf'),
        ),
        serverTime: server,
      );
      expect(money['receiptName'], 'pix.pdf');
      expect(
        money.values.whereType<List<int>>(),
        isEmpty,
      ); // bytes ficam à parte

      final materials = DonationMapper.toDonationData(
        const NewDonation(
          type: DonationType.materials,
          donorName: 'Doador Teste',
          phone: '16900000000',
          showName: true,
          method: 'Entrega no abrigo',
          origin: DonationOrigin.public,
          itemName: 'Areia sanitária',
          quantity: '3 caixas',
        ),
        serverTime: server,
      );
      expect(materials.containsKey('receiptName'), isFalse);
    });

    test('leitura traz o nome do comprovante', () {
      final d = DonationMapper.fromDonationData('a', {
        'type': 'money',
        'status': 'pending',
        'origin': 'public',
        'receiptName': 'pix.pdf',
      }, now: DateTime(2026, 11, 10));
      expect(d.receiptName, 'pix.pdf');
      expect(d.status, DonationStatus.pending);
    });
  });

  group('FinanceController (CA-03, CA-04)', () {
    late InMemoryFinanceRepository repo;
    late FinanceController controller;

    setUp(() {
      repo = InMemoryFinanceRepository(clock: () => financeToday);
      seedFinanceScenario(repo);
      controller = FinanceController(repo, clock: clock)..start();
    });
    tearDown(() => controller.dispose());

    test('carrega em tempo real e calcula saldo e 30 dias', () async {
      await pumpEventQueue();
      expect(controller.entries, hasLength(5));
      expect(controller.balanceCents, -178000);
      expect(controller.incomeLast30Cents, 155000);
      expect(controller.expenseLast30Cents, 333000);
    });

    test('filtros, contagens e busca sem acento', () async {
      await pumpEventQueue();
      expect(controller.countFor(FinanceFilter.income), 2);
      expect(controller.countFor(FinanceFilter.expense), 3);
      expect(controller.countFor(FinanceFilter.unpublished), 1);
      controller.setFilter(FinanceFilter.unpublished);
      expect(controller.visible.single.id, 'e4');
      controller.clearSearchAndFilter();
      controller.setQuery('CASTRACAO');
      expect(controller.visible.single.id, 'e4');
      controller.setQuery('veterinario');
      expect(controller.visible.map((e) => e.id), containsAll(['e2', 'e4']));
    });

    test('erro de leitura e nova tentativa', () async {
      repo.failWatch = true;
      controller.start();
      await pumpEventQueue();
      expect(controller.state.runtimeType.toString(), contains('Error'));
      repo.failWatch = false;
      controller.start();
      await pumpEventQueue();
      expect(controller.entries, hasLength(5));
    });

    test('falha ao ocultar mostra erro e não muda o lançamento', () async {
      await pumpEventQueue();
      repo.failWrites = true;
      await controller.setPublic(controller.byId('e2')!, false);
      expect(controller.actionError, isNotNull);
      expect(repo.byId('e2')!.isPublic, isTrue);
    });

    test('excluir remove da lista', () async {
      await pumpEventQueue();
      await controller.remove(controller.byId('e1')!);
      await pumpEventQueue();
      expect(controller.entries.map((e) => e.id), isNot(contains('e1')));
    });
  });

  group('PublicLedgerController (CA-22, CA-23, CA-24)', () {
    late InMemoryFinanceRepository repo;
    late PublicLedgerController controller;

    setUp(() {
      repo = InMemoryFinanceRepository(clock: () => financeToday);
      seedFinanceScenario(repo);
      controller = PublicLedgerController(repo, clock: clock)..start();
    });
    tearDown(() => controller.dispose());

    test('só lançamentos públicos entram nos totais', () async {
      await pumpEventQueue();
      expect(controller.period, LedgerPeriod.days90);
      expect(controller.entries.map((e) => e.id), isNot(contains('e4')));
      expect(controller.receivedCents, 155000);
      expect(controller.spentCents, 153000);
      expect(controller.resultCents, 2000);
    });

    test('categorias da maior para a menor, com porcentagem', () async {
      await pumpEventQueue();
      final income = controller.incomeByCategory;
      expect(income.map((s) => (s.category, s.percent)), [
        (LedgerCategory.events, 81),
        (LedgerCategory.other, 19),
      ]);
      final expense = controller.expenseByCategory;
      expect(expense.first.category, LedgerCategory.food);
      expect(expense.map((s) => s.percent), [58, 42]);
    });

    test(
      'última atualização é a data do lançamento público mais recente',
      () async {
        await pumpEventQueue();
        expect(controller.lastUpdate, DateTime(2026, 11, 9));
      },
    );

    test('sem lançamentos: totais zerados e sem data', () async {
      final empty = PublicLedgerController(
        InMemoryFinanceRepository(),
        clock: clock,
      )..start();
      await pumpEventQueue();
      expect(empty.receivedCents, 0);
      expect(empty.resultCents, 0);
      expect(empty.lastUpdate, isNull);
      expect(empty.incomeByCategory, isEmpty);
      empty.dispose();
    });
  });
}
