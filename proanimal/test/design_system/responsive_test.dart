import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:proanimal/app/pro_animal_brand.dart';
import 'package:proanimal/design_system/catalog/pa_catalog_app.dart';
import 'package:proanimal/features/animals/models/animal_enums.dart';

import '../support/test_app.dart';

/// Páginas nas três larguras de validação: nenhuma exceção de layout (como
/// RenderFlex overflow) e nenhuma rolagem horizontal da página.
void main() {
  final sizes = {'360 px': phone, '768 px': tablet, '1280 px': desktop};
  final now = DateTime.now();

  void expectNoHorizontalScroll(WidgetTester tester) {
    final horizontal = find.byWidgetPredicate(
      (w) => w is SingleChildScrollView && w.scrollDirection == Axis.horizontal,
    );
    expect(horizontal, findsNothing);
    expect(tester.takeException(), isNull);
  }

  InMemoryAnimalRepository withAnimals() {
    final repo = InMemoryAnimalRepository()
      ..seed(
        completeAnimal(
          'a1',
          name: 'Um nome de animal bem comprido para testar a quebra de linha',
          status: AnimalStatus.published,
          publishedAt: now,
        ),
      )
      ..seed(completeAnimal('a2', name: 'Mel'))
      ..seed(
        completeAnimal(
          'a3',
          name: 'Rascunho incompleto',
        ).copyWith(species: null, photo: null),
      );
    return repo;
  }

  for (final entry in sizes.entries) {
    group('em ${entry.key}', () {
      final size = entry.value;

      testWidgets('home com animais publicados', (tester) async {
        await pumpApp(
          tester,
          size: size,
          signedIn: false,
          animals: withAnimals(),
        );
        expect(find.text('Mel'), findsNothing, reason: 'rascunho não aparece');
        expectNoHorizontalScroll(tester);
      });

      testWidgets('home vazia e com erro', (tester) async {
        await pumpApp(tester, size: size, signedIn: false);
        expectNoHorizontalScroll(tester);
        await pumpApp(
          tester,
          size: size,
          signedIn: false,
          animals: InMemoryAnimalRepository()..failWatch = true,
        );
        expectNoHorizontalScroll(tester);
      });

      testWidgets('login, com erro de senha', (tester) async {
        await pumpApp(tester, size: size, signedIn: false, location: '/entrar');
        expectNoHorizontalScroll(tester);
        await tester.enterText(textFieldLabeled('E-mail'), 'ana@exemplo.test');
        await tester.enterText(textFieldLabeled('Senha'), 'errada');
        await tester.tap(find.text('Entrar'));
        await tester.pumpAndSettle();
        expectNoHorizontalScroll(tester);
      });

      testWidgets('lista vazia e com animais', (tester) async {
        await pumpApp(tester, size: size, location: '/admin/animais');
        expectNoHorizontalScroll(tester);
        await pumpApp(
          tester,
          size: size,
          location: '/admin/animais',
          animals: withAnimals(),
        );
        expectNoHorizontalScroll(tester);
      });

      testWidgets('formulário novo, com erro e com foto', (tester) async {
        final env = await pumpApp(
          tester,
          size: size,
          location: '/admin/animais/novo',
          picker: FakePhotoPicker(fakeFile('thor.png')),
        );
        expectNoHorizontalScroll(tester);
        await tester.ensureVisible(find.text('Escolher foto'));
        await tester.tap(find.text('Escolher foto'));
        await tester.pumpAndSettle();
        env.picker.file = fakeFile('ficha.pdf');
        await tester.tap(find.text('Trocar foto'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Salvar rascunho').last);
        await tester.pumpAndSettle();
        expect(find.text('Informe o nome do animal.'), findsWidgets);
        expectNoHorizontalScroll(tester);
      });

      testWidgets(
        'formulário de animal publicado com erros e animal não encontrado',
        (tester) async {
          final repo = withAnimals();
          await pumpApp(
            tester,
            size: size,
            location: '/admin/animais/a1/editar',
            animals: repo,
          );
          await tester.enterText(textFieldLabeled('Descrição e história'), '');
          await tester.tap(find.text('Salvar alterações'));
          await tester.pumpAndSettle();
          expectNoHorizontalScroll(tester);

          await pumpApp(
            tester,
            size: size,
            location: '/admin/animais/xx/editar',
          );
          expectNoHorizontalScroll(tester);
        },
      );

      testWidgets('diálogos de publicar e retirar', (tester) async {
        final repo = withAnimals();
        await pumpApp(
          tester,
          size: size,
          location: '/admin/animais',
          animals: repo,
        );
        await tester.tap(find.text('Retirar publicação').first);
        await tester.pumpAndSettle();
        expectNoHorizontalScroll(tester);
        await tester.tap(find.text('Cancelar'));
        await tester.pumpAndSettle();
      });

      testWidgets('catálogo do design system', (tester) async {
        useScreen(tester, size);
        await tester.pumpWidget(const PaCatalogApp(brand: proAnimalBrand));
        // O catálogo mostra botões "processando", que animam para sempre.
        await tester.pump(const Duration(milliseconds: 500));
        expect(find.text('Catálogo do design system'), findsOneWidget);
        expectNoHorizontalScroll(tester);
      });
    });
  }
}
