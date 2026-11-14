import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
    Size size = desktop,
    InMemoryFinanceRepository? finance,
    bool seed = true,
    FakeReceiptPicker? picker,
    InMemoryDonationRepository? donations,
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

  Future<void> openDetails(WidgetTester tester, String description) async {
    final row = find.ancestor(
      of: find.text(description),
      matching: find.byWidgetPredicate(
        (w) =>
            w is Semantics &&
            (w.properties.label ?? '').contains(': $description,'),
      ),
    );
    final button = find.descendant(of: row, matching: find.text('Detalhes'));
    await tapVisible(tester, button);
  }

  group('menu e rota (CA-01)', () {
    testWidgets('administrador vê "Finanças" no menu e abre a página', (
      tester,
    ) async {
      await openPage(tester);
      expect(find.text('Finanças'), findsWidgets);
      expect(currentPath(tester), '/admin/financas');
    });

    testWidgets('sem login, /admin/financas leva ao login', (tester) async {
      await pumpApp(tester, signedIn: false, location: '/admin/financas');
      expect(currentPath(tester), '/entrar');
    });
  });

  group('cabeçalho, cartões e filtros (CA-02, CA-03, CA-04)', () {
    testWidgets('título, subtítulo, botão, cartões e chips com contagem', (
      tester,
    ) async {
      await openPage(tester);
      expect(find.text('Finanças'), findsWidgets);
      expect(
        find.text(
          'Receitas e despesas do grupo. Lançamentos públicos alimentam a '
          'prestação de contas.',
        ),
        findsOneWidget,
      );
      expect(find.widgetWithText(PaButton, 'Novo lançamento'), findsOneWidget);
      // Saldo = receitas − despesas de todos; 30 dias contam a data do lançamento.
      expect(find.bySemanticsLabel('Saldo: -R\$ 1.780,00'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Receitas (30 dias): R\$ 1.550,00'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('Despesas (30 dias): R\$ 3.330,00'),
        findsOneWidget,
      );
      for (final chip in [
        'Todos 5',
        'Receitas 2',
        'Despesas 3',
        'Não publicados 1',
      ]) {
        expect(find.text(chip), findsOneWidget, reason: chip);
      }
    });

    testWidgets(
      'lançamentos com mais de 30 dias não entram nos cartões de 30 dias',
      (tester) async {
        final repo = InMemoryFinanceRepository(clock: () => financeToday);
        repo
          ..seed(
            fakeEntry(
              'old',
              type: LedgerType.income,
              description: 'Receita antiga',
              amountCents: 100000,
              date: DateTime(2026, 8, 1),
            ),
          )
          ..seed(
            fakeEntry(
              'new',
              description: 'Despesa recente',
              amountCents: 5000,
              date: DateTime(2026, 11, 10),
            ),
          );
        await openPage(tester, finance: repo, seed: false);
        expect(find.bySemanticsLabel('Saldo: R\$ 950,00'), findsOneWidget);
        expect(
          find.bySemanticsLabel('Receitas (30 dias): R\$ 0,00'),
          findsOneWidget,
        );
        expect(
          find.bySemanticsLabel('Despesas (30 dias): R\$ 50,00'),
          findsOneWidget,
        );
      },
    );

    testWidgets('filtros e busca (sem acento, sem maiúsculas) e limpar', (
      tester,
    ) async {
      await openPage(tester);
      await tapVisible(tester, find.widgetWithText(PaChoiceChip, 'Despesas 3'));
      expect(find.text('Bazar beneficente'), findsNothing);
      expect(find.text('Ração (200 kg)'), findsOneWidget);

      await tapVisible(
        tester,
        find.widgetWithText(PaChoiceChip, 'Não publicados 1'),
      );
      expect(find.text('Mutirão de castração'), findsOneWidget);
      expect(find.text('Ração (200 kg)'), findsNothing);

      await tapVisible(tester, find.widgetWithText(PaChoiceChip, 'Todos 5'));
      await tester.enterText(
        find.descendant(
          of: find.byType(PaSearchField),
          matching: find.byType(TextField),
        ),
        'RACAO',
      );
      await tester.pumpAndSettle();
      expect(find.text('Ração (200 kg)'), findsOneWidget);
      expect(find.text('Rifa solidária'), findsNothing);

      await tester.enterText(
        find.descendant(
          of: find.byType(PaSearchField),
          matching: find.byType(TextField),
        ),
        'zzz',
      );
      await tester.pumpAndSettle();
      expect(find.text('Nenhum lançamento encontrado'), findsOneWidget);
      await tapVisible(tester, find.text('Limpar busca e filtros'));
      expect(find.text('Rifa solidária'), findsOneWidget);
    });

    testWidgets('sem lançamentos: vazio com chamada para o novo lançamento', (
      tester,
    ) async {
      await openPage(tester, seed: false);
      expect(find.text('Nenhum lançamento ainda'), findsOneWidget);
    });
  });

  group('lista (CA-05)', () {
    testWidgets(
      'linha: descrição, categoria e publicação, selo, valor com sinal, data',
      (tester) async {
        await openPage(tester);
        expect(find.text('Bazar beneficente'), findsOneWidget);
        expect(find.text('Eventos · Na prestação pública'), findsOneWidget);
        expect(find.text('Veterinário · Não publicado'), findsOneWidget);
        expect(find.text('Receita'), findsWidgets);
        expect(find.text('Despesa'), findsWidgets);
        expect(find.text('+ R\$ 1.250,00'), findsOneWidget);
        expect(find.text('− R\$ 640,00'), findsOneWidget);
        expect(find.text('25 de out'), findsOneWidget);
        expect(find.widgetWithText(PaButton, 'Detalhes'), findsWidgets);
      },
    );

    testWidgets('mais recente primeiro', (tester) async {
      await openPage(tester);
      final first = tester.getTopLeft(find.text('Rifa solidária')).dy;
      final second = tester.getTopLeft(find.text('Consultas veterinárias')).dy;
      final last = tester.getTopLeft(find.text('Mutirão de castração')).dy;
      expect(first, lessThan(second));
      expect(second, lessThan(last));
    });

    for (final size in [phone, tablet]) {
      testWidgets(
        'em ${size.width.toInt()} px os lançamentos viram cartões sem estouro',
        (tester) async {
          await openPage(tester, size: size);
          expect(find.text('Bazar beneficente'), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    }
  });

  group('detalhes (CA-06, CA-07, CA-08)', () {
    testWidgets('mostra campos, aviso, comprovante e ações', (tester) async {
      final env = await openPage(tester);
      await openDetails(tester, 'Consultas veterinárias');
      for (final label in [
        'Valor',
        'Categoria',
        'Data',
        'Comprovante',
        'Prestação de contas',
      ]) {
        expect(find.text(label), findsWidgets, reason: label);
      }
      expect(find.text('nota.pdf'), findsOneWidget);
      expect(find.text('Aparece na página pública'), findsOneWidget);
      expect(
        find.text(
          'Lançamentos públicos aparecem na página Prestação de contas do '
          'site.',
        ),
        findsOneWidget,
      );
      expect(find.text('Ocultar da prestação pública'), findsOneWidget);
      expect(find.text('Ver página pública'), findsOneWidget);
      expect(find.text('Voltar a exibir como anônima'), findsNothing);

      await tapVisible(tester, find.text('Abrir'));
      expect(env.receiptOpener.opened.single.name, 'nota.pdf');

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Ocultar da prestação pública'), findsNothing);
    });

    testWidgets('ocultar tira da prestação pública e "Exibir" desfaz', (
      tester,
    ) async {
      final env = await openPage(tester);
      await openDetails(tester, 'Consultas veterinárias');
      await tapVisible(tester, find.text('Ocultar da prestação pública'));
      expect(env.finance.byId('e2')!.isPublic, isFalse);
      expect(find.text('Não aparece na página pública'), findsOneWidget);
      expect(env.finance.publicEntries.map((e) => e.id), isNot(contains('e2')));

      await tapVisible(tester, find.text('Exibir na prestação pública'));
      expect(env.finance.byId('e2')!.isPublic, isTrue);
    });

    testWidgets('receita de doação: doador, nome público e voltar a anônima', (
      tester,
    ) async {
      final donations = InMemoryDonationRepository(clock: () => financeToday);
      donations.seed(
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
      expect(find.text('Doação · Luciana Teste'), findsOneWidget);
      await openDetails(tester, 'Doação · Luciana Teste');
      expect(find.text('Doador (só equipe)'), findsOneWidget);
      expect(find.text('Divulgado: Luciana Teste'), findsOneWidget);

      await tapVisible(tester, find.text('Voltar a exibir como anônima'));
      final entry = env.finance.byId('don1')!;
      expect(entry.description, 'Doação anônima');
      // A gestão continua vendo o nome real.
      expect(find.text('Luciana Teste'), findsWidgets);
      expect(find.text('Anônimo'), findsOneWidget);
    });
  });
}
