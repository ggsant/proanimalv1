import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:proanimal/app/pro_animal_brand.dart';
import 'package:proanimal/design_system/catalog/pa_catalog_app.dart';
import 'package:proanimal/features/animals/state/animals_controller.dart';

import '../support/test_app.dart';

/// Páginas nas três larguras de validação (CA-30): nenhuma exceção de layout
/// (como RenderFlex overflow) e nenhuma rolagem horizontal da página.
void main() {
  final sizes = {'360 px': phone, '768 px': tablet, '1280 px': desktop};

  void expectNoHorizontalScroll(WidgetTester tester) {
    final horizontal = find.byWidgetPredicate(
      (w) => w is SingleChildScrollView && w.scrollDirection == Axis.horizontal,
    );
    expect(horizontal, findsNothing);
    expect(tester.takeException(), isNull);
  }

  AnimalsController withAnimals() {
    final animals = AnimalsController();
    animals.save(
      animals.createBlank().copyWith(
        name: 'Um nome de animal bem comprido para testar quebra de linha',
      ),
    );
    animals.save(animals.createBlank().copyWith(name: 'Mel'));
    return animals;
  }

  for (final entry in sizes.entries) {
    group('em ${entry.key}', () {
      final size = entry.value;

      testWidgets('home', (tester) async {
        await pumpApp(tester, size: size);
        expectNoHorizontalScroll(tester);
      });

      testWidgets('lista vazia', (tester) async {
        await pumpApp(tester, size: size, location: '/admin/animais');
        expectNoHorizontalScroll(tester);
      });

      testWidgets('lista com animais', (tester) async {
        await pumpApp(
          tester,
          size: size,
          location: '/admin/animais',
          animals: withAnimals(),
        );
        expectNoHorizontalScroll(tester);
      });

      testWidgets('formulário com erro, fotos e mensagens', (tester) async {
        final picker = FakePhotoPicker([
          fakeFile('a.jpg'),
          fakeFile('b.png'),
          fakeFile('ficha.pdf'),
        ]);
        await pumpApp(
          tester,
          size: size,
          location: '/admin/animais/novo',
          picker: picker,
        );
        await tester.ensureVisible(find.text('Escolher fotos'));
        await tester.tap(find.text('Escolher fotos'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Salvar rascunho').last);
        await tester.pumpAndSettle();

        expect(find.textContaining('Informe o nome'), findsWidgets);
        expectNoHorizontalScroll(tester);
      });

      testWidgets('formulário de edição e animal não encontrado', (
        tester,
      ) async {
        final animals = withAnimals();
        await pumpApp(
          tester,
          size: size,
          location: '/admin/animais/${animals.animals.first.id}/editar',
          animals: animals,
        );
        expectNoHorizontalScroll(tester);

        await pumpApp(tester, size: size, location: '/admin/animais/xx/editar');
        expectNoHorizontalScroll(tester);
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
