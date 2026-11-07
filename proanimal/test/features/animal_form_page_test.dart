import 'package:flutter_test/flutter_test.dart';
import 'package:proanimal/design_system/design_system.dart';
import 'package:proanimal/features/animals/models/photo_rules.dart';
import 'package:proanimal/features/animals/state/animals_controller.dart';

import '../support/test_app.dart';

void main() {
  const newPath = '/admin/animais/novo';

  group('Campos (RF-04)', () {
    testWidgets(
      'mostra todos os campos com rótulo e marca o que é interno (CA-08)',
      (tester) async {
        await pumpApp(tester, location: newPath);

        for (final label in [
          'Nome do animal',
          'Espécie',
          'Sexo',
          'Porte',
          'Faixa etária',
          'Idade estimada em anos',
          'Raça',
          'Localização pública',
          'Descrição e história',
          'Cuidados e características de convivência',
          'Fotos do animal',
          'Observações internas (não públicas)',
        ]) {
          expect(
            find.textContaining(label, findRichText: true),
            findsOneWidget,
            reason: label,
          );
        }
        expect(find.text('Interno · nunca aparece no site'), findsOneWidget);
        expect(find.text('Público · aparece no site'), findsNWidgets(3));
      },
    );

    testWidgets('só o nome é obrigatório', (tester) async {
      await pumpApp(tester, location: newPath);
      final required = tester
          .widgetList<PaTextField>(find.byType(PaTextField))
          .where((f) => f.isRequired);
      expect(required.map((f) => f.label), ['Nome do animal']);
    });
  });

  group('Salvar rascunho (RF-05)', () {
    testWidgets(
      'sem nome mostra erro, não adiciona e mantém o digitado (CA-10)',
      (tester) async {
        final animals = AnimalsController();
        await pumpApp(tester, location: newPath, animals: animals);
        await tester.enterText(textFieldLabeled('Raça'), 'SRD');
        await tester.pump();

        await tester.tap(find.text('Salvar rascunho').last);
        await tester.pumpAndSettle();

        expect(currentPath(tester), newPath);
        expect(find.text('Informe o nome do animal.'), findsWidgets);
        expect(
          find.textContaining('Não foi possível salvar.', findRichText: true),
          findsOneWidget,
        );
        expect(animals.animals, isEmpty);
        expect(find.text('SRD'), findsOneWidget);
      },
    );

    testWidgets('só com o nome salva e volta à lista (CA-09)', (tester) async {
      final animals = AnimalsController();
      await pumpApp(tester, location: newPath, animals: animals);
      await tester.enterText(textFieldLabeled('Nome do animal'), 'Pipoca');
      await tester.pump();
      await tester.tap(find.text('Salvar rascunho').last);
      await tester.pumpAndSettle();

      expect(currentPath(tester), '/admin/animais');
      expect(animals.animals.single.name, 'Pipoca');
      expect(find.textContaining('Rascunho de Pipoca salvo'), findsOneWidget);
    });
  });

  group('Fotos (RF-06)', () {
    testWidgets('prévia, imagem principal e remoção (CA-12)', (tester) async {
      final picker = FakePhotoPicker([fakeFile('a.jpg'), fakeFile('b.png')]);
      await pumpApp(tester, location: newPath, picker: picker);

      await tester.ensureVisible(find.text('Escolher fotos'));
      await tester.tap(find.text('Escolher fotos'));
      await tester.pumpAndSettle();

      expect(picker.calls, 1);
      expect(find.text('Principal'), findsOneWidget);
      expect(find.text('Imagem principal'), findsOneWidget);
      expect(find.text('Tornar principal'), findsOneWidget);

      await tester.tap(find.text('Tornar principal'));
      await tester.pumpAndSettle();
      expect(find.text('Principal'), findsOneWidget);
      expect(find.text('Tornar principal'), findsOneWidget);

      await tester.tap(find.byTooltip('Remover a.jpg'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Remover a.jpg'), findsNothing);
      expect(find.byTooltip('Remover b.png'), findsOneWidget);
    });

    testWidgets('arquivo fora dos limites é recusado com mensagem (CA-13)', (
      tester,
    ) async {
      final picker = FakePhotoPicker([
        fakeFile('ficha.pdf'),
        fakeFile('enorme.png', size: PhotoRules.maxBytes + 1),
      ]);
      await pumpApp(tester, location: newPath, picker: picker);

      await tester.ensureVisible(find.text('Escolher fotos'));
      await tester.tap(find.text('Escolher fotos'));
      await tester.pumpAndSettle();

      expect(find.textContaining('formato não aceito'), findsOneWidget);
      expect(find.textContaining('passa de 5 MB'), findsOneWidget);
      expect(find.text('Tornar principal'), findsNothing);
      expect(find.text('Principal'), findsNothing);
    });

    testWidgets('no limite de fotos o botão avisa o motivo', (tester) async {
      final picker = FakePhotoPicker([
        for (var i = 0; i < PhotoRules.maxCount; i++) fakeFile('f$i.jpg'),
      ]);
      await pumpApp(tester, location: newPath, picker: picker);
      await tester.ensureVisible(find.text('Escolher fotos'));
      await tester.tap(find.text('Escolher fotos'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Limite de 8 fotos atingido'), findsWidgets);
      final button = tester.widget<PaButton>(
        find.widgetWithText(PaButton, 'Escolher fotos'),
      );
      expect(button.onPressed, isNull);
      expect(button.disabledReason, isNotNull);
    });
  });

  group('Saída com alterações não salvas (RF-07)', () {
    Future<void> typeNameAndCancel(WidgetTester tester) async {
      await tester.enterText(textFieldLabeled('Nome do animal'), 'Bolt');
      await tester.pump();
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
    }

    testWidgets('sem alterações sai sem diálogo (CA-15)', (tester) async {
      await pumpApp(tester, location: newPath);
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();

      expect(find.text('Sair sem salvar?'), findsNothing);
      expect(currentPath(tester), '/admin/animais');
    });

    testWidgets('mostra as três ações (CA-14)', (tester) async {
      await pumpApp(tester, location: newPath);
      await typeNameAndCancel(tester);

      expect(find.text('Sair sem salvar?'), findsOneWidget);
      expect(find.text('Salvar rascunho e sair'), findsOneWidget);
      expect(find.text('Continuar editando'), findsOneWidget);
      expect(find.text('Descartar alterações'), findsOneWidget);
    });

    testWidgets('Continuar editando mantém o formulário (CA-14)', (
      tester,
    ) async {
      await pumpApp(tester, location: newPath);
      await typeNameAndCancel(tester);
      await tester.tap(find.text('Continuar editando'));
      await tester.pumpAndSettle();

      expect(currentPath(tester), newPath);
      expect(find.text('Bolt'), findsOneWidget);
    });

    testWidgets('Descartar sai sem salvar (CA-14)', (tester) async {
      final animals = AnimalsController();
      await pumpApp(tester, location: newPath, animals: animals);
      await typeNameAndCancel(tester);
      await tester.tap(find.text('Descartar alterações'));
      await tester.pumpAndSettle();

      expect(currentPath(tester), '/admin/animais');
      expect(animals.animals, isEmpty);
    });

    testWidgets('Salvar rascunho e sair salva e sai (CA-14)', (tester) async {
      final animals = AnimalsController();
      await pumpApp(tester, location: newPath, animals: animals);
      await typeNameAndCancel(tester);
      await tester.tap(find.text('Salvar rascunho e sair'));
      await tester.pumpAndSettle();

      expect(currentPath(tester), '/admin/animais');
      expect(animals.animals.single.name, 'Bolt');
    });

    testWidgets('a marca e o menu também passam pela confirmação (CA-14)', (
      tester,
    ) async {
      await pumpApp(tester, location: newPath);
      await tester.enterText(textFieldLabeled('Nome do animal'), 'Bolt');
      await tester.pump();

      await tester.tap(find.byType(PaBrandMark).first);
      await tester.pumpAndSettle();
      expect(find.text('Sair sem salvar?'), findsOneWidget);

      await tester.tap(find.text('Continuar editando'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ver site público'));
      await tester.pumpAndSettle();
      expect(find.text('Sair sem salvar?'), findsOneWidget);
      await tester.tap(find.text('Continuar editando'));
      await tester.pumpAndSettle();
      expect(currentPath(tester), newPath);
    });

    testWidgets('Salvar e sair sem nome mantém na tela com erro', (
      tester,
    ) async {
      await pumpApp(tester, location: newPath);
      await tester.enterText(textFieldLabeled('Raça'), 'SRD');
      await tester.pump();
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Salvar rascunho e sair'));
      await tester.pumpAndSettle();

      expect(currentPath(tester), newPath);
      expect(find.text('Informe o nome do animal.'), findsWidgets);
    });
  });

  group('Edição (RF-05)', () {
    testWidgets(
      'abre com os valores salvos e atualiza o mesmo registro (CA-11)',
      (tester) async {
        final animals = AnimalsController();
        final saved = animals.save(
          animals.createBlank().copyWith(name: 'Zeca', breed: 'SRD'),
        );
        await pumpApp(
          tester,
          location: '/admin/animais/${saved.id}/editar',
          animals: animals,
        );

        expect(find.text('Editar Zeca'), findsOneWidget);
        expect(find.text('SRD'), findsOneWidget);

        await tester.enterText(textFieldLabeled('Raça'), 'Labrador');
        await tester.pump();
        await tester.tap(find.text('Salvar rascunho').last);
        await tester.pumpAndSettle();

        expect(animals.animals, hasLength(1));
        expect(animals.byId(saved.id)!.breed, 'Labrador');
      },
    );
  });
}
