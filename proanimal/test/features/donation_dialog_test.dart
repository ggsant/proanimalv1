import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:proanimal/features/donations/models/donation_status.dart';
import 'package:proanimal/shared/app_clock.dart';

import '../support/donation_fakes.dart';
import '../support/test_app.dart';

void main() {
  final today = DateTime(2026, 11, 10, 12);

  Future<TestEnv> openPage(WidgetTester tester, {Size size = desktop}) {
    final repo = InMemoryDonationRepository(clock: () => today);
    seedPrintScenario(repo);
    return pumpApp(
      tester,
      size: size,
      donations: repo,
      clock: AppClock(() => today),
      location: '/admin/doacoes',
    );
  }

  /// Abre os Detalhes da doação do doador informado.
  Future<void> openDetails(WidgetTester tester, String donor) async {
    final row = find.ancestor(
      of: find.text(donor),
      matching: find.byWidgetPredicate(
        (w) =>
            w is Semantics &&
            (w.properties.label ?? '').startsWith('Doação de $donor'),
      ),
    );
    final button = find.descendant(of: row, matching: find.text('Detalhes'));
    await tester.ensureVisible(button.first);
    await tester.pumpAndSettle();
    await tester.tap(button.first);
    await tester.pumpAndSettle();
  }

  /// A janela rola em telas baixas: leva o alvo à vista antes de tocar.
  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  group('Detalhes de dinheiro pendente (CA-17)', () {
    testWidgets('mostra os campos, o aviso e os botões', (tester) async {
      await openPage(tester);
      await openDetails(tester, 'Marcos Exemplo');
      expect(find.text('Doação · Marcos Exemplo'), findsOneWidget);
      expect(
        find.text('Dados pessoais · só quem tem acesso a Doações vê'),
        findsOneWidget,
      );
      for (final label in [
        'Doador',
        'Contato',
        'Tipo',
        'Forma',
        'Valor',
        'Data',
        'Mensagem',
      ]) {
        expect(find.text(label), findsWidgets, reason: label);
      }
      expect(find.text('(16) 90000-0000'), findsOneWidget);
      expect(find.text('Financeira'), findsOneWidget);
      expect(find.text('R\$ 150,00'), findsWidgets);
      expect(find.text('10/11/2026'), findsOneWidget);
      expect(
        find.text('Para a castração dos próximos animais.'),
        findsOneWidget,
      );
      expect(
        find.text(
          'Confirmar o recebimento lança uma receita em Finanças. Desfazer a '
          'confirmação remove essa receita.',
        ),
        findsOneWidget,
      );
      expect(find.text('Confirmar recebimento'), findsOneWidget);
      expect(find.text('Não recebida'), findsWidgets);
      expect(find.text('Fechar'), findsOneWidget);
      // Pendente: não há "Voltar para pendente".
      expect(find.text('Voltar para pendente'), findsNothing);
    });

    testWidgets('Fechar e Esc fecham a janela', (tester) async {
      await openPage(tester);
      await openDetails(tester, 'Marcos Exemplo');
      await tapVisible(tester, find.text('Fechar'));
      expect(find.text('Doação · Marcos Exemplo'), findsNothing);

      await openDetails(tester, 'Marcos Exemplo');
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Doação · Marcos Exemplo'), findsNothing);
    });

    testWidgets('360 px: a janela cabe sem estouro', (tester) async {
      await openPage(tester, size: phone);
      await openDetails(tester, 'Marcos Exemplo');
      expect(find.text('Doação · Marcos Exemplo'), findsOneWidget);
    });
  });

  group('Detalhes de materiais', () {
    testWidgets('mostra item, quantidade e forma; sem aviso de Finanças', (
      tester,
    ) async {
      await openPage(tester);
      await openDetails(tester, 'Padaria Exemplo');
      expect(find.text('Item'), findsOneWidget);
      expect(find.text('Quantidade'), findsOneWidget);
      expect(find.text('Ração para cães adultos'), findsWidgets);
      expect(find.text('30 kg'), findsOneWidget);
      expect(find.text('Como entregar'), findsOneWidget);
      expect(find.text('Valor'), findsNothing);
      expect(find.textContaining('lança uma receita'), findsNothing);
    });
  });

  group('Situação (CA-18)', () {
    testWidgets('Confirmar recebimento e correção para pendente', (
      tester,
    ) async {
      final env = await openPage(tester);
      await openDetails(tester, 'Marcos Exemplo');
      await tapVisible(tester, find.text('Confirmar recebimento'));
      expect(
        env.donations.all.firstWhere((d) => d.id == 'a').status,
        DonationStatus.confirmed,
      );
      // A janela acompanha: já confirmada, não oferece "Confirmar recebimento".
      expect(find.text('Confirmar recebimento'), findsNothing);
      expect(find.text('Voltar para pendente'), findsOneWidget);
      expect(find.text('Confirmada'), findsWidgets);

      await tapVisible(tester, find.text('Voltar para pendente'));
      expect(
        env.donations.all.firstWhere((d) => d.id == 'a').status,
        DonationStatus.pending,
      );
    });

    testWidgets('Não recebida muda o selo e depois pode ser corrigida', (
      tester,
    ) async {
      final env = await openPage(tester);
      await openDetails(tester, 'Marcos Exemplo');
      await tapVisible(
        tester,
        find.widgetWithText(InkWell, 'Não recebida').first,
      );
      expect(
        env.donations.all.firstWhere((d) => d.id == 'a').status,
        DonationStatus.notReceived,
      );
      expect(find.text('Confirmar recebimento'), findsOneWidget);
      await tapVisible(tester, find.text('Confirmar recebimento'));
      expect(
        env.donations.all.firstWhere((d) => d.id == 'a').status,
        DonationStatus.confirmed,
      );
    });

    testWidgets('doação confirmada pode ser marcada como não recebida', (
      tester,
    ) async {
      final env = await openPage(tester);
      await openDetails(tester, 'Luciana Teste');
      expect(find.text('Confirmar recebimento'), findsNothing);
      await tapVisible(
        tester,
        find.widgetWithText(InkWell, 'Não recebida').first,
      );
      expect(
        env.donations.all.firstWhere((d) => d.id == 'c').status,
        DonationStatus.notReceived,
      );
    });

    testWidgets('falha ao gravar mostra o erro dentro da janela', (
      tester,
    ) async {
      final env = await openPage(tester);
      await openDetails(tester, 'Marcos Exemplo');
      env.donations.failWrites = true;
      await tapVisible(tester, find.text('Confirmar recebimento'));
      expect(
        find.text('Não foi possível mudar a situação. Tente de novo.'),
        findsWidgets, // dentro da janela e na página por trás dela
      );
    });
  });

  group('Privacidade do nome (CA-19)', () {
    testWidgets('sem autorização, a gestão mostra o nome real e o aviso', (
      tester,
    ) async {
      await openPage(tester);
      await openDetails(tester, 'Anônimo Teste');
      expect(find.text('Doação · Anônimo Teste'), findsOneWidget);
      expect(find.text('Não divulgar o nome'), findsOneWidget);
    });

    testWidgets('com autorização não aparece o aviso', (tester) async {
      await openPage(tester);
      await openDetails(tester, 'Marcos Exemplo');
      expect(find.text('Não divulgar o nome'), findsNothing);
    });
  });

  group('Excluir (CA-21)', () {
    testWidgets('cancelar mantém; confirmar exclui e atualiza tudo', (
      tester,
    ) async {
      final env = await openPage(tester);
      await openDetails(tester, 'Marcos Exemplo');

      await tapVisible(tester, find.text('Excluir doação'));
      expect(find.text('Excluir a doação de Marcos Exemplo?'), findsOneWidget);
      await tapVisible(tester, find.text('Cancelar'));
      expect(env.donations.all.any((d) => d.id == 'a'), isTrue);

      await tapVisible(tester, find.text('Excluir doação'));
      await tapVisible(
        tester,
        find.widgetWithText(InkWell, 'Excluir doação').last,
      );
      expect(env.donations.all.any((d) => d.id == 'a'), isFalse);
      expect(find.text('Doação · Marcos Exemplo'), findsNothing);
      expect(find.text('Marcos Exemplo'), findsNothing);
      expect(find.text('Todas 5'), findsOneWidget);
      expect(find.text('A confirmar 1'), findsOneWidget);
    });
  });
}
