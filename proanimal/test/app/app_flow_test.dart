import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:proanimal/app/pro_animal_brand.dart';
import 'package:proanimal/design_system/design_system.dart';
import 'package:proanimal/features/animals/state/animals_controller.dart';
import 'package:proanimal/features/home/home_page.dart';

import '../support/test_app.dart';

void main() {
  group('Home (RF-01)', () {
    testWidgets('mostra marca, botão Administração, título e frase (CA-01)', (
      tester,
    ) async {
      await pumpApp(tester);

      expect(find.byType(PaBrandMark), findsOneWidget);
      expect(find.text(proAnimalBrand.name), findsOneWidget);
      expect(find.text('Administração'), findsOneWidget);
      expect(find.text(HomePage.title), findsOneWidget);
      expect(find.text(HomePage.intro), findsOneWidget);
      // sem catálogo, cards, fotos ou links para páginas inexistentes
      expect(find.byType(Image), findsNothing);
      expect(find.text('Como ajudar'), findsNothing);
      expect(find.text('Sobre a ONG'), findsNothing);
      expect(find.byType(Card), findsNothing);
    });

    testWidgets('a marca leva à home (CA-02)', (tester) async {
      await pumpApp(tester, location: '/admin/animais');
      expect(currentPath(tester), '/admin/animais');

      await tester.tap(find.byType(PaBrandMark).first);
      await tester.pumpAndSettle();

      expect(currentPath(tester), '/');
      await tester.tap(find.byType(PaBrandMark));
      await tester.pumpAndSettle();
      expect(currentPath(tester), '/');
    });
  });

  group('Idioma', () {
    testWidgets('os textos padrão do Flutter estão em português', (
      tester,
    ) async {
      await pumpApp(tester);
      final context = tester.element(find.byType(Scaffold).first);
      expect(Localizations.localeOf(context), const Locale('pt', 'BR'));
      expect(MaterialLocalizations.of(context).backButtonTooltip, 'Voltar');
      expect(MaterialLocalizations.of(context).copyButtonLabel, 'Copiar');
    });
  });

  group('Administração (RF-02)', () {
    testWidgets('abre sem login e sem usuário (CA-03, CA-04)', (tester) async {
      await pumpApp(tester);
      await tester.tap(find.text('Administração'));
      await tester.pumpAndSettle();

      expect(currentPath(tester), '/admin/animais');
      expect(find.textContaining('Gestão'), findsOneWidget);
      expect(find.text('Animais'), findsWidgets);
      expect(find.text('Ver site público'), findsOneWidget);
      expect(find.textContaining('Administrador'), findsNothing);
      expect(find.textContaining('login', findRichText: true), findsNothing);
      expect(find.textContaining('Dashboard'), findsNothing);
    });

    testWidgets('/admin redireciona para a lista', (tester) async {
      await pumpApp(tester, location: '/admin');
      expect(currentPath(tester), '/admin/animais');
    });

    testWidgets('desktop tem menu lateral fixo (CA-05)', (tester) async {
      await pumpApp(tester, location: '/admin/animais');
      expect(find.byType(Drawer), findsNothing);
      expect(find.text('Ver site público'), findsOneWidget);
      expect(find.text('Menu'), findsNothing);
    });

    testWidgets('celular recolhe a navegação e abre por um controle (CA-05)', (
      tester,
    ) async {
      await pumpApp(tester, size: phone, location: '/admin/animais');
      expect(find.text('Ver site público'), findsNothing);

      await tester.tap(find.text('Menu'));
      await tester.pumpAndSettle();
      expect(find.text('Ver site público'), findsOneWidget);

      await tester.tap(find.text('Ver site público'));
      await tester.pumpAndSettle();
      expect(currentPath(tester), '/');
    });

    testWidgets('tablet (768 px) usa navegação recolhível', (tester) async {
      await pumpApp(tester, size: tablet, location: '/admin/animais');
      expect(find.text('Menu'), findsOneWidget);
    });

    testWidgets('aviso discreto de dados temporários (CA-18)', (tester) async {
      await pumpApp(tester, location: '/admin/animais');
      expect(find.textContaining('temporários'), findsOneWidget);
    });
  });

  group('Lista de animais (RF-03)', () {
    testWidgets('começa vazia, com a ação e sem busca (CA-06, CA-07)', (
      tester,
    ) async {
      await pumpApp(tester, location: '/admin/animais');

      expect(find.text('Nenhum animal cadastrado'), findsOneWidget);
      expect(find.text('Cadastrar animal'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
      expect(find.byType(TextFormField), findsNothing);
    });

    testWidgets('mostra o animal salvo e abre para editar (CA-09, CA-11)', (
      tester,
    ) async {
      await pumpApp(tester, location: '/admin/animais');
      await createAnimal(tester, 'Thor');

      expect(currentPath(tester), '/admin/animais');
      expect(find.text('Thor'), findsOneWidget);
      expect(find.text('Rascunho'), findsOneWidget);
      expect(find.text('Nenhum animal cadastrado'), findsNothing);

      await tester.tap(find.text('Editar'));
      await tester.pumpAndSettle();
      expect(currentPath(tester), startsWith('/admin/animais/animal-'));
      expect(currentPath(tester), endsWith('/editar'));

      await tester.enterText(textFieldLabeled('Nome do animal'), 'Thor Jr.');
      await tester.pump();
      await tester.tap(find.text('Salvar rascunho').last);
      await tester.pumpAndSettle();

      expect(find.text('Thor Jr.'), findsOneWidget);
      expect(find.text('Thor'), findsNothing);
      expect(find.text('Editar'), findsOneWidget, reason: 'sem duplicar');
    });

    testWidgets('celular lista em cartões e tablet também', (tester) async {
      for (final size in [phone, tablet]) {
        await pumpApp(tester, size: size, location: '/admin/animais');
        await createAnimal(tester, 'Mel');
        expect(find.text('Mel'), findsOneWidget);
        expect(find.text('Editar'), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('dados são preservados na navegação interna (CA-16)', (
      tester,
    ) async {
      final animals = AnimalsController();
      await pumpApp(tester, location: '/admin/animais', animals: animals);
      await createAnimal(tester, 'Luna');

      await tester.tap(find.text('Ver site público'));
      await tester.pumpAndSettle();
      expect(currentPath(tester), '/');
      await tester.tap(find.text('Administração'));
      await tester.pumpAndSettle();

      expect(find.text('Luna'), findsOneWidget);
      expect(animals.animals, hasLength(1));
    });

    testWidgets(
      'um app novo (como após atualizar a página) começa vazio (CA-17)',
      (tester) async {
        await pumpApp(tester, location: '/admin/animais');
        await createAnimal(tester, 'Luna');
        expect(find.text('Luna'), findsOneWidget);

        await tester.pumpWidget(const SizedBox());
        await pumpApp(tester, location: '/admin/animais');
        expect(find.text('Luna'), findsNothing);
        expect(find.text('Nenhum animal cadastrado'), findsOneWidget);
      },
    );
  });

  group('Rotas (RF-09)', () {
    testWidgets('acesso direto a cada destino (CA-20)', (tester) async {
      for (final path in [
        '/',
        '/admin',
        '/admin/animais',
        '/admin/animais/novo',
      ]) {
        await pumpApp(tester, location: path);
        expect(tester.takeException(), isNull, reason: path);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets(
      'edição de id inexistente mostra mensagem e volta à lista (CA-21)',
      (tester) async {
        await pumpApp(tester, location: '/admin/animais/inexistente/editar');

        expect(find.text('Não encontramos este animal'), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.tap(find.text('Voltar à lista'));
        await tester.pumpAndSettle();
        expect(currentPath(tester), '/admin/animais');
      },
    );

    testWidgets('endereço desconhecido mostra página não encontrada', (
      tester,
    ) async {
      await pumpApp(tester, location: '/nada-aqui');
      expect(find.text('Página não encontrada'), findsOneWidget);
    });

    testWidgets(
      'nenhum botão visível está desabilitado sem explicação (CA-22)',
      (tester) async {
        for (final path in ['/', '/admin/animais', '/admin/animais/novo']) {
          await pumpApp(tester, location: path);
          for (final type in [FilledButton, OutlinedButton, TextButton]) {
            final buttons = tester.widgetList(
              find.byWidgetPredicate((w) => w.runtimeType == type),
            );
            for (final b in buttons) {
              final onPressed = (b as ButtonStyleButton).onPressed;
              expect(onPressed, isNotNull, reason: '$type em $path');
            }
          }
          await tester.pumpWidget(const SizedBox());
        }
      },
    );
  });
}
