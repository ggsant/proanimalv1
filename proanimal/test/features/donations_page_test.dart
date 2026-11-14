import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:proanimal/design_system/design_system.dart';
import 'package:proanimal/features/donations/models/donation_status.dart';
import 'package:proanimal/shared/app_clock.dart';

import '../support/donation_fakes.dart';
import '../support/test_app.dart';

void main() {
  final today = DateTime(2026, 11, 10, 12);
  final clock = AppClock(() => today);

  Future<TestEnv> openPage(
    WidgetTester tester, {
    Size size = desktop,
    InMemoryDonationRepository? donations,
    bool signedIn = true,
    bool scenario = true,
    bool settle = true,
  }) {
    final repo = donations ?? InMemoryDonationRepository(clock: () => today);
    if (scenario && donations == null) seedPrintScenario(repo);
    return pumpApp(
      tester,
      size: size,
      donations: repo,
      clock: clock,
      location: '/admin/doacoes',
      signedIn: signedIn,
      settle: settle,
    );
  }

  group('Acesso e menu (CA-11)', () {
    testWidgets('sem login vai para /entrar com o destino de volta', (
      tester,
    ) async {
      await openPage(tester, signedIn: false);
      expect(currentUri(tester), contains('/entrar'));
      expect(currentUri(tester), contains('voltar='));
    });

    testWidgets('o menu tem "Doações" com o contador de pendentes', (
      tester,
    ) async {
      await openPage(tester);
      expect(find.text('Doações'), findsWidgets);
      final menu = find.descendant(
        of: find.byType(PaAdminShell),
        matching: find.text('2'),
      );
      expect(menu, findsWidgets);
    });

    testWidgets('sem pendentes o contador some', (tester) async {
      final repo = InMemoryDonationRepository(clock: () => today)
        ..seed(
          fakeDonation(
            'x',
            status: DonationStatus.confirmed,
            donatedAt: DateTime(2026, 11, 8),
          ),
        );
      await openPage(tester, donations: repo);
      // O "0" do cartão "A confirmar" é o único; o menu não mostra contador.
      expect(find.text('0'), findsOneWidget);
      final menu = find.descendant(
        of: find.byType(PaAdminShell),
        matching: find.text('0'),
      );
      expect(menu, findsOneWidget);
    });

    testWidgets('o menu leva à página pelo toque', (tester) async {
      await pumpApp(tester, location: '/admin/animais');
      await tester.tap(find.text('Doações'));
      await tester.pumpAndSettle();
      expect(currentPath(tester), '/admin/doacoes');
      expect(find.text('Nenhuma doação ainda'), findsOneWidget);
    });
  });

  group('Página (CA-12, CA-13)', () {
    testWidgets('título, subtítulo, cartões, busca e chips com contagem', (
      tester,
    ) async {
      await openPage(tester);
      expect(find.text('Doações'), findsWidgets);
      expect(
        find.text(
          'Confirme o recebimento de doações financeiras e de materiais.',
        ),
        findsOneWidget,
      );
      expect(find.text('A confirmar'), findsOneWidget); // cartão-resumo
      expect(find.text('Confirmadas (30 dias)'), findsOneWidget);
      expect(find.text('Recebido em dinheiro (30 dias)'), findsOneWidget);
      expect(find.text('R\$ 380,00'), findsOneWidget);
      expect(find.text('Buscar por nome ou palavra-chave'), findsOneWidget);
      for (final chip in [
        'Todas 6',
        'A confirmar 2',
        'Financeiras 4',
        'Materiais 2',
      ]) {
        expect(find.text(chip), findsOneWidget);
      }
    });

    testWidgets(
      '1280 px: tabela com doador, situação, valor ou item, data e ações',
      (tester) async {
        await openPage(tester);
        for (final header in [
          'DOADOR',
          'SITUAÇÃO',
          'VALOR OU ITEM',
          'DATA',
          'AÇÕES',
        ]) {
          expect(find.text(header), findsOneWidget);
        }
        expect(find.text('Marcos Exemplo'), findsOneWidget);
        expect(find.text('Financeira · Pix'), findsWidgets);
        expect(find.text('Materiais · Entrega no abrigo'), findsOneWidget);
        expect(find.text('R\$ 150,00'), findsOneWidget);
        expect(find.text('Ração para cães adultos · 30 kg'), findsOneWidget);
        expect(find.text('10 de nov'), findsOneWidget);
        expect(find.text('23 de out'), findsOneWidget);
        // Situação sempre em texto.
        expect(find.text('Pendente'), findsNWidgets(2));
        expect(find.text('Confirmada'), findsNWidgets(3));
        expect(find.text('Não recebida'), findsOneWidget);
        // "Confirmar" só nas pendentes; "Detalhes" em todas.
        expect(find.text('Confirmar'), findsNWidgets(2));
        expect(find.text('Detalhes'), findsNWidgets(6));
        // Mais recente primeiro.
        final first = tester.getTopLeft(find.text('Marcos Exemplo')).dy;
        final last = tester.getTopLeft(find.text('Sérgio Teste')).dy;
        expect(first, lessThan(last));
      },
    );

    testWidgets('a gestão mostra o nome real de quem não autorizou divulgar', (
      tester,
    ) async {
      await openPage(tester);
      expect(find.text('Anônimo Teste'), findsOneWidget);
    });

    testWidgets('carregando mostra o esqueleto', (tester) async {
      final gate = Completer<void>();
      final repo = InMemoryDonationRepository(clock: () => today)
        ..watchGate = gate;
      await openPage(tester, donations: repo, settle: false);
      await tester.pump();
      expect(find.byType(PaSkeleton), findsWidgets);
      gate.complete();
      await tester.pumpAndSettle();
      expect(find.byType(PaSkeleton), findsNothing);
    });

    testWidgets('erro de leitura oferece tentar de novo', (tester) async {
      final repo = InMemoryDonationRepository(clock: () => today)
        ..failWatch = true;
      await openPage(tester, donations: repo);
      expect(find.text('Não foi possível carregar as doações'), findsOneWidget);
      repo.failWatch = false;
      await tester.tap(find.text('Tentar novamente'));
      await tester.pumpAndSettle();
      expect(find.text('Nenhuma doação ainda'), findsOneWidget);
    });

    testWidgets('sem doações mostra o vazio próprio', (tester) async {
      await openPage(tester, scenario: false);
      expect(find.text('Nenhuma doação ainda'), findsOneWidget);
      expect(find.text('Buscar por nome ou palavra-chave'), findsNothing);
    });

    testWidgets('360 px: cartões em vez de tabela, sem estouro (CA-27)', (
      tester,
    ) async {
      await openPage(tester, size: phone);
      expect(find.text('DOADOR'), findsNothing);
      expect(find.byType(PaStatCard), findsNWidgets(3));
      expect(find.text('Marcos Exemplo'), findsOneWidget);
      expect(find.text('Detalhes'), findsWidgets);
    });

    testWidgets('320 px: sem estouro (CA-27)', (tester) async {
      await openPage(tester, size: const Size(320, 640));
      expect(find.text('Marcos Exemplo'), findsOneWidget);
    });

    testWidgets('768 px: cartões, sem estouro (CA-27)', (tester) async {
      await openPage(tester, size: tablet);
      expect(find.text('DOADOR'), findsNothing);
      expect(find.text('Marcos Exemplo'), findsOneWidget);
    });
  });

  group('Confirmar na lista (CA-14)', () {
    testWidgets('a linha perde o botão, o contador e os cartões mudam', (
      tester,
    ) async {
      final env = await openPage(tester);
      await tester.tap(find.text('Confirmar').first);
      await tester.pumpAndSettle();
      expect(find.text('Confirmar'), findsOneWidget);
      expect(find.text('Confirmada'), findsNWidgets(4));
      expect(find.text('A confirmar 1'), findsOneWidget);
      expect(find.text('R\$ 530,00'), findsOneWidget);
      expect(find.text('Doação de Marcos Exemplo confirmada.'), findsOneWidget);
      expect(
        env.donations.all.firstWhere((d) => d.id == 'a').status,
        DonationStatus.confirmed,
      );
    });

    testWidgets('falha ao gravar mostra o erro e mantém a situação', (
      tester,
    ) async {
      final env = await openPage(tester);
      env.donations.failWrites = true;
      await tester.tap(find.text('Confirmar').first);
      await tester.pumpAndSettle();
      expect(
        find.text('Não foi possível mudar a situação. Tente de novo.'),
        findsOneWidget,
      );
      expect(find.text('Confirmar'), findsNWidgets(2));
    });
  });

  group('Busca e filtros (CA-16)', () {
    testWidgets('digitar filtra; sem resultado oferece limpar', (tester) async {
      await openPage(tester);
      await tester.enterText(find.byType(TextField).first, 'CAES');
      await tester.pumpAndSettle();
      expect(find.text('Padaria Exemplo'), findsOneWidget);
      expect(find.text('Marcos Exemplo'), findsNothing);
      // As contagens dos chips não mudam com a busca.
      expect(find.text('Todas 6'), findsOneWidget);

      await tester.enterText(find.byType(TextField).first, 'zzzz');
      await tester.pumpAndSettle();
      expect(find.text('Nenhuma doação encontrada'), findsOneWidget);
      await tester.tap(find.text('Limpar busca e filtros'));
      await tester.pumpAndSettle();
      expect(find.text('Marcos Exemplo'), findsOneWidget);
      expect(find.text('Sérgio Teste'), findsOneWidget);
    });

    testWidgets('chips mostram só a categoria escolhida', (tester) async {
      await openPage(tester);
      await tester.tap(find.text('Materiais 2'));
      await tester.pumpAndSettle();
      expect(find.text('Padaria Exemplo'), findsOneWidget);
      expect(find.text('Clínica Exemplo'), findsOneWidget);
      expect(find.text('Marcos Exemplo'), findsNothing);

      await tester.tap(find.text('A confirmar 2'));
      await tester.pumpAndSettle();
      expect(find.text('Marcos Exemplo'), findsOneWidget);
      expect(find.text('Clínica Exemplo'), findsNothing);
    });
  });
}
