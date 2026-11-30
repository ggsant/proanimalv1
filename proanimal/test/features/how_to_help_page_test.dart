import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:proanimal/app/pro_animal_brand.dart';
import 'package:proanimal/features/about/about_content.dart';
import 'package:proanimal/features/about/state/external_link_opener.dart';
import 'package:proanimal/features/about/widgets/about_sections.dart';
import 'package:proanimal/design_system/design_system.dart';
import 'package:proanimal/features/animals/models/animal_enums.dart';
import 'package:proanimal/features/donations/models/donation_need.dart';
import 'package:proanimal/features/donations/models/donation_options.dart';
import 'package:proanimal/features/donations/models/donation_status.dart';
import 'package:proanimal/features/donations/models/donation_type.dart';
import 'package:proanimal/shared/app_clock.dart';

import '../support/donation_fakes.dart';
import '../support/test_app.dart';

void main() {
  var now = DateTime(2026, 11, 10, 12);
  final clock = AppClock(() => now);

  InMemoryDonationCatalogRepository catalogWithSuggested() =>
      InMemoryDonationCatalogRepository(needs: DonationDefaults.suggestedNeeds);

  Future<TestEnv> openPage(
    WidgetTester tester, {
    Size size = desktop,
    InMemoryDonationRepository? donations,
    InMemoryDonationCatalogRepository? catalog,
    String location = '/como-ajudar',
  }) {
    now = DateTime(2026, 11, 10, 12);
    return pumpApp(
      tester,
      size: size,
      signedIn: false,
      location: location,
      clock: clock,
      donations: donations ?? InMemoryDonationRepository(clock: () => now),
      donationCatalog: catalog ?? catalogWithSuggested(),
    );
  }

  /// A janela rola em telas baixas: leva o alvo à vista antes de tocar.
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

  /// Passa do tempo mínimo de preenchimento (3 s).
  void tenSecondsLater() => now = now.add(const Duration(seconds: 10));

  group('Aba e página (CA-01)', () {
    testWidgets('a aba "Como ajudar" leva à página e fica marcada', (
      tester,
    ) async {
      await openPage(tester, location: '/animais');
      await tester.tap(
        find.descendant(
          of: find.byType(PaPublicHeader),
          matching: find.text('Como ajudar'),
        ),
      );
      await tester.pumpAndSettle();
      expect(currentPath(tester), '/como-ajudar');
      expect(find.text('Doe em dinheiro'), findsOneWidget);
      expect(find.text('Doe materiais'), findsOneWidget);
      expect(find.text('Sobre a ONG'), findsWidgets);
    });

    testWidgets('endereço direto abre a página, sem login', (tester) async {
      await openPage(tester);
      expect(currentPath(tester), '/como-ajudar');
      expect(find.text('Como ajudar'), findsWidgets);
      for (final text in [
        'Adote',
        'Divulgue',
        'Já fiz o Pix, avisar a equipe',
        'Chave Pix (e-mail)',
        'Ver como o dinheiro é usado',
      ]) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
    });

    testWidgets('cartão "Sobre a ONG" leva à página Sobre', (tester) async {
      await openPage(tester);
      await tapVisible(tester, find.text('Conhecer a ONG'));
      expect(currentPath(tester), '/sobre');
    });

    testWidgets('Divulgue: Instagram e Facebook abrem as redes', (
      tester,
    ) async {
      final env = await openPage(tester);
      await tapVisible(tester, find.text('Instagram'));
      await tapVisible(tester, find.text('Facebook'));
      expect(env.linkOpener.opened, [
        'https://www.instagram.com/proanimalsaocarlos',
        'https://www.facebook.com/proanimalsaocarlos',
      ]);
    });

    testWidgets('"Ver animais" leva à lista', (tester) async {
      await openPage(tester);
      await tapVisible(tester, find.text('Ver animais'));
      expect(currentPath(tester), '/');
    });

    testWidgets('360 e 768 px: sem estouro (CA-27)', (tester) async {
      await openPage(tester, size: phone);
      expect(find.text('Doe em dinheiro'), findsOneWidget);
      await openPage(tester, size: tablet);
      expect(find.text('Doe materiais'), findsOneWidget);
    });
  });

  group('Abertura com a foto de um animal', () {
    testWidgets('mostra o destaque e o primeiro animal Disponível', (
      tester,
    ) async {
      await pumpApp(
        tester,
        signedIn: false,
        location: '/como-ajudar',
        animals: InMemoryAnimalRepository()
          ..seed(
            completeAnimal(
              'a1',
              name: 'Thor',
              status: AnimalStatus.published,
              publishedAt: DateTime.now(),
            ),
          ),
        donationCatalog: catalogWithSuggested(),
      );
      expect(
        find.text('Animais que transformam lares, momentos e histórias'),
        findsOneWidget,
      );
      expect(find.byType(PaArchPhotoCard), findsOneWidget);
    });

    testWidgets('sem animais Disponível, some a foto e o resto fica', (
      tester,
    ) async {
      await openPage(tester);
      expect(find.byType(PaArchPhotoCard), findsNothing);
      expect(find.text('Doe em dinheiro'), findsOneWidget);
    });
  });

  group('Voluntariado (só em Como ajudar)', () {
    Future<void> pumpVolunteer(
      WidgetTester tester,
      FakeExternalLinkOpener opener,
      List<VolunteerArea> areas,
    ) async {
      tester.view.physicalSize = desktop;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        Provider<ExternalLinkOpener>.value(
          value: opener,
          child: MaterialApp(
            theme: buildPaTheme(proAnimalBrand),
            home: Scaffold(
              body: SingleChildScrollView(child: AboutVolunteer(areas: areas)),
            ),
          ),
        ),
      );
    }

    testWidgets('a página mostra o título e as quatro áreas com botão', (
      tester,
    ) async {
      await openPage(tester);
      await tester.ensureVisible(find.text(AboutContent.volunteerTitle));
      expect(find.text(AboutContent.volunteerTitle), findsOneWidget);
      for (final a in [
        'Limpeza',
        'Passeio',
        'Mídias digitais',
        'Foto e filmagem',
      ]) {
        expect(find.text('$a:'), findsOneWidget);
      }
      final buttons = tester.widgetList<PaButton>(
        find.widgetWithText(PaButton, 'Clique aqui'),
      );
      expect(buttons, hasLength(4));
      expect(buttons.every((b) => b.onPressed != null), isTrue);
    });

    test('as quatro áreas reais têm o link do formulário', () {
      final urls = {
        for (final a in AboutContent.volunteerAreas) a.label: a.formUrl,
      };
      expect(urls.keys, [
        'Limpeza',
        'Passeio',
        'Mídias digitais',
        'Foto e filmagem',
      ]);
      for (final url in urls.values) {
        expect(url, startsWith('https://docs.google.com/forms/'));
      }
    });

    testWidgets('com link: abre o endereço da área tocada', (tester) async {
      final opener = FakeExternalLinkOpener();
      await pumpVolunteer(tester, opener, const [
        VolunteerArea(label: 'Limpeza', formUrl: 'https://forms.example/a'),
        VolunteerArea(label: 'Passeio', formUrl: 'https://forms.example/b'),
      ]);
      await tapVisible(
        tester,
        find.widgetWithText(PaButton, 'Clique aqui').at(1),
      );
      expect(opener.opened, ['https://forms.example/b']);
      expect(find.text('Em breve'), findsNothing);
    });

    testWidgets('sem link: botão desabilitado e "Em breve" em texto', (
      tester,
    ) async {
      final opener = FakeExternalLinkOpener();
      await pumpVolunteer(tester, opener, const [
        VolunteerArea(label: 'Limpeza'),
        VolunteerArea(label: 'Passeio'),
      ]);
      final buttons = tester.widgetList<PaButton>(
        find.widgetWithText(PaButton, 'Clique aqui'),
      );
      expect(buttons.every((b) => b.onPressed == null), isTrue);
      expect(find.text('Em breve'), findsNWidgets(2));
      expect(opener.opened, isEmpty);
    });
  });

  group('Doe em dinheiro (CA-02)', () {
    testWidgets('valores sugeridos selecionam; "Outro valor" também', (
      tester,
    ) async {
      await openPage(tester);
      for (final label in [
        'R\$ 25',
        'R\$ 50',
        'R\$ 100',
        'R\$ 200',
        'Outro valor',
      ]) {
        expect(find.text(label), findsOneWidget, reason: label);
      }
      await tapVisible(tester, find.text('R\$ 100'));
      final chip = tester.widget<PaChoiceChip>(
        find.widgetWithText(PaChoiceChip, 'R\$ 100'),
      );
      expect(chip.selected, isTrue);
      final other = tester.widget<PaChoiceChip>(
        find.widgetWithText(PaChoiceChip, 'R\$ 50'),
      );
      expect(other.selected, isFalse);
    });

    testWidgets('"Copiar chave" copia a chave Pix e confirma em texto', (
      tester,
    ) async {
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map)['text'] as String;
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await openPage(tester);
      await tapVisible(tester, find.text('Copiar chave'));
      await tester.pumpAndSettle();
      expect(copied, 'ajudaproanimal@gmail.com');
      expect(find.text('Chave copiada.'), findsOneWidget);
    });
  });

  group('Aviso do Pix (CA-03, CA-04, CA-08, CA-09)', () {
    Future<void> openNotice(WidgetTester tester, {String? amount}) async {
      if (amount != null) await tapVisible(tester, find.text(amount));
      await tester.pumpAndSettle();
      await tapVisible(tester, find.text('Já fiz o Pix, avisar a equipe'));
    }

    testWidgets('o valor sugerido já vem preenchido e o envio grava pendente', (
      tester,
    ) async {
      final repo = InMemoryDonationRepository(clock: () => now);
      await openPage(tester, donations: repo);
      await openNotice(tester, amount: 'R\$ 50');
      expect(find.text('Avisar a equipe do Pix'), findsOneWidget);
      final amount = tester.widget<TextFormField>(
        textFieldLabeled('Valor doado (R\$)'),
      );
      expect(amount.controller!.text, '50,00');

      await type(tester, 'Seu nome', 'Doador Teste');
      await type(tester, 'Telefone ou WhatsApp', '16900000000');
      await tapVisible(
        tester,
        find.text('Autorizo divulgar meu nome na prestação de contas'),
      );
      await tapVisible(tester, find.text('Escolher arquivo'));
      tenSecondsLater();
      await tapVisible(tester, find.text('Enviar aviso'));

      expect(repo.submitted, hasLength(1));
      final d = repo.submitted.single;
      expect(d.type, DonationType.money);
      expect(d.method, 'Pix');
      expect(d.amountCents, 5000);
      expect(d.donorName, 'Doador Teste');
      expect(d.phone, '16900000000');
      expect(d.showName, isTrue);
      expect(d.status, DonationStatus.pending);
      // A janela fecha e a página confirma em texto.
      expect(find.text('Avisar a equipe do Pix'), findsNothing);
      expect(
        find.text('Aviso enviado. A equipe vai confirmar o recebimento.'),
        findsOneWidget,
      );
    });

    testWidgets('máscara do valor: dígitos entram pela direita', (
      tester,
    ) async {
      await openPage(tester);
      await openNotice(tester, amount: 'Outro valor');
      await type(tester, 'Valor doado (R\$)', '2575');
      final amount = tester.widget<TextFormField>(
        textFieldLabeled('Valor doado (R\$)'),
      );
      expect(amount.controller!.text, '25,75');
    });

    testWidgets('dados inválidos: erros em texto, nada gravado', (
      tester,
    ) async {
      final repo = InMemoryDonationRepository(clock: () => now);
      await openPage(tester, donations: repo);
      await openNotice(tester);
      tenSecondsLater();
      await tapVisible(tester, find.text('Enviar aviso'));
      expect(repo.submitCalls, 0);
      expect(find.textContaining('Informe um valor entre'), findsOneWidget);

      await type(tester, 'Valor doado (R\$)', '5000');
      await type(tester, 'Seu nome', 'A');
      await type(tester, 'Telefone ou WhatsApp', '123');
      await tapVisible(tester, find.text('Enviar aviso'));
      expect(find.text('Informe seu nome.'), findsOneWidget);
      expect(
        find.text('Informe um telefone com DDD, com 10 ou 11 números.'),
        findsOneWidget,
      );
      expect(repo.submitCalls, 0);
    });

    testWidgets('falha ao gravar mantém os dados e mostra o erro', (
      tester,
    ) async {
      final repo = InMemoryDonationRepository(clock: () => now)
        ..failNextSubmit = true;
      await openPage(tester, donations: repo);
      await openNotice(tester, amount: 'R\$ 25');
      await type(tester, 'Seu nome', 'Doador Teste');
      await type(tester, 'Telefone ou WhatsApp', '16900000000');
      await tapVisible(tester, find.text('Escolher arquivo'));
      tenSecondsLater();
      await tapVisible(tester, find.text('Enviar aviso'));
      expect(find.textContaining('Seus dados continuam aqui'), findsOneWidget);
      expect(find.text('Avisar a equipe do Pix'), findsOneWidget);

      await tapVisible(tester, find.text('Enviar aviso'));
      expect(repo.all, hasLength(1));
      expect(find.text('Avisar a equipe do Pix'), findsNothing);
    });

    testWidgets('preenchimento rápido demais finge sucesso sem gravar', (
      tester,
    ) async {
      final repo = InMemoryDonationRepository(clock: () => now);
      await openPage(tester, donations: repo);
      await openNotice(tester, amount: 'R\$ 25');
      await type(tester, 'Seu nome', 'Doador Teste');
      await type(tester, 'Telefone ou WhatsApp', '16900000000');
      await tapVisible(tester, find.text('Escolher arquivo'));
      await tapVisible(tester, find.text('Enviar aviso')); // sem passar 3 s
      expect(repo.submitCalls, 0);
      expect(find.text('Avisar a equipe do Pix'), findsNothing);
    });

    testWidgets('Cancelar fecha sem gravar', (tester) async {
      final repo = InMemoryDonationRepository(clock: () => now);
      await openPage(tester, donations: repo);
      await openNotice(tester);
      await tapVisible(tester, find.text('Cancelar'));
      expect(find.text('Avisar a equipe do Pix'), findsNothing);
      expect(repo.submitCalls, 0);
    });
  });

  group('Doe materiais (CA-05, CA-06, CA-07)', () {
    testWidgets(
      'a lista inicial mostra só os itens marcados, com selos em texto',
      (tester) async {
        await openPage(tester);
        for (final item in [
          'Ração para cães adultos',
          'Ração para filhotes',
          'Areia sanitária',
          'Cobertores e mantas',
        ]) {
          expect(find.text(item), findsOneWidget, reason: item);
        }
        expect(find.text('Vermífugo'), findsNothing);
        expect(find.text('Ração para gatos'), findsNothing);
        expect(find.text('Urgente'), findsOneWidget);
        expect(find.text('Em falta'), findsNWidgets(2));
        expect(find.text('Precisa'), findsOneWidget);
        expect(find.text('Quero doar'), findsNWidgets(4));
      },
    );

    testWidgets(
      '"Doar outro material" oferece todos os itens, sem campo livre',
      (tester) async {
        await openPage(tester);
        await tapVisible(tester, find.text('Doar outro material'));
        expect(find.text('Doar materiais'), findsOneWidget);
        for (final need in DonationDefaults.suggestedNeeds) {
          expect(
            find.descendant(
              of: find.byType(Dialog),
              matching: find.text(need.name),
            ),
            findsOneWidget,
            reason: need.name,
          );
        }
        // Sem campo para digitar o item: só os campos de quantidade, nome e telefone.
        expect(textFieldLabeled('Item'), findsNothing);
        expect(textFieldLabeled('Quantidade'), findsOneWidget);
        expect(textFieldLabeled('Seu nome'), findsOneWidget);
        expect(textFieldLabeled('Telefone ou WhatsApp'), findsOneWidget);
      },
    );

    testWidgets(
      '"Quero doar" já escolhe o item; envio grava item, quantidade e forma',
      (tester) async {
        final repo = InMemoryDonationRepository(clock: () => now);
        await openPage(tester, donations: repo);
        await tapVisible(
          tester,
          find.widgetWithText(PaButton, 'Quero doar').at(2),
        );
        final selected = tester
            .widgetList<PaChoiceChip>(find.byType(PaChoiceChip))
            .where((c) => c.selected)
            .map((c) => c.label)
            .toList();
        expect(selected, contains('Areia sanitária'));

        await type(tester, 'Quantidade', '3 caixas');
        await type(tester, 'Seu nome', 'Doador Teste');
        await type(tester, 'Telefone ou WhatsApp', '(16) 90000-0000');
        await tapVisible(tester, find.text('Retirada pela equipe'));
        tenSecondsLater();
        await tapVisible(tester, find.text('Enviar aviso'));

        final d = repo.submitted.single;
        expect(d.type, DonationType.materials);
        expect(d.itemName, 'Areia sanitária');
        expect(d.quantity, '3 caixas');
        expect(d.method, 'Retirada pela equipe');
        expect(d.status, DonationStatus.pending);
        expect(find.text('Doar materiais'), findsNothing);
      },
    );

    testWidgets('quantidade vazia não grava e mostra o erro', (tester) async {
      final repo = InMemoryDonationRepository(clock: () => now);
      await openPage(tester, donations: repo);
      await tapVisible(
        tester,
        find.widgetWithText(PaButton, 'Quero doar').first,
      );
      await type(tester, 'Seu nome', 'Doador Teste');
      await type(tester, 'Telefone ou WhatsApp', '16900000000');
      tenSecondsLater();
      await tapVisible(tester, find.text('Enviar aviso'));
      expect(find.textContaining('Informe a quantidade'), findsOneWidget);
      expect(repo.submitCalls, 0);
    });

    testWidgets('as formas de entrega acompanham a lista da ONG', (
      tester,
    ) async {
      final catalog = catalogWithSuggested();
      await catalog.saveOptions(
        const DonationOptions(
          paymentMethods: ['Pix'],
          deliveryOptions: ['Entrega em casa'],
        ),
      );
      await openPage(tester, catalog: catalog);
      await tapVisible(
        tester,
        find.widgetWithText(PaButton, 'Quero doar').first,
      );
      expect(find.text('Entrega em casa'), findsOneWidget);
      expect(find.text('Entrega no abrigo'), findsNothing);
    });
  });

  group('Estados da lista de itens', () {
    testWidgets('sem itens: aviso e "Doar outro material" desabilitado', (
      tester,
    ) async {
      await openPage(tester, catalog: InMemoryDonationCatalogRepository());
      expect(
        find.textContaining('ainda não informou os materiais'),
        findsOneWidget,
      );
      final button = tester.widget<PaButton>(
        find.widgetWithText(PaButton, 'Doar outro material'),
      );
      expect(button.onPressed, isNull);
    });

    testWidgets('erro de leitura oferece tentar de novo', (tester) async {
      final catalog = catalogWithSuggested()..failWatch = true;
      await openPage(tester, catalog: catalog);
      expect(
        find.text('Não foi possível carregar a lista de itens.'),
        findsOneWidget,
      );
      catalog.failWatch = false;
      await tapVisible(tester, find.text('Tentar novamente'));
      expect(find.text('Ração para cães adultos'), findsOneWidget);
    });

    testWidgets('item "Em estoque" também aparece, com o selo em texto', (
      tester,
    ) async {
      final catalog = InMemoryDonationCatalogRepository(
        needs: const [
          NewDonationNeed(
            name: 'Vermífugo',
            status: NeedStatus.inStock,
            featured: true,
          ),
        ],
      );
      await openPage(tester, catalog: catalog);
      expect(find.text('Vermífugo'), findsOneWidget);
      expect(find.text('Em estoque'), findsOneWidget);
    });
  });
}
