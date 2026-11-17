import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:proanimal/app/pro_animal_brand.dart';
import 'package:proanimal/design_system/catalog/pa_catalog_app.dart';
import 'package:proanimal/features/adoptions/models/adoption_request.dart';
import 'package:proanimal/features/adoptions/models/adoption_request_status.dart';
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
          location: '/animais',
          animals: withAnimals(),
        );
        expect(find.text('Mel'), findsNothing, reason: 'rascunho não aparece');
        expectNoHorizontalScroll(tester);
      });

      testWidgets('home vazia e com erro', (tester) async {
        await pumpApp(
          tester,
          size: size,
          signedIn: false,
          location: '/animais',
        );
        expectNoHorizontalScroll(tester);
        await pumpApp(
          tester,
          size: size,
          signedIn: false,
          location: '/animais',
          animals: InMemoryAnimalRepository()..failWatch = true,
        );
        expectNoHorizontalScroll(tester);
      });

      testWidgets('home com busca, filtros e nada encontrado (CA-30)', (
        tester,
      ) async {
        await pumpApp(
          tester,
          size: size,
          signedIn: false,
          location: '/animais',
          animals: withAnimals(),
        );
        expectNoHorizontalScroll(tester);
        await tester.enterText(find.byType(TextField).first, 'zebra');
        await tester.pumpAndSettle();
        expect(find.text('Nenhum animal encontrado'), findsOneWidget);
        expectNoHorizontalScroll(tester);
        if (size == phone) {
          await tester.tap(find.text('Filtros'));
          await tester.pumpAndSettle();
          expectNoHorizontalScroll(tester);
        }
      });

      testWidgets(
        'detalhe do animal com o formulário aberto e com erros (CA-30)',
        (tester) async {
          await pumpApp(
            tester,
            size: size,
            signedIn: false,
            animals: withAnimals(),
            location: '/animais/a1',
          );
          expectNoHorizontalScroll(tester);
          await reveal(tester, find.text('Quero adotar'));
          await tester.tap(find.text('Quero adotar'));
          await tester.pumpAndSettle();
          expectNoHorizontalScroll(tester);
          await reveal(tester, find.text('Enviar pedido'));
          await tester.tap(find.text('Enviar pedido'));
          await tester.pumpAndSettle();
          expect(find.text('Informe seu nome completo.'), findsOneWidget);
          expectNoHorizontalScroll(tester);
        },
      );

      testWidgets('animal não encontrado (CA-30)', (tester) async {
        await pumpApp(
          tester,
          size: size,
          signedIn: false,
          location: '/animais/nao-existe',
        );
        expect(find.text('Animal não encontrado'), findsOneWidget);
        expectNoHorizontalScroll(tester);
      });

      testWidgets('pedidos de adoção: lista e detalhe (CA-30)', (tester) async {
        final adoptions = InMemoryAdoptionRepository()
          ..seed(
            AdoptionRequest(
              id: 'a1_ana@exemplo.test',
              animalId: 'a1',
              name: 'Ana Teste de Sobrenome Muito Comprido Para Quebrar',
              phone: '16900000000',
              email: 'ana.com.um.endereco.muito.comprido@exemplo.test',
              message: 'Quero adotar. ' * 40,
              status: AdoptionRequestStatus.contacted,
              createdAt: DateTime(2026, 11, 8),
            ),
          );
        await pumpApp(
          tester,
          size: size,
          location: '/admin/pedidos',
          animals: withAnimals(),
          adoptions: adoptions,
        );
        expectNoHorizontalScroll(tester);
        await tester.tap(find.text('Ver pedido'));
        await tester.pumpAndSettle();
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
