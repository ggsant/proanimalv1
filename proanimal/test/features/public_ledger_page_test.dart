import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:proanimal/design_system/design_system.dart';
import 'package:proanimal/features/finance/models/ledger_type.dart';
import 'package:proanimal/shared/app_clock.dart';

import '../support/finance_fakes.dart';
import '../support/finance_scenario.dart';
import '../support/test_app.dart';
import '../support/ui_helpers.dart';

void main() {
  Future<TestEnv> openPage(
    WidgetTester tester, {
    InMemoryFinanceRepository? finance,
    Size size = desktop,
    bool seed = true,
    bool signedIn = false,
    String location = '/prestacao-de-contas',
  }) {
    final repo =
        finance ?? InMemoryFinanceRepository(clock: () => financeToday);
    if (seed) seedFinanceScenario(repo);
    return pumpApp(
      tester,
      size: size,
      signedIn: signedIn,
      finance: repo,
      clock: AppClock(() => financeToday),
      location: location,
    );
  }

  group('aba e rota (CA-21)', () {
    testWidgets('abre sem login, com a aba destacada e "Sobre a ONG" intacta', (
      tester,
    ) async {
      await openPage(tester);
      expect(currentPath(tester), '/prestacao-de-contas');
      expect(find.text('Prestação de contas'), findsWidgets);
      final header = tester.widget<PaPublicHeader>(find.byType(PaPublicHeader));
      expect(
        header.tabs.singleWhere((t) => t.selected).label,
        'Prestação de contas',
      );
      final about = header.tabs.singleWhere((t) => t.label == 'Sobre a ONG');
      expect(about.hint, 'Em breve');
      expect(about.onPressed, isNull);
    });

    testWidgets('a aba do cabeçalho leva à página', (tester) async {
      await openPage(tester, location: '/');
      await tapVisible(tester, find.text('Prestação de contas'));
      expect(currentPath(tester), '/prestacao-de-contas');
    });

    testWidgets('"Ver como o dinheiro é usado" em Como ajudar leva à página', (
      tester,
    ) async {
      await openPage(tester, location: '/como-ajudar');
      await tapVisible(tester, find.text('Ver como o dinheiro é usado'));
      expect(currentPath(tester), '/prestacao-de-contas');
    });
  });

  group('conteúdo e período (CA-22, CA-23, CA-24)', () {
    testWidgets('texto sem "fictícios", chips e 90 dias por padrão', (
      tester,
    ) async {
      await openPage(tester);
      expect(
        find.textContaining('Veja de onde vem o dinheiro'),
        findsOneWidget,
      );
      expect(
        find.textContaining(
          'Doações aparecem sem nome, exceto quando a pessoa autoriza.',
        ),
        findsOneWidget,
      );
      expect(find.textContaining('fictício'), findsNothing);
      final selected = tester
          .widgetList<PaChoiceChip>(find.byType(PaChoiceChip))
          .singleWhere((c) => c.selected);
      expect(selected.label, 'Últimos 90 dias');
    });

    testWidgets('totais somam só os lançamentos públicos', (tester) async {
      await openPage(tester);
      // Públicos: receitas 1.250 + 300; despesas 640 + 890 (o oculto fica fora).
      expect(find.bySemanticsLabel('Recebido: R\$ 1.550,00'), findsOneWidget);
      expect(find.bySemanticsLabel('Gasto: R\$ 1.530,00'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Resultado do período: R\$ 20,00'),
        findsOneWidget,
      );
    });

    testWidgets(
      'cores: Recebido verde e Gasto vermelho; barras verdes e vermelhas',
      (tester) async {
        await openPage(tester);
        PaStatCard card(String label) => tester
            .widgetList<PaStatCard>(find.byType(PaStatCard))
            .firstWhere((c) => c.label == label);
        expect(card('Recebido').tone, PaStatTone.positive);
        expect(card('Gasto').tone, PaStatTone.negative);
        expect(card('Resultado do período').tone, PaStatTone.neutral);

        final bars = tester
            .widgetList<PaProportionBar>(find.byType(PaProportionBar))
            .toList();
        expect(bars.where((b) => b.tone == PaBarTone.positive), hasLength(2));
        expect(bars.where((b) => b.tone == PaBarTone.negative), hasLength(2));
        // A barra é desenhada com a cor de entrada (verde) ou de saída (vermelho).
        final filled = tester
            .widgetList<ColoredBox>(
              find.descendant(
                of: find.byType(PaProportionBar),
                matching: find.byType(ColoredBox),
              ),
            )
            .map((b) => b.color);
        expect(filled, contains(PaColors.success));
        expect(filled, contains(PaColors.danger));
      },
    );

    testWidgets('trocar o período atualiza cartões, barras e lista', (
      tester,
    ) async {
      final repo = InMemoryFinanceRepository(clock: () => financeToday);
      repo
        ..seed(
          fakeEntry(
            'a',
            type: LedgerType.income,
            description: 'Venda recente',
            amountCents: 10000,
            category: LedgerCategory.events,
            date: DateTime(2026, 11, 10),
          ),
        )
        ..seed(
          fakeEntry(
            'b',
            type: LedgerType.income,
            description: 'Venda de setembro',
            amountCents: 20000,
            category: LedgerCategory.events,
            date: DateTime(2026, 9, 10),
          ),
        )
        ..seed(
          fakeEntry(
            'c',
            type: LedgerType.income,
            description: 'Venda de janeiro',
            amountCents: 40000,
            category: LedgerCategory.events,
            date: DateTime(2026, 1, 10),
          ),
        );
      await openPage(tester, finance: repo, seed: false);
      // 90 dias: a de janeiro fica de fora.
      expect(find.bySemanticsLabel('Recebido: R\$ 300,00'), findsOneWidget);
      expect(find.text('Venda de janeiro'), findsNothing);

      await tapVisible(
        tester,
        find.widgetWithText(PaChoiceChip, 'Últimos 30 dias'),
      );
      expect(find.bySemanticsLabel('Recebido: R\$ 100,00'), findsOneWidget);
      expect(find.text('Venda de setembro'), findsNothing);

      await tapVisible(tester, find.widgetWithText(PaChoiceChip, 'Tudo'));
      expect(find.bySemanticsLabel('Recebido: R\$ 700,00'), findsOneWidget);
      expect(find.text('Venda de janeiro'), findsOneWidget);
    });

    testWidgets(
      'barras com valor e porcentagem em texto, da maior para a menor',
      (tester) async {
        await openPage(tester);
        expect(find.text('De onde vem'), findsOneWidget);
        expect(find.text('Para onde vai'), findsOneWidget);
        expect(
          find.bySemanticsLabel('Eventos: R\$ 1.250,00 · 81%'),
          findsOneWidget,
        );
        expect(
          find.bySemanticsLabel('Outros: R\$ 300,00 · 19%'),
          findsOneWidget,
        );
        expect(
          find.bySemanticsLabel('Alimentação: R\$ 890,00 · 58%'),
          findsOneWidget,
        );
        expect(
          find.bySemanticsLabel('Veterinário: R\$ 640,00 · 42%'),
          findsOneWidget,
        );
        // A maior vem primeiro.
        expect(
          tester.getTopLeft(find.text('Alimentação')).dy,
          lessThan(tester.getTopLeft(find.text('Veterinário').first).dy),
        );
      },
    );
  });

  group('movimentações (CA-25, CA-26)', () {
    testWidgets(
      'lista só públicos, com sinal e "Ver comprovante" só em despesas',
      (tester) async {
        final env = await openPage(tester);
        expect(find.text('Movimentações'), findsOneWidget);
        expect(
          find.text('Última atualização em 09 de nov de 2026'),
          findsOneWidget,
        );
        expect(find.text('Bazar beneficente'), findsOneWidget);
        expect(find.text('25 de out de 2026 · Eventos'), findsOneWidget);
        expect(find.text('Mutirão de castração'), findsNothing); // oculto
        expect(find.text('+ R\$ 1.250,00'), findsOneWidget);
        expect(find.text('− R\$ 640,00'), findsOneWidget);
        expect(find.text('Ver comprovante'), findsNWidgets(2)); // e2 e e3

        await tapVisible(tester, find.text('Ver comprovante').first);
        expect(env.receiptOpener.opened, hasLength(1));
      },
    );

    testWidgets('acompanha mudanças em tempo real', (tester) async {
      final env = await openPage(tester);
      expect(find.text('Ração (200 kg)'), findsOneWidget);
      final entry = env.finance.byId('e3')!;
      await env.finance.setPublic(entry, false);
      await tester.pumpAndSettle();
      expect(find.text('Ração (200 kg)'), findsNothing);
      expect(find.bySemanticsLabel('Gasto: R\$ 640,00'), findsOneWidget);
    });

    testWidgets('sem lançamentos públicos no período: vazio', (tester) async {
      await openPage(tester, seed: false);
      expect(
        find.text('Nenhuma movimentação pública neste período.'),
        findsOneWidget,
      );
      expect(find.text('Sem lançamentos no período.'), findsNWidgets(2));
      expect(find.bySemanticsLabel('Recebido: R\$ 0,00'), findsOneWidget);
    });

    testWidgets('falha de leitura mostra erro com nova tentativa', (
      tester,
    ) async {
      final repo = InMemoryFinanceRepository(clock: () => financeToday)
        ..failWatch = true;
      await openPage(tester, finance: repo, seed: false);
      expect(
        find.text('Não foi possível carregar a prestação de contas'),
        findsOneWidget,
      );
      repo.failWatch = false;
      await tapVisible(tester, find.text('Tentar novamente'));
      expect(
        find.text('Nenhuma movimentação pública neste período.'),
        findsOneWidget,
      );
    });
  });

  group('chamada final e telas (CA-27, CA-31)', () {
    testWidgets('"Quero ajudar?" leva a /como-ajudar', (tester) async {
      await openPage(tester);
      expect(find.text('Quero ajudar?'), findsOneWidget);
      await tapVisible(tester, find.widgetWithText(PaButton, 'Como ajudar'));
      expect(currentPath(tester), '/como-ajudar');
    });

    for (final size in [phone, tablet, desktop]) {
      testWidgets('sem estouro em ${size.width.toInt()} px', (tester) async {
        await openPage(tester, size: size);
        expect(find.text('Movimentações'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });
}
