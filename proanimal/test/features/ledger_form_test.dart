import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:proanimal/design_system/design_system.dart';
import 'package:proanimal/features/donations/models/donation_status.dart';
import 'package:proanimal/features/finance/models/ledger_type.dart';
import 'package:proanimal/shared/app_clock.dart';

import '../support/donation_fakes.dart';
import '../support/finance_fakes.dart';
import '../support/finance_scenario.dart';
import '../support/test_app.dart';
import '../support/ui_helpers.dart';

void main() {
  Future<TestEnv> openPage(
    WidgetTester tester, {
    InMemoryFinanceRepository? finance,
    InMemoryDonationRepository? donations,
    bool seed = true,
    FakeReceiptPicker? picker,
    Size size = desktop,
  }) {
    final repo =
        finance ?? InMemoryFinanceRepository(clock: () => financeToday);
    if (seed) seedFinanceScenario(repo);
    return pumpApp(
      tester,
      size: size,
      finance: repo,
      donations: donations,
      receiptPicker: picker,
      clock: AppClock(() => financeToday),
      location: '/admin/financas',
    );
  }

  Future<void> openNewEntry(WidgetTester tester) async {
    await tapVisible(tester, find.widgetWithText(PaButton, 'Novo lançamento'));
    expect(
      find.text('Registre uma receita ou despesa do grupo.'),
      findsOneWidget,
    );
  }

  Future<void> save(WidgetTester tester) =>
      tapVisible(tester, find.widgetWithText(PaButton, 'Salvar lançamento'));

  Future<void> openDetails(WidgetTester tester, String description) async {
    final row = find.ancestor(
      of: find.text(description),
      matching: find.byWidgetPredicate(
        (w) =>
            w is Semantics &&
            (w.properties.label ?? '').contains(': $description,'),
      ),
    );
    await tapVisible(
      tester,
      find.descendant(of: row, matching: find.text('Detalhes')),
    );
  }

  group('novo lançamento (CA-09)', () {
    testWidgets('mostra os campos e grava com comprovante', (tester) async {
      final env = await openPage(tester);
      await openNewEntry(tester);

      expect(find.text('Tipo'), findsOneWidget);
      expect(
        find.textContaining('Comprovante (PDF ou imagem)', findRichText: true),
        findsOneWidget,
      );
      expect(find.text('Categoria'), findsOneWidget);
      for (final category in LedgerCategory.values) {
        expect(
          find.widgetWithText(PaChoiceChip, category.label),
          findsOneWidget,
        );
      }
      expect(find.text('14/11/2026'), findsOneWidget); // data padrão: hoje
      expect(
        find.text('Mostrar na prestação de contas pública'),
        findsOneWidget,
      );

      await typeInto(tester, 'Descrição', 'Vacinas do mês');
      await typeInto(tester, 'Valor (R\$)', '25050');
      await tapVisible(
        tester,
        find.widgetWithText(PaChoiceChip, 'Veterinário'),
      );
      await tapVisible(tester, find.text('Escolher arquivo'));
      expect(find.text('comprovante.pdf'), findsOneWidget);
      await save(tester);

      final created = env.finance.created.single;
      expect(created.description, 'Vacinas do mês');
      expect(created.amountCents, 25050);
      expect(created.category, LedgerCategory.vet);
      expect(created.type, LedgerType.expense);
      expect(created.isPublic, isTrue); // marcada por padrão
      expect(created.receipt?.name, 'comprovante.pdf');
      expect(find.text('Lançamento salvo.'), findsOneWidget);
      expect(find.text('Vacinas do mês'), findsOneWidget);
    });

    testWidgets(
      'receita não pública: desmarcar a caixa grava como não publicado',
      (tester) async {
        final env = await openPage(tester);
        await openNewEntry(tester);
        await tapVisible(
          tester,
          find.widgetWithText(PaChoiceField<LedgerType>, 'Tipo'),
        );
        await tapVisible(tester, find.text('Receita').last);
        await typeInto(tester, 'Descrição', 'Doação em mãos');
        await typeInto(tester, 'Valor (R\$)', '10000');
        await tapVisible(tester, find.text('Escolher arquivo'));
        await tapVisible(
          tester,
          find.text('Mostrar na prestação de contas pública'),
        );
        await save(tester);
        final created = env.finance.created.single;
        expect(created.type, LedgerType.income);
        expect(created.isPublic, isFalse);
      },
    );
  });

  group('validação e falhas (CA-10)', () {
    testWidgets(
      'campos vazios e sem comprovante: erros em texto, nada gravado',
      (tester) async {
        final env = await openPage(tester);
        await openNewEntry(tester);
        await save(tester);
        expect(env.finance.createCalls, 0);
        expect(find.text('Descreva o lançamento.'), findsOneWidget);
        expect(find.textContaining('Informe um valor entre'), findsOneWidget);
        expect(
          find.text('Anexe o comprovante (PDF ou imagem).'),
          findsOneWidget,
        );
      },
    );

    testWidgets('descrição curta, valor zero e valor acima do limite', (
      tester,
    ) async {
      final env = await openPage(tester);
      await openNewEntry(tester);
      await typeInto(tester, 'Descrição', 'A');
      await typeInto(tester, 'Valor (R\$)', '0');
      await tapVisible(tester, find.text('Escolher arquivo'));
      await save(tester);
      expect(find.text('Descreva o lançamento.'), findsOneWidget);
      expect(find.textContaining('Informe um valor entre'), findsOneWidget);
      await typeInto(tester, 'Valor (R\$)', '100000001');
      expect(find.textContaining('Informe um valor entre'), findsOneWidget);
      expect(env.finance.createCalls, 0);
    });

    testWidgets('arquivo de formato não aceito mostra o erro no campo', (
      tester,
    ) async {
      final picker = FakeReceiptPicker(fakeReceiptFile('nota.docx'));
      await openPage(tester, picker: picker);
      await openNewEntry(tester);
      await tapVisible(tester, find.text('Escolher arquivo'));
      expect(find.textContaining('formato não aceito'), findsOneWidget);
    });

    testWidgets('PDF acima de 700 KB é recusado com sugestão de foto', (
      tester,
    ) async {
      final picker = FakeReceiptPicker(
        fakeReceiptFile('grande.pdf', size: 700001),
      );
      await openPage(tester, picker: picker);
      await openNewEntry(tester);
      await tapVisible(tester, find.text('Escolher arquivo'));
      expect(find.textContaining('passa de 700 KB'), findsOneWidget);
    });

    testWidgets('falha de gravação mantém os dados; dois toques gravam um só', (
      tester,
    ) async {
      final repo = InMemoryFinanceRepository(clock: () => financeToday)
        ..failWrites = true;
      final env = await openPage(tester, finance: repo, seed: false);
      await openNewEntry(tester);
      await typeInto(tester, 'Descrição', 'Vacinas do mês');
      await typeInto(tester, 'Valor (R\$)', '25050');
      await tapVisible(tester, find.text('Escolher arquivo'));
      await save(tester);
      expect(find.textContaining('Seus dados continuam aqui'), findsOneWidget);
      expect(find.text('comprovante.pdf'), findsOneWidget);

      repo.failWrites = false;
      final gate = repo.createGate = Completer<void>();
      final button = find.widgetWithText(PaButton, 'Salvar lançamento');
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      final center = tester.getCenter(button);
      await tester.tapAt(center);
      await tester.pump();
      await tester.tapAt(center);
      gate.complete();
      await tester.pumpAndSettle();
      expect(env.finance.created, hasLength(1));
      expect(find.text('Lançamento salvo.'), findsOneWidget);
    });
  });

  group('editar e excluir (CA-34, CA-35)', () {
    testWidgets('edita um lançamento manual', (tester) async {
      final env = await openPage(tester);
      await openDetails(tester, 'Ração (200 kg)');
      await tapVisible(tester, find.text('Editar lançamento'));
      expect(find.text('Editar lançamento'), findsWidgets);
      await typeInto(tester, 'Descrição', 'Ração (250 kg)');
      await typeInto(tester, 'Valor (R\$)', '95000');
      await save(tester);
      final entry = env.finance.byId('e3')!;
      expect(entry.description, 'Ração (250 kg)');
      expect(entry.amountCents, 95000);
      expect(entry.receiptName, 'nota.pdf'); // mantém o comprovante
      expect(find.text('Lançamento atualizado.'), findsOneWidget);
    });

    testWidgets('troca o comprovante na edição', (tester) async {
      final picker = FakeReceiptPicker(fakeReceiptFile('nova-nota.pdf'));
      final env = await openPage(tester, picker: picker);
      await openDetails(tester, 'Ração (200 kg)');
      await tapVisible(tester, find.text('Editar lançamento'));
      await tapVisible(tester, find.text('Trocar arquivo'));
      await save(tester);
      expect(env.finance.byId('e3')!.receiptName, 'nova-nota.pdf');
      expect(env.finance.receiptOf('e3')!.name, 'nova-nota.pdf');
    });

    testWidgets(
      'receita de doação: só categoria, comprovante e "público" mudam',
      (tester) async {
        final donations = InMemoryDonationRepository(clock: () => financeToday)
          ..seed(
            fakeDonation(
              'don1',
              donorName: 'Luciana Teste',
              showName: true,
              status: DonationStatus.confirmed,
              donatedAt: DateTime(2026, 11, 9),
              amountCents: 8000,
            ),
          );
        final env = await openPage(
          tester,
          finance: donations.finance,
          donations: donations,
          seed: false,
        );
        await openDetails(tester, 'Doação · Luciana Teste');
        await tapVisible(tester, find.text('Editar lançamento'));
        expect(
          find.textContaining('veio de uma doação confirmada'),
          findsOneWidget,
        );
        expect(find.text('Descrição'), findsNothing);
        expect(find.textContaining('Valor (R'), findsNothing);
        await tapVisible(tester, find.widgetWithText(PaChoiceChip, 'Outros'));
        await save(tester);
        final entry = env.finance.byId('don1')!;
        expect(entry.category, LedgerCategory.other);
        expect(entry.amountCents, 8000);
        expect(entry.description, 'Doação · Luciana Teste');
      },
    );

    testWidgets('exclui um lançamento manual (cancelar não exclui)', (
      tester,
    ) async {
      final env = await openPage(tester);
      await openDetails(tester, 'Ração (200 kg)');
      await tapVisible(tester, find.text('Excluir lançamento'));
      await tapVisible(tester, find.text('Cancelar'));
      expect(env.finance.byId('e3'), isNotNull);

      await tapVisible(tester, find.text('Excluir lançamento'));
      await tapVisible(
        tester,
        find.widgetWithText(PaButton, 'Excluir lançamento').last,
      );
      expect(env.finance.byId('e3'), isNull);
      expect(find.text('Ração (200 kg)'), findsNothing);
    });

    testWidgets('excluir a receita de uma doação a deixa Pendente', (
      tester,
    ) async {
      final donations = InMemoryDonationRepository(clock: () => financeToday)
        ..seed(
          fakeDonation(
            'don1',
            donorName: 'Luciana Teste',
            showName: false,
            status: DonationStatus.confirmed,
            donatedAt: DateTime(2026, 11, 9),
            amountCents: 8000,
          ),
        );
      final env = await openPage(
        tester,
        finance: donations.finance,
        donations: donations,
        seed: false,
      );
      await openDetails(tester, 'Doação anônima');
      await tapVisible(tester, find.text('Excluir lançamento'));
      expect(find.textContaining('volta a Pendente'), findsOneWidget);
      await tapVisible(
        tester,
        find.widgetWithText(PaButton, 'Excluir lançamento').last,
      );
      expect(env.finance.byId('don1'), isNull);
      expect(env.donations.all.single.status, DonationStatus.pending);
    });
  });
}
