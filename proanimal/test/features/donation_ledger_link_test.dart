import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:proanimal/design_system/design_system.dart';
import 'package:proanimal/features/donations/models/donation_status.dart';
import 'package:proanimal/features/finance/models/ledger_type.dart';
import 'package:proanimal/shared/app_clock.dart';

import '../support/donation_fakes.dart';
import '../support/test_app.dart';
import '../support/ui_helpers.dart';

void main() {
  final today = DateTime(2026, 11, 10, 12);

  Future<TestEnv> openPage(
    WidgetTester tester,
    InMemoryDonationRepository repo,
  ) => pumpApp(
    tester,
    donations: repo,
    clock: AppClock(() => today),
    location: '/admin/doacoes',
  );

  InMemoryDonationRepository scenario() {
    final repo = InMemoryDonationRepository(clock: () => today);
    seedPrintScenario(repo);
    return repo;
  }

  Future<void> openDetails(WidgetTester tester, String donor) async {
    final row = find.ancestor(
      of: find.text(donor),
      matching: find.byWidgetPredicate(
        (w) =>
            w is Semantics &&
            (w.properties.label ?? '').startsWith('Doação de $donor'),
      ),
    );
    await tapVisible(
      tester,
      find.descendant(of: row, matching: find.text('Detalhes')),
    );
  }

  group('confirmar cria a receita (CA-12, CA-14)', () {
    testWidgets(
      'confirmar pela lista cria uma receita de Doações, com o nome autorizado',
      (tester) async {
        final repo = scenario();
        expect(repo.finance.byId('a'), isNull);
        await openPage(tester, repo);
        final row = find.ancestor(
          of: find.text('Marcos Exemplo'),
          matching: find.byWidgetPredicate(
            (w) =>
                w is Semantics &&
                (w.properties.label ?? '').startsWith('Doação de Marcos'),
          ),
        );
        await tapVisible(
          tester,
          find.descendant(of: row, matching: find.text('Confirmar')),
        );

        final entry = repo.finance.byId('a')!;
        expect(entry.type, LedgerType.income);
        expect(entry.category, LedgerCategory.donations);
        expect(entry.amountCents, 15000);
        expect(entry.description, 'Doação · Marcos Exemplo');
        expect(entry.isPublic, isTrue);
        expect(entry.fromDonation, isTrue);
        expect(repo.finance.receiptOf('a'), isNotNull);
        // Uma só receita por doação.
        expect(repo.finance.all.where((e) => e.id == 'a'), hasLength(1));
      },
    );

    testWidgets('quem não autorizou o nome vira "Doação anônima"', (
      tester,
    ) async {
      final repo = InMemoryDonationRepository(clock: () => today)
        ..seed(
          fakeDonation(
            'x',
            donorName: 'Fulana Teste',
            showName: false,
            donatedAt: DateTime(2026, 11, 9),
            amountCents: 5000,
          ),
        );
      await openPage(tester, repo);
      await openDetails(tester, 'Fulana Teste');
      await tapVisible(tester, find.text('Confirmar recebimento'));
      final entry = repo.finance.byId('x')!;
      expect(entry.description, 'Doação anônima');
      expect(entry.donorName, 'Fulana Teste'); // só a gestão sabe
      expect(entry.donorShowName, isFalse);
      expect(entry.donorAuthorized, isFalse);
    });

    testWidgets('doação de materiais não gera lançamento', (tester) async {
      final repo = scenario();
      final before = repo.finance.all.length;
      await openPage(tester, repo);
      await openDetails(tester, 'Padaria Exemplo');
      await tapVisible(tester, find.text('Confirmar recebimento'));
      expect(repo.finance.byId('b'), isNull);
      expect(repo.finance.all, hasLength(before));
    });

    testWidgets(
      'registro manual financeiro já confirmado cria a receita com a data informada',
      (tester) async {
        final repo = scenario();
        await openPage(tester, repo);
        await tapVisible(tester, find.text('Registrar doação'));
        await typeInto(tester, 'Valor doado (R\$)', '12000');
        await typeInto(tester, 'Nome do doador', 'Doador Manual');
        await tapVisible(tester, find.text('Transferência'));
        await tapVisible(tester, find.text('Escolher arquivo'));
        await tapVisible(
          tester,
          find.widgetWithText(PaButton, 'Registrar doação').last,
        );
        final entry = repo.finance.all.singleWhere(
          (e) => e.donorName == 'Doador Manual',
        );
        expect(entry.amountCents, 12000);
        expect(entry.date, DateTime(2026, 11, 10)); // a data informada (hoje)
      },
    );
  });

  group('desfazer remove a receita (CA-13)', () {
    testWidgets('voltar a Pendente remove; confirmar de novo recria', (
      tester,
    ) async {
      final repo = scenario();
      expect(repo.finance.byId('c'), isNotNull); // doação confirmada do cenário
      await openPage(tester, repo);
      await openDetails(tester, 'Luciana Teste');
      await tapVisible(tester, find.text('Voltar para pendente'));
      expect(repo.finance.byId('c'), isNull);
      expect(
        repo.all.firstWhere((d) => d.id == 'c').status,
        DonationStatus.pending,
      );

      await tapVisible(tester, find.text('Confirmar recebimento'));
      expect(repo.finance.byId('c'), isNotNull);
    });

    testWidgets('marcar Não recebida remove a receita', (tester) async {
      final repo = scenario();
      await openPage(tester, repo);
      await openDetails(tester, 'Luciana Teste');
      await tapVisible(tester, find.text('Não recebida').last);
      expect(repo.finance.byId('c'), isNull);
    });

    testWidgets('excluir a doação confirmada remove a receita', (tester) async {
      final repo = scenario();
      await openPage(tester, repo);
      await openDetails(tester, 'Luciana Teste');
      await tapVisible(tester, find.text('Excluir doação'));
      expect(
        find.textContaining('receita lançada em Finanças'),
        findsOneWidget,
      );
      await tapVisible(
        tester,
        find.widgetWithText(PaButton, 'Excluir doação').last,
      );
      expect(repo.finance.byId('c'), isNull);
      expect(repo.receipts.containsKey('c'), isFalse);
    });
  });

  group('consistência e erros (CA-15)', () {
    testWidgets('falha na gravação: a doação continua pendente e sem receita', (
      tester,
    ) async {
      final repo = scenario()..failWrites = true;
      await openPage(tester, repo);
      await openDetails(tester, 'Marcos Exemplo');
      await tapVisible(tester, find.text('Confirmar recebimento'));
      expect(
        find.textContaining('Não foi possível mudar a situação'),
        findsWidgets,
      );
      expect(
        repo.all.firstWhere((d) => d.id == 'a').status,
        DonationStatus.pending,
      );
      expect(repo.finance.byId('a'), isNull);
    });

    testWidgets('doação antiga sem comprovante não confirma e explica', (
      tester,
    ) async {
      final repo = InMemoryDonationRepository(clock: () => today)
        ..seed(
          fakeDonation(
            'old',
            donorName: 'Antiga Teste',
            donatedAt: DateTime(2026, 10, 1),
          ),
          withReceipt: false,
        );
      await openPage(tester, repo);
      await openDetails(tester, 'Antiga Teste');
      await tapVisible(tester, find.text('Confirmar recebimento'));
      expect(find.textContaining('não tem comprovante gravado'), findsWidgets);
      expect(repo.finance.byId('old'), isNull);
    });
  });

  group('detalhes da doação (CA-19, CA-20)', () {
    testWidgets('comprovante do doador abre; aviso descreve a receita', (
      tester,
    ) async {
      final repo = scenario();
      final env = await openPage(tester, repo);
      await openDetails(tester, 'Marcos Exemplo');
      expect(find.text('Comprovante do doador'), findsOneWidget);
      expect(find.text('comprovante.pdf'), findsOneWidget);
      expect(
        find.text(
          'Confirmar o recebimento lança uma receita em Finanças. Desfazer a '
          'confirmação remove essa receita.',
        ),
        findsOneWidget,
      );
      await tapVisible(tester, find.text('Abrir'));
      expect(env.receiptOpener.opened.single.name, 'comprovante.pdf');
    });

    testWidgets('doação confirmada: aviso diz que a receita sai ao desfazer', (
      tester,
    ) async {
      await openPage(tester, scenario());
      await openDetails(tester, 'Luciana Teste');
      expect(
        find.textContaining('Esta doação gerou uma receita em Finanças'),
        findsOneWidget,
      );
    });
  });
}
