import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:proanimal/app/pro_animal_brand.dart';
import 'package:proanimal/features/about/state/external_link_opener.dart';
import 'package:proanimal/design_system/design_system.dart';
import 'package:proanimal/features/about/about_content.dart';
import 'package:proanimal/features/about/pages/about_page.dart';

import '../support/test_app.dart';
import '../support/ui_helpers.dart';

/// Monta só a página, com áreas que têm links de teste (**não** são links
/// reais: os verdadeiros ainda não foram enviados pela responsável).
Future<void> pumpAboutWithLinks(
  WidgetTester tester,
  FakeExternalLinkOpener opener,
) async {
  useScreen(tester, desktop);
  await tester.pumpWidget(const SizedBox());
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => const AboutPage(
          volunteerAreas: [
            VolunteerArea(
              label: 'Limpeza',
              formUrl: 'https://forms.example/limpeza',
            ),
            VolunteerArea(
              label: 'Passeio',
              formUrl: 'https://forms.example/passeio',
            ),
            VolunteerArea(
              label: 'Mídias digitais',
              formUrl: 'https://forms.example/midias',
            ),
            VolunteerArea(
              label: 'Foto e filmagem',
              formUrl: 'https://forms.example/foto',
            ),
          ],
        ),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    Provider<ExternalLinkOpener>.value(
      value: opener,
      child: MaterialApp.router(
        theme: buildPaTheme(proAnimalBrand),
        routerConfig: router,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// Demanda 006: página Sobre a ONG (`/sobre`).
void main() {
  Future<TestEnv> openAbout(
    WidgetTester tester, {
    String location = '/sobre',
    Size size = desktop,
    bool signedIn = false,
  }) => pumpApp(tester, size: size, location: location, signedIn: signedIn);

  group('rota e aba (CA-01, CA-02)', () {
    testWidgets('CA-01 abre sem login, com cabeçalho e rodapé', (tester) async {
      await openAbout(tester);
      expect(currentPath(tester), '/sobre');
      expect(find.byType(AboutPage), findsOneWidget);
      expect(find.byType(PaPublicHeader), findsOneWidget);
      await tester.scrollUntilVisible(
        find.byType(PaPublicFooter),
        500,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.byType(PaPublicFooter), findsOneWidget);
    });

    testWidgets('CA-02 a aba leva à página, fica marcada e sem "Em breve"', (
      tester,
    ) async {
      await openAbout(tester, location: '/');
      await tester.tap(
        find.descendant(
          of: find.byType(PaPublicHeader),
          matching: find.text('Sobre a ONG'),
        ),
      );
      await tester.pumpAndSettle();
      expect(currentPath(tester), '/sobre');
      final header = tester.widget<PaPublicHeader>(find.byType(PaPublicHeader));
      final tab = header.tabs.singleWhere((t) => t.label == 'Sobre a ONG');
      expect(tab.selected, isTrue);
      expect(tab.hint, isNull);
      expect(tab.onPressed, isNotNull);
      expect(header.tabs.singleWhere((t) => t.selected), tab);
    });
  });

  group('conteúdo (CA-03 a CA-06)', () {
    testWidgets('CA-03 história e destaque', (tester) async {
      await openAbout(tester);
      expect(find.text('História ProAnimal'), findsOneWidget);
      expect(find.text('Conheça nosso propósito'), findsOneWidget);
      for (final p in AboutContent.historyParagraphs) {
        expect(find.text(p), findsOneWidget);
      }
      expect(find.text(AboutContent.highlight), findsOneWidget);
    });

    testWidgets('CA-04 três números com rótulos', (tester) async {
      await openAbout(tester);
      expect(find.text('Não compre, adote!'), findsOneWidget);
      expect(find.text('Veja quantas vidas já mudamos'), findsOneWidget);
      for (final n in const [
        ('+ de 1592', 'Animais resgatados'),
        ('+ de 37', 'Gatos adotados'),
        ('+ de 1498', 'Cães adotados'),
      ]) {
        expect(find.text(n.$1), findsOneWidget);
        expect(find.text(n.$2), findsOneWidget);
      }
    });

    testWidgets('CA-05 itens e botões de ajuda levam às páginas', (
      tester,
    ) async {
      await openAbout(tester);
      expect(find.text(AboutContent.helpTitle), findsOneWidget);
      for (final t in [
        'Tratamentos',
        'Medicamentos',
        'Abrigo',
        'Alimentação',
      ]) {
        expect(find.text(t), findsOneWidget);
      }
      await tapVisible(tester, find.widgetWithText(PaButton, 'Como ajudar'));
      expect(currentPath(tester), '/como-ajudar');

      await openAbout(tester);
      await tapVisible(
        tester,
        find.widgetWithText(PaButton, 'Ver prestação de contas'),
      );
      expect(currentPath(tester), '/prestacao-de-contas');
    });

    testWidgets('CA-06 quatro áreas, cada uma com um botão', (tester) async {
      await openAbout(tester);
      expect(find.text(AboutContent.volunteerTitle), findsOneWidget);
      for (final a in [
        'Limpeza',
        'Passeio',
        'Mídias digitais',
        'Foto e filmagem',
      ]) {
        expect(find.text('$a:'), findsOneWidget);
      }
      expect(find.widgetWithText(PaButton, 'Clique aqui'), findsNWidgets(4));
    });
  });

  group('formulários externos (CA-07, CA-08)', () {
    testWidgets('CA-08 sem link: botão desabilitado e "Em breve" em texto', (
      tester,
    ) async {
      final env = await openAbout(tester);
      final buttons = tester.widgetList<PaButton>(
        find.widgetWithText(PaButton, 'Clique aqui'),
      );
      expect(buttons.every((b) => b.onPressed == null), isTrue);
      expect(find.text('Em breve'), findsNWidgets(4));
      await tapVisible(
        tester,
        find.widgetWithText(PaButton, 'Clique aqui').first,
      );
      expect(env.linkOpener.opened, isEmpty);
    });

    testWidgets('CA-07 com link: abre o endereço da área tocada', (
      tester,
    ) async {
      final opener = FakeExternalLinkOpener();
      await pumpAboutWithLinks(tester, opener);
      await tapVisible(
        tester,
        find.widgetWithText(PaButton, 'Clique aqui').at(1),
      );
      expect(opener.opened, ['https://forms.example/passeio']);
      expect(find.text('Em breve'), findsNothing);
    });
  });

  group('responsivo e acessível (CA-10, CA-11)', () {
    for (final width in [320.0, 390.0, 768.0, 1440.0]) {
      testWidgets('CA-10 sem estouro em ${width.toInt()} px', (tester) async {
        await openAbout(tester, size: Size(width, 900));
        expect(tester.takeException(), isNull);
        final scrollables = tester.widgetList<Scrollable>(
          find.byType(Scrollable),
        );
        expect(
          scrollables.where((s) => s.axisDirection == AxisDirection.right),
          isEmpty,
        );
        final rightmost = tester.getRect(find.byType(AboutPage)).right;
        expect(rightmost, lessThanOrEqualTo(width));
      });
    }

    testWidgets('CA-11 teclado: Tab chega ao botão e Enter aciona', (
      tester,
    ) async {
      await openAbout(tester);
      String? focused() => FocusManager.instance.primaryFocus?.context
          ?.findAncestorWidgetOfExactType<PaButton>()
          ?.label;
      var steps = 0;
      while (focused() != 'Como ajudar' && steps++ < 80) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
      }
      expect(focused(), 'Como ajudar');
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(currentPath(tester), '/como-ajudar');
    });

    testWidgets('títulos são anunciados como cabeçalhos', (tester) async {
      await openAbout(tester);
      final handle = tester.ensureSemantics();
      for (final t in [
        'História ProAnimal',
        'Não compre, adote!',
        AboutContent.helpTitle,
        AboutContent.volunteerTitle,
      ]) {
        final node = tester.getSemantics(find.text(t));
        expect(node.flagsCollection.isHeader, isTrue, reason: t);
      }
      handle.dispose();
    });
  });
}
