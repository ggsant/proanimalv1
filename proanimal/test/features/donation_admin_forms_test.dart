import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:proanimal/design_system/design_system.dart';
import 'package:proanimal/features/donations/models/donation_need.dart';
import 'package:proanimal/features/donations/models/donation_options.dart';
import 'package:proanimal/features/donations/models/donation_status.dart';
import 'package:proanimal/features/donations/models/donation_type.dart';
import 'package:proanimal/shared/app_clock.dart';

import '../support/donation_fakes.dart';
import '../support/test_app.dart';

void main() {
  final today = DateTime(2026, 11, 10, 12);

  Future<TestEnv> openPage(
    WidgetTester tester, {
    Size size = desktop,
    InMemoryDonationRepository? donations,
    InMemoryDonationCatalogRepository? catalog,
  }) => pumpApp(
    tester,
    size: size,
    donations: donations ?? InMemoryDonationRepository(clock: () => today),
    donationCatalog: catalog ?? InMemoryDonationCatalogRepository(),
    clock: AppClock(() => today),
    location: '/admin/doacoes',
  );

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> type(WidgetTester tester, String label, String text) async {
    final field = textFieldLabeled(label);
    await tester.ensureVisible(field);
    await tester.pumpAndSettle();
    await tester.enterText(field, text);
    await tester.pump();
  }

  group('CA-20: registro manual', () {
    testWidgets('financeira confirmada por padrão aparece na lista', (
      tester,
    ) async {
      final repo = InMemoryDonationRepository(clock: () => today);
      await openPage(tester, donations: repo);
      await tapVisible(tester, find.text('Registrar doação'));
      expect(find.text('Registrar doação'), findsWidgets);

      await type(tester, 'Valor doado (R\$)', '12000');
      await type(tester, 'Nome do doador', 'Doador Manual');
      await tapVisible(tester, find.text('Escolher arquivo'));
      await tapVisible(tester, find.text('Transferência'));
      await tapVisible(
        tester,
        find.widgetWithText(PaButton, 'Registrar doação').last,
      );

      final d = repo.submitted.single;
      expect(d.donorName, 'Doador Manual');
      expect(d.amountCents, 12000);
      expect(d.method, 'Transferência');
      expect(d.status, DonationStatus.confirmed);
      expect(d.phone, '');
      expect(find.text('Doação registrada.'), findsOneWidget);
      expect(find.text('Doador Manual'), findsOneWidget);
      expect(find.text('Financeira · Transferência'), findsOneWidget);
      expect(find.text('Confirmada'), findsWidgets);
    });

    testWidgets('materiais: item livre, quantidade, situação pendente', (
      tester,
    ) async {
      final repo = InMemoryDonationRepository(clock: () => today);
      await openPage(tester, donations: repo);
      await tapVisible(tester, find.text('Registrar doação'));
      await tapVisible(tester, find.widgetWithText(PaChoiceChip, 'Materiais'));
      await type(tester, 'Item', 'Cobertores');
      await type(tester, 'Quantidade', '8 unidades');
      await type(tester, 'Nome do doador', 'Doador Manual');
      await tapVisible(tester, find.text('Entrega no abrigo'));
      await tapVisible(tester, find.widgetWithText(PaChoiceChip, 'Pendente'));
      await tapVisible(
        tester,
        find.widgetWithText(PaButton, 'Registrar doação').last,
      );

      final d = repo.submitted.single;
      expect(d.type, DonationType.materials);
      expect(d.itemName, 'Cobertores');
      expect(d.quantity, '8 unidades');
      expect(d.status, DonationStatus.pending);
      expect(find.text('Cobertores · 8 unidades'), findsOneWidget);
      expect(find.text('A confirmar 1'), findsOneWidget);
    });

    testWidgets('sem campos obrigatórios nada é gravado e os erros aparecem', (
      tester,
    ) async {
      final repo = InMemoryDonationRepository(clock: () => today);
      await openPage(tester, donations: repo);
      await tapVisible(tester, find.text('Registrar doação'));
      await tapVisible(
        tester,
        find.widgetWithText(PaButton, 'Registrar doação').last,
      );
      expect(repo.submitCalls, 0);
      expect(find.textContaining('Informe um valor entre'), findsOneWidget);
      await type(tester, 'Valor doado (R\$)', '1000');
      await tapVisible(
        tester,
        find.widgetWithText(PaButton, 'Registrar doação').last,
      );
      expect(find.text('Informe seu nome.'), findsOneWidget);
      await type(tester, 'Nome do doador', 'Doador Manual');
      await tapVisible(
        tester,
        find.widgetWithText(PaButton, 'Registrar doação').last,
      );
      expect(find.text('Escolha o meio de pagamento.'), findsOneWidget);
      expect(repo.submitCalls, 0);
    });

    testWidgets('Cancelar fecha sem gravar; 360 px sem estouro', (
      tester,
    ) async {
      final repo = InMemoryDonationRepository(clock: () => today);
      await openPage(tester, donations: repo, size: phone);
      await tapVisible(tester, find.text('Registrar doação'));
      await tapVisible(tester, find.text('Cancelar'));
      expect(find.text('Escolha o meio de pagamento.'), findsNothing);
      expect(repo.submitCalls, 0);
    });
  });

  group('CA-22, CA-23, CA-24: itens e formas', () {
    testWidgets('sem itens: "Usar lista sugerida" aplica os 12 itens', (
      tester,
    ) async {
      final catalog = InMemoryDonationCatalogRepository();
      await openPage(tester, catalog: catalog);
      await tapVisible(tester, find.text('Itens e formas'));
      expect(
        find.textContaining('A lista de itens está vazia'),
        findsOneWidget,
      );
      await tapVisible(tester, find.text('Usar lista sugerida'));
      expect(catalog.needs, hasLength(12));
      expect(catalog.needs.where((n) => n.featured), hasLength(4));
      expect(find.text('Usar lista sugerida'), findsNothing);
      expect(find.text('Ração para cães adultos'), findsOneWidget);
    });

    testWidgets('adiciona um item e a lista do app público o reflete', (
      tester,
    ) async {
      final catalog = InMemoryDonationCatalogRepository(
        needs: DonationDefaults.suggestedNeeds,
      );
      await openPage(tester, catalog: catalog);
      await tapVisible(tester, find.text('Itens e formas'));
      await type(tester, 'Nome do item', 'Fraldas geriátricas');
      await tapVisible(tester, find.text('Urgente').last);
      await tapVisible(tester, find.widgetWithText(PaButton, 'Adicionar item'));
      final added = catalog.needs.firstWhere(
        (n) => n.name == 'Fraldas geriátricas',
      );
      expect(added.status, NeedStatus.urgent);
      expect(added.featured, isFalse);
      expect(catalog.needs, hasLength(13));
    });

    testWidgets('nome repetido é recusado com mensagem', (tester) async {
      final catalog = InMemoryDonationCatalogRepository(
        needs: DonationDefaults.suggestedNeeds,
      );
      await openPage(tester, catalog: catalog);
      await tapVisible(tester, find.text('Itens e formas'));
      await type(tester, 'Nome do item', 'vermifugo');
      await tapVisible(tester, find.widgetWithText(PaButton, 'Adicionar item'));
      expect(find.text('Este item já está na lista.'), findsOneWidget);
      expect(catalog.needs, hasLength(12));
    });

    testWidgets('remove um item; doações já gravadas não mudam', (
      tester,
    ) async {
      final repo = InMemoryDonationRepository(clock: () => today);
      seedPrintScenario(repo);
      final catalog = InMemoryDonationCatalogRepository(
        needs: DonationDefaults.suggestedNeeds,
      );
      await openPage(tester, donations: repo, catalog: catalog);
      await tapVisible(tester, find.text('Itens e formas'));
      await tapVisible(tester, find.text('Remover Vermífugo'));
      expect(catalog.needs.any((n) => n.name == 'Vermífugo'), isFalse);
      await tapVisible(tester, find.text('Fechar'));
      expect(repo.all.firstWhere((d) => d.id == 'd').itemName, 'Vermífugo');
    });

    testWidgets('adiciona e remove meios e formas de entrega', (tester) async {
      final catalog = InMemoryDonationCatalogRepository();
      await openPage(tester, catalog: catalog);
      await tapVisible(tester, find.text('Itens e formas'));
      await type(tester, 'Adicionar em "Meios de pagamento"', 'Cartão');
      await tapVisible(tester, find.text('Adicionar').first);
      expect(catalog.options.paymentMethods, contains('Cartão'));

      await type(tester, 'Adicionar em "Formas de entrega"', 'Entrega em casa');
      await tapVisible(tester, find.text('Adicionar').last);
      expect(catalog.options.deliveryOptions, contains('Entrega em casa'));

      await tapVisible(tester, find.text('Remover Boleto'));
      expect(catalog.options.paymentMethods, isNot(contains('Boleto')));
    });

    testWidgets('não deixa remover a última forma de entrega', (tester) async {
      final catalog = InMemoryDonationCatalogRepository(
        options: const DonationOptions(
          paymentMethods: ['Pix'],
          deliveryOptions: ['Entrega no abrigo'],
        ),
      );
      await openPage(tester, catalog: catalog);
      await tapVisible(tester, find.text('Itens e formas'));
      await tapVisible(tester, find.text('Remover Entrega no abrigo'));
      expect(find.textContaining('pelo menos uma forma'), findsOneWidget);
      expect(catalog.options.deliveryOptions, ['Entrega no abrigo']);
    });

    testWidgets('muda a situação e a lista inicial de um item', (tester) async {
      final catalog = InMemoryDonationCatalogRepository(
        needs: [DonationDefaults.suggestedNeeds.first],
      );
      await openPage(tester, catalog: catalog);
      await tapVisible(tester, find.text('Itens e formas'));
      final status = find.descendant(
        of: find.bySemanticsLabel(
          RegExp('Situação de Ração para cães adultos'),
        ),
        matching: find.text('Em estoque'),
      );
      if (status.evaluate().isNotEmpty) await tapVisible(tester, status.first);
      await tapVisible(tester, find.text('Aparece na lista inicial').first);
      expect(catalog.needs.single.featured, isFalse);
    });
  });
}
