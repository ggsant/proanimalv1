import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:proanimal/design_system/design_system.dart';
import 'package:proanimal/features/animals/models/animal.dart';
import 'package:proanimal/features/animals/models/animal_enums.dart';
import 'package:proanimal/features/animals/widgets/animal_list_items.dart';

import '../support/test_app.dart';

void main() {
  final now = DateTime.now();

  Animal published(String id, String name, {Animal Function(Animal)? edit}) {
    final base = completeAnimal(
      id,
      name: name,
      status: AnimalStatus.published,
      publishedAt: now,
    );
    return edit == null ? base : edit(base);
  }

  InMemoryAnimalRepository threeAnimals() => InMemoryAnimalRepository()
    ..seed(
      published(
        'a1',
        'Thor',
        edit: (a) =>
            a.copyWith(breed: 'Pastor alemão', publicLocation: 'São Carlos'),
      ),
    )
    ..seed(
      published(
        'a2',
        'Mel',
        edit: (a) => a.copyWith(
          species: AnimalSpecies.cat,
          sex: AnimalSex.female,
          size: AnimalSize.small,
          ageGroup: AnimalAgeGroup.puppy,
          breed: 'Siamês',
          publicLocation: 'Araraquara',
        ),
      ),
    )
    ..seed(
      published(
        'a3',
        'Bob',
        edit: (a) => a.copyWith(
          size: AnimalSize.medium,
          ageGroup: AnimalAgeGroup.senior,
          breed: 'SRD',
          publicLocation: 'Ibaté',
        ),
      ),
    );

  Finder searchInput() => find.descendant(
    of: find.byType(PaSearchField),
    matching: find.byType(TextField),
  );
  Finder chip(String label) => find.widgetWithText(PaChoiceChip, label);

  Future<void> search(WidgetTester tester, String text) async {
    await tester.enterText(searchInput(), text);
    await tester.pumpAndSettle();
  }

  List<String> shownNames(WidgetTester tester) => tester
      .widgetList<AnimalCatalogCard>(find.byType(AnimalCatalogCard))
      .map((c) => c.animal.name)
      .toList();

  group('Cabeçalho e rodapé (RF-01, RF-02)', () {
    testWidgets(
      'abas Animais, Como ajudar e Sobre a ONG; Animais é a atual (CA-01)',
      (tester) async {
        await pumpApp(
          tester,
          signedIn: false,
          location: '/animais',
          animals: threeAnimals(),
        );
        final header = find.byType(PaPublicHeader);
        expect(
          find.descendant(of: header, matching: find.text('Animais')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: header, matching: find.text('Como ajudar')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: header, matching: find.text('Sobre a ONG')),
          findsOneWidget,
        );
        final handle = tester.ensureSemantics();
        final node = tester.getSemantics(
          find.widgetWithText(PaTappable, 'Animais'),
        );
        expect(node.label, 'Animais');
        expect(node.flagsCollection.isSelected, ui.Tristate.isTrue);
        expect(node.flagsCollection.isButton, isTrue);
        handle.dispose();
      },
    );

    testWidgets(
      'Sobre a ONG e Como ajudar levam às suas páginas, sem "Em breve" (demandas 004 e 006)',
      (tester) async {
        await pumpApp(
          tester,
          signedIn: false,
          location: '/animais',
          animals: threeAnimals(),
        );
        // Só "Fale conosco" (sem página) segue "Em breve" no cabeçalho.
        expect(find.text('· Em breve'), findsOneWidget);
        await tester.tap(
          find.descendant(
            of: find.byType(PaPublicHeader),
            matching: find.text('Sobre a ONG'),
          ),
        );
        await tester.pumpAndSettle();
        expect(currentPath(tester), '/sobre');
        await tester.tap(
          find.descendant(
            of: find.byType(PaPublicHeader),
            matching: find.text('Como ajudar'),
          ),
        );
        await tester.pumpAndSettle();
        expect(currentPath(tester), '/como-ajudar');
      },
    );

    testWidgets('a aba Animais leva à lista (CA-03)', (tester) async {
      await pumpApp(
        tester,
        signedIn: false,
        animals: threeAnimals(),
        location: '/animais/a1',
      );
      expect(currentPath(tester), '/animais/a1');
      await tester.tap(
        find.descendant(
          of: find.byType(PaPublicHeader),
          matching: find.text('Animais'),
        ),
      );
      await tester.pumpAndSettle();
      expect(currentPath(tester), '/animais');
    });

    testWidgets(
      'rodapé com as informações do grupo e os links das páginas (CA-04)',
      (tester) async {
        await pumpApp(
          tester,
          signedIn: false,
          location: '/animais',
          animals: threeAnimals(),
        );
        final footer = find.byType(PaPublicFooter);
        await tester.scrollUntilVisible(
          footer,
          300,
          scrollable: find
              .descendant(
                of: find.byType(CustomScrollView),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        expect(footer, findsOneWidget);
        expect(
          find.descendant(
            of: footer,
            matching: find.text('Grupo ProAnimal de São Carlos'),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(of: footer, matching: find.textContaining('adoção')),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: footer,
            matching: find.text('Contato: proanimalsaocarlos@gmail.com'),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: footer,
            matching: find.text('Instagram: @proanimalsaocarlos'),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: footer,
            matching: find.text('CNPJ: 42.403.496/0001-94'),
          ),
          findsOneWidget,
        );
        for (final link in [
          'Animais',
          'Prestação de contas',
          'Como ajudar',
          'Sobre a ONG',
        ]) {
          expect(
            find.descendant(of: footer, matching: find.text(link)),
            findsOneWidget,
            reason: link,
          );
        }
        // Sem página: texto com o aviso, não um link.
        expect(
          find.descendant(
            of: footer,
            matching: find.text('Fale conosco · Em breve'),
          ),
          findsOneWidget,
        );
      },
    );
  });

  group('Busca (RF-03)', () {
    testWidgets(
      'por nome, raça e cidade, sem diferenciar acento nem maiúsculas (CA-05)',
      (tester) async {
        await pumpApp(
          tester,
          signedIn: false,
          location: '/animais',
          animals: threeAnimals(),
        );
        await search(tester, 'THOR');
        expect(shownNames(tester), ['Thor']);
        await search(tester, 'siames');
        expect(shownNames(tester), ['Mel']);
        await search(tester, 'sao carlos');
        expect(shownNames(tester), ['Thor']);
        await search(tester, 'IBATÉ');
        expect(shownNames(tester), ['Bob']);
        await search(tester, '');
        expect(shownNames(tester), hasLength(3));
      },
    );

    testWidgets('o botão "Limpar busca" apaga o texto', (tester) async {
      await pumpApp(
        tester,
        signedIn: false,
        location: '/animais',
        animals: threeAnimals(),
      );
      await search(tester, 'mel');
      expect(shownNames(tester), ['Mel']);
      await tester.tap(find.byTooltip('Limpar busca'));
      await tester.pumpAndSettle();
      expect(shownNames(tester), hasLength(3));
    });
  });

  group('Filtros (RF-04)', () {
    testWidgets(
      'espécie, porte, sexo e idade; tocar de novo desmarca (CA-06)',
      (tester) async {
        await pumpApp(
          tester,
          signedIn: false,
          location: '/animais',
          animals: threeAnimals(),
        );
        await tester.tap(chip('Gato'));
        await tester.pumpAndSettle();
        expect(shownNames(tester), ['Mel']);
        await tester.tap(chip('Gato'));
        await tester.pumpAndSettle();
        expect(shownNames(tester), hasLength(3));

        await tester.tap(chip('Médio'));
        await tester.pumpAndSettle();
        expect(shownNames(tester), ['Bob']);
        await tester.tap(chip('Médio'));
        await tester.tap(chip('Fêmea'));
        await tester.pumpAndSettle();
        expect(shownNames(tester), ['Mel']);
        await tester.tap(chip('Fêmea'));
        await tester.tap(chip('Idoso'));
        await tester.pumpAndSettle();
        expect(shownNames(tester), ['Bob']);
      },
    );

    testWidgets(
      'combinam entre si e com a busca; "Limpar filtros" restaura (CA-07)',
      (tester) async {
        await pumpApp(
          tester,
          signedIn: false,
          location: '/animais',
          animals: threeAnimals(),
        );
        await tester.tap(chip('Cão'));
        await tester.pumpAndSettle();
        expect(shownNames(tester), ['Thor', 'Bob']);
        await search(tester, 'srd');
        expect(shownNames(tester), ['Bob']);
        await tester.tap(chip('Gato'));
        await tester.pumpAndSettle();
        expect(find.byType(AnimalCatalogCard), findsNothing);
        await tester.tap(find.text('Limpar filtros'));
        await tester.pumpAndSettle();
        expect(shownNames(tester), hasLength(3));
        expect(
          tester.widget<TextField>(searchInput()).controller!.text,
          isEmpty,
          reason: 'limpar também apaga a busca',
        );
      },
    );

    testWidgets(
      'no celular os filtros ficam num painel aberto por "Filtros" (CA-08)',
      (tester) async {
        await pumpApp(
          tester,
          size: phone,
          signedIn: false,
          location: '/animais',
          animals: threeAnimals(),
        );
        expect(chip('Gato'), findsNothing);
        await tester.tap(find.text('Filtros'));
        await tester.pumpAndSettle();
        expect(chip('Gato'), findsOneWidget);
        await tester.tap(chip('Gato'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Fechar'));
        await tester.pumpAndSettle();
        expect(chip('Gato'), findsNothing);
        expect(find.text('Filtros (1)'), findsOneWidget);
        expect(shownNames(tester), ['Mel']);
      },
    );

    testWidgets(
      'em 768 e 1280 px os filtros ficam visíveis na página (CA-08)',
      (tester) async {
        for (final size in [tablet, desktop]) {
          await pumpApp(
            tester,
            size: size,
            signedIn: false,
            location: '/animais',
            animals: threeAnimals(),
          );
          expect(chip('Gato'), findsOneWidget);
          expect(find.text('Filtros'), findsNothing);
        }
      },
    );
  });

  group('Resultado vazio (RF-05)', () {
    testWidgets('nada encontrado mostra a mensagem e limpa tudo (CA-09)', (
      tester,
    ) async {
      await pumpApp(
        tester,
        signedIn: false,
        location: '/animais',
        animals: threeAnimals(),
      );
      await search(tester, 'zebra');
      expect(find.text('Nenhum animal encontrado'), findsOneWidget);
      await reveal(tester, find.text('Limpar busca e filtros'));
      await tester.tap(find.text('Limpar busca e filtros'));
      await tester.pumpAndSettle();
      expect(find.text('Nenhum animal encontrado'), findsNothing);
      expect(shownNames(tester), hasLength(3));
    });

    testWidgets(
      'sem animais publicados mantém a mensagem do catálogo vazio e esconde a busca (CA-09)',
      (tester) async {
        await pumpApp(tester, signedIn: false, location: '/animais');
        expect(find.text('Nenhum animal no catálogo agora'), findsOneWidget);
        expect(find.byType(PaSearchField), findsNothing);
      },
    );
  });

  group('Card abre o animal (RF-06)', () {
    testWidgets('clique abre /animais/:id do animal (CA-10)', (tester) async {
      await pumpApp(
        tester,
        signedIn: false,
        location: '/animais',
        animals: threeAnimals(),
      );
      await reveal(tester, find.text('Mel'));
      await tester.tap(find.text('Mel'));
      await tester.pumpAndSettle();
      expect(currentPath(tester), '/animais/a2');
      expect(find.text('A história de Mel'), findsOneWidget);
    });

    testWidgets('teclado: Tab chega ao card e Enter abre (CA-10)', (
      tester,
    ) async {
      await pumpApp(
        tester,
        signedIn: false,
        location: '/animais',
        animals: threeAnimals(),
      );
      final reached = await tabUntilFocusInside(
        tester,
        (c) => c.findAncestorWidgetOfExactType<AnimalCatalogCard>() != null,
      );
      expect(reached, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(currentPath(tester), startsWith('/animais/'));
    });

    testWidgets(
      'o card é um único controle com o resumo lido por leitor de tela',
      (tester) async {
        final handle = tester.ensureSemantics();
        await pumpApp(
          tester,
          signedIn: false,
          location: '/animais',
          animals: threeAnimals(),
        );
        expect(
          find.bySemanticsLabel(RegExp('^Mel\\. .*Disponível')),
          findsOneWidget,
        );
        handle.dispose();
      },
    );
  });
}
