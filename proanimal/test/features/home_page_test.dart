import 'dart:ui' as ui;
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:proanimal/features/home/public_info.dart';
import 'package:proanimal/design_system/design_system.dart';
import 'package:proanimal/features/about/about_content.dart';
import 'package:proanimal/features/animals/models/animal.dart';
import 'package:proanimal/features/animals/models/animal_enums.dart';
import 'package:proanimal/features/animals/state/published_animals_controller.dart';
import 'package:proanimal/features/animals/widgets/animal_list_items.dart';

import '../support/test_app.dart';

/// Home institucional (demanda 007): `/`.
void main() {
  final base = DateTime(2026, 11, 10);

  Animal published(
    String id,
    String name, {
    int day = 0,
    AnimalAvailability? availability = AnimalAvailability.available,
    AnimalStatus status = AnimalStatus.published,
    bool photo = true,
  }) {
    final a = completeAnimal(
      id,
      name: name,
      status: status,
      publishedAt: status == AnimalStatus.published
          ? base.add(Duration(days: day))
          : null,
    ).copyWith(availability: availability);
    return photo ? a : a.copyWith(photo: null);
  }

  InMemoryAnimalRepository repoWith(List<Animal> animals) {
    final repo = InMemoryAnimalRepository();
    for (final a in animals) {
      repo.seed(a);
    }
    return repo;
  }

  List<Animal> five() => [
    for (var i = 1; i <= 5; i++) published('a$i', 'Animal$i', day: i),
  ];

  Future<void> openHome(
    WidgetTester tester, {
    InMemoryAnimalRepository? animals,
    Size size = desktop,
    bool settle = true,
  }) => pumpApp(
    tester,
    signedIn: false,
    animals: animals ?? repoWith(five()),
    size: size,
    settle: settle,
  );

  Finder inHero(Finder f) =>
      find.descendant(of: find.byType(PaHeroBand), matching: f);

  Finder cardsOfAdopt() => find.byType(AnimalCatalogCard);

  Finder header() => find.byType(PaPublicHeader);
  Finder footer() => find.byType(PaPublicFooter);

  Future<void> showFooter(WidgetTester tester) => tester.scrollUntilVisible(
    footer(),
    400,
    scrollable: find
        .descendant(
          of: find.byType(CustomScrollView),
          matching: find.byType(Scrollable),
        )
        .first,
  );

  Future<void> tapText(WidgetTester tester, String text) async {
    final f = find.text(text);
    await reveal(tester, f);
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  group('Seções (RF-01, RF-02, RF-04, RF-07, RF-09)', () {
    testWidgets('abre sem login com todas as seções (CA-01)', (tester) async {
      await openHome(tester);
      expect(currentPath(tester), '/');
      for (final text in [
        'Grupo ProAnimal · São Carlos/SP · desde 2016',
        'Não compre, adote!',
        'Alguns de quem espera por um lar agora.',
        'Como você pode ajudar',
        'Nossa história',
        'Transparência',
        'Adote',
        'Doe',
        'Seja voluntário',
        'Conhecer a ONG',
        'Ver prestação de contas',
      ]) {
        await reveal(tester, find.text(text).first);
        expect(find.text(text), findsWidgets, reason: text);
      }
      expect(find.byType(PaStatBand), findsOneWidget);
      expect(footer(), findsOneWidget);
    });

    testWidgets('hero com selo, título e botões (CA-02)', (tester) async {
      await openHome(tester);
      expect(
        find.text(
          'Resgatamos, acolhemos e damos um novo rumo à vida dos peludos',
        ),
        findsOneWidget,
      );
      expect(
        find.textContaining('mantida por doações. Conheça quem espera'),
        findsOneWidget,
      );
      expect(inHero(find.text('Conhecer os animais')), findsOneWidget);
      await tester.tap(inHero(find.text('Como ajudar')));
      await tester.pumpAndSettle();
      expect(currentPath(tester), '/como-ajudar');
    });

    testWidgets('números vêm de AboutContent (CA-08)', (tester) async {
      await openHome(tester);
      final band = tester.widget<PaStatBand>(find.byType(PaStatBand));
      expect(band.items, hasLength(AboutContent.impactNumbers.length));
      for (final n in AboutContent.impactNumbers) {
        expect(find.text(n.value), findsOneWidget);
        expect(find.text(n.label.toLowerCase()), findsOneWidget);
      }
      expect(find.text('+ de 1592'), findsOneWidget);
    });
  });

  group('Animais (RF-03, RF-05, RF-06)', () {
    testWidgets('5 Disponível: 3 no hero e 4 em adote; abre o animal (CA-03)', (
      tester,
    ) async {
      await openHome(tester);
      expect(find.byType(PaArchPhotoCard), findsNWidgets(3));
      expect(cardsOfAdopt(), findsNWidgets(4));
      // Mais recentes primeiro.
      final hero = tester
          .widgetList<PaArchPhotoCard>(find.byType(PaArchPhotoCard))
          .map((c) => c.label)
          .toList();
      expect(hero, ['Animal5', 'Animal4', 'Animal3']);
      await tester.tap(find.byType(PaArchPhotoCard).first);
      await tester.pumpAndSettle();
      expect(currentPath(tester), '/animais/a5');
    });

    testWidgets('card da seção adote abre o animal (CA-03)', (tester) async {
      await openHome(tester);
      await reveal(tester, cardsOfAdopt().first);
      await tester.tap(cardsOfAdopt().first);
      await tester.pumpAndSettle();
      expect(currentPath(tester), '/animais/a5');
    });

    testWidgets('2 animais: 2 cartões em cada área (CA-04)', (tester) async {
      await openHome(
        tester,
        animals: repoWith([published('a1', 'Um'), published('a2', 'Dois')]),
      );
      expect(find.byType(PaArchPhotoCard), findsNWidgets(2));
      expect(cardsOfAdopt(), findsNWidgets(2));
      expect(tester.takeException(), isNull);
    });

    testWidgets('só Disponível e publicados aparecem (CA-05)', (tester) async {
      await openHome(
        tester,
        animals: repoWith([
          published('a1', 'Livre'),
          published(
            'a2',
            'Avaliando',
            availability: AnimalAvailability.underEvaluation,
          ),
          published(
            'a3',
            'Reservado',
            availability: AnimalAvailability.reserved,
          ),
          published('a4', 'Rascunho', status: AnimalStatus.draft),
        ]),
      );
      expect(find.byType(PaArchPhotoCard), findsOneWidget);
      expect(cardsOfAdopt(), findsOneWidget);
      for (final name in ['Avaliando', 'Reservado', 'Rascunho']) {
        expect(find.text(name), findsNothing, reason: name);
      }
    });

    test('featured: Disponível, mais recente primeiro, sem data por último '
        '(CA-05)', () {
      final list = featuredAnimals([
        published('a', 'Antigo', day: 1),
        published('b', 'Novo', day: 9),
        published('c', 'Reservado', availability: AnimalAvailability.reserved),
        published('d', 'Sem data').copyWith(publishedAt: null),
        published('e', 'Sem disponibilidade', availability: null),
      ]);
      expect(list.map((a) => a.id), ['b', 'a', 'd']);
    });

    testWidgets('nenhum Disponível: some a seção e o resto fica (CA-06)', (
      tester,
    ) async {
      await openHome(
        tester,
        animals: repoWith([
          published(
            'a1',
            'Reservado',
            availability: AnimalAvailability.reserved,
          ),
        ]),
      );
      expect(find.byType(PaArchPhotoCard), findsNothing);
      expect(cardsOfAdopt(), findsNothing);
      expect(find.text('Não compre, adote!'), findsNothing);
      expect(find.byType(PaHeroBand), findsOneWidget);
      expect(find.byType(PaStatBand), findsOneWidget);
      await reveal(tester, find.text('Transparência'));
      expect(find.text('Transparência'), findsOneWidget);
      expect(find.text('Como você pode ajudar'), findsOneWidget);
    });

    testWidgets('sem foto mostra o espaço reservado (CA-16)', (tester) async {
      await openHome(
        tester,
        animals: repoWith([published('a1', 'Sem foto', photo: false)]),
      );
      expect(find.byType(PaArchPhotoCard), findsOneWidget);
      expect(find.byType(Image), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('carregando mostra esqueletos (CA-07)', (tester) async {
      final repo = repoWith(five())..watchGate = Completer<void>();
      await openHome(tester, animals: repo, settle: false);
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.byType(PaSkeleton), findsWidgets);
      expect(cardsOfAdopt(), findsNothing);
      repo.watchGate!.complete();
      await tester.pumpAndSettle();
      expect(cardsOfAdopt(), findsNWidgets(4));
    });

    testWidgets(
      'erro mostra a mensagem e "Tentar novamente" recarrega (CA-07)',
      (tester) async {
        final repo = repoWith(five())..failWatch = true;
        await openHome(tester, animals: repo);
        await reveal(tester, find.text('Não foi possível carregar os animais'));
        expect(
          find.text('Não foi possível carregar os animais'),
          findsOneWidget,
        );
        expect(find.byType(PaStatBand), findsOneWidget);
        repo.failWatch = false;
        await tester.tap(find.text('Tentar novamente'));
        await tester.pumpAndSettle();
        expect(cardsOfAdopt(), findsNWidgets(4));
      },
    );
  });

  group('Navegação (RF-02, RF-05, RF-07, RF-09, RF-10, RF-11)', () {
    testWidgets('Conhecer os animais e Ver todos abrem /animais (CA-09)', (
      tester,
    ) async {
      await openHome(tester);
      await tester.tap(inHero(find.text('Conhecer os animais')));
      await tester.pumpAndSettle();
      expect(currentPath(tester), '/animais');
      expect(find.byType(PaSearchField), findsOneWidget);

      await openHome(tester);
      await tapText(tester, 'Ver todos os animais');
      expect(currentPath(tester), '/animais');
    });

    testWidgets('links dos cartões numerados (CA-10)', (tester) async {
      for (final (link, path) in [
        ('Ver animais', '/animais'),
        ('Como doar', '/como-ajudar'),
        ('Escolher uma área', '/sobre'),
      ]) {
        await openHome(tester);
        await tapText(tester, link);
        expect(currentPath(tester), path, reason: link);
      }
    });

    testWidgets('história e transparência (CA-11)', (tester) async {
      await openHome(tester);
      await tapText(tester, 'Conhecer a ONG');
      expect(currentPath(tester), '/sobre');
      await openHome(tester);
      await tapText(tester, 'Ver prestação de contas');
      expect(currentPath(tester), '/prestacao-de-contas');
    });

    testWidgets('cabeçalho: Início ativo e Fale conosco é um botão (CA-12)', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await openHome(tester);
      final inicio = tester.getSemantics(
        find.descendant(
          of: header(),
          matching: find.widgetWithText(PaTappable, 'Início'),
        ),
      );
      expect(inicio.flagsCollection.isSelected, ui.Tristate.isTrue);
      final animais = tester.getSemantics(
        find.descendant(
          of: header(),
          matching: find.widgetWithText(PaTappable, 'Animais'),
        ),
      );
      expect(animais.flagsCollection.isSelected, ui.Tristate.isFalse);
      expect(
        find.descendant(
          of: header(),
          matching: find.widgetWithText(PaTappable, 'Fale conosco'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: header(), matching: find.text('· Em breve')),
        findsNothing,
      );
      handle.dispose();
    });

    testWidgets('Animais fica ativa em /animais e no detalhe (CA-12)', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      for (final location in ['/animais', '/animais/a1']) {
        await pumpApp(
          tester,
          signedIn: false,
          animals: repoWith(five()),
          location: location,
        );
        final node = tester.getSemantics(
          find.descendant(
            of: header(),
            matching: find.widgetWithText(PaTappable, 'Animais'),
          ),
        );
        expect(node.flagsCollection.isSelected, ui.Tristate.isTrue);
      }
      handle.dispose();
    });

    testWidgets('a marca volta à home e Início abre /', (tester) async {
      await pumpApp(
        tester,
        signedIn: false,
        animals: repoWith(five()),
        location: '/sobre',
      );
      await tester.tap(
        find.descendant(of: header(), matching: find.text('Início')),
      );
      await tester.pumpAndSettle();
      expect(currentPath(tester), '/');
    });

    testWidgets('rodapé com os 5 links (CA-13)', (tester) async {
      await openHome(tester);
      await showFooter(tester);
      Finder inFooter(String t) =>
          find.descendant(of: footer(), matching: find.text(t));
      for (final (label, path) in [
        ('Animais', '/animais'),
        ('Prestação de contas', '/prestacao-de-contas'),
        ('Como ajudar', '/como-ajudar'),
        ('Sobre a ONG', '/sobre'),
      ]) {
        await openHome(tester);
        await showFooter(tester);
        await reveal(tester, inFooter(label));
        await tester.tap(inFooter(label));
        await tester.pumpAndSettle();
        expect(currentPath(tester), path, reason: label);
      }
    });

    testWidgets('Fale conosco abre o WhatsApp sem sair da página', (
      tester,
    ) async {
      final opener = FakeExternalLinkOpener();
      await pumpApp(
        tester,
        signedIn: false,
        animals: repoWith(five()),
        linkOpener: opener,
      );
      await tester.tap(
        find.descendant(of: header(), matching: find.text('Fale conosco')),
      );
      await tester.pumpAndSettle();
      await showFooter(tester);
      final inFooter = find.descendant(
        of: footer(),
        matching: find.text('Fale conosco'),
      );
      await reveal(tester, inFooter);
      await tester.tap(inFooter);
      await tester.pumpAndSettle();
      expect(opener.opened, [PublicInfo.whatsappUrl, PublicInfo.whatsappUrl]);
      expect(currentPath(tester), '/');
    });
  });

  group('Responsividade e teclado (RF-12)', () {
    for (final width in [320.0, 390.0, 768.0, 1440.0]) {
      testWidgets('${width.toInt()} px sem estouro nem rolagem horizontal '
          '(CA-14)', (tester) async {
        await openHome(tester, size: Size(width, 800));
        expect(tester.getSize(find.byType(PaHeroBand)).width, width);
        final scroll = find.byType(CustomScrollView);
        final position = tester.state<ScrollableState>(
          find.descendant(of: scroll, matching: find.byType(Scrollable)).first,
        );
        while (position.position.pixels < position.position.maxScrollExtent) {
          position.position.jumpTo(
            (position.position.pixels + 600).clamp(
              0,
              position.position.maxScrollExtent,
            ),
          );
          await tester.pump();
        }
        expect(tester.takeException(), isNull);
        expect(
          find.byWidgetPredicate(
            (w) =>
                w is SingleChildScrollView &&
                w.scrollDirection == Axis.horizontal,
          ),
          findsNothing,
        );
      });
    }

    testWidgets('no celular o hero empilha: cartões abaixo do texto (CA-14)', (
      tester,
    ) async {
      await openHome(tester, size: phone);
      final title = tester.getTopLeft(find.text('Conhecer os animais')).dy;
      final arch = tester.getTopLeft(find.byType(PaArchPhotoCard).first).dy;
      expect(arch, greaterThan(title));
    });

    testWidgets('teclado: Tab chega ao cartão do hero e Enter abre (CA-15)', (
      tester,
    ) async {
      await openHome(tester);
      final reached = await tabUntilFocusInside(
        tester,
        (c) => c.findAncestorWidgetOfExactType<PaArchPhotoCard>() != null,
      );
      expect(reached, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(currentPath(tester), startsWith('/animais/'));
    });

    testWidgets('teclado: Tab chega ao link de um cartão numerado (CA-15)', (
      tester,
    ) async {
      await openHome(tester);
      final reached = await tabUntilFocusInside(
        tester,
        (c) => c.findAncestorWidgetOfExactType<PaNumberedCard>() != null,
        limit: 80,
      );
      expect(reached, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(currentPath(tester), '/animais');
    });
  });
}
