import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:proanimal/design_system/design_system.dart';
import 'package:proanimal/features/animals/models/animal_enums.dart';
import 'package:proanimal/features/animals/models/photo_rules.dart';

import '../support/test_app.dart';

void main() {
  const newPath = '/admin/animais/novo';

  group('Campos (RF-04, RF-06)', () {
    testWidgets(
      'mostra todos os campos com rótulo, inclusive Disponibilidade e Foto (CA-16)',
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
          'Disponibilidade',
          'Descrição e história',
          'Cuidados e características de convivência',
          'Foto do animal',
          'Observações internas (não públicas)',
        ]) {
          expect(
            find.textContaining(label, findRichText: true),
            findsOneWidget,
            reason: label,
          );
        }
        for (final option in AnimalAvailability.values) {
          expect(find.text(option.label), findsOneWidget, reason: option.label);
        }
        expect(find.text('Interno · nunca aparece no site'), findsOneWidget);
        expect(find.text('Público · aparece no site'), findsNWidgets(3));
      },
    );

    testWidgets(
      'o formulário não tem botão de publicar (a ação fica na listagem)',
      (tester) async {
        await pumpApp(tester, location: newPath);
        expect(find.widgetWithText(PaButton, 'Publicar'), findsNothing);
      },
    );

    testWidgets('só o nome é obrigatório para salvar rascunho', (tester) async {
      await pumpApp(tester, location: newPath);
      final required = tester
          .widgetList<PaTextField>(find.byType(PaTextField))
          .where((f) => f.isRequired);
      expect(required.map((f) => f.label), ['Nome do animal']);
    });
  });

  group('Salvar rascunho (RF-04)', () {
    testWidgets('só com o nome salva como rascunho e volta à lista (CA-11)', (
      tester,
    ) async {
      final env = await pumpApp(tester, location: newPath);
      await tester.enterText(textFieldLabeled('Nome do animal'), 'Pipoca');
      await tester.pump();
      await tester.tap(find.text('Salvar rascunho').last);
      await tester.pumpAndSettle();

      expect(currentPath(tester), '/admin/animais');
      final saved = env.animals.all.single;
      expect(saved.name, 'Pipoca');
      expect(saved.status, AnimalStatus.draft);
      expect(find.textContaining('Rascunho de Pipoca salvo'), findsOneWidget);
    });

    testWidgets('sem nome mostra erro, não grava e mantém o digitado', (
      tester,
    ) async {
      final env = await pumpApp(tester, location: newPath);
      await tester.enterText(textFieldLabeled('Raça'), 'SRD');
      await tester.pump();
      await tester.tap(find.text('Salvar rascunho').last);
      await tester.pumpAndSettle();

      expect(currentPath(tester), newPath);
      expect(find.text('Informe o nome do animal.'), findsWidgets);
      expect(env.animals.all, isEmpty);
      expect(find.text('SRD'), findsOneWidget);
    });

    testWidgets(
      'falha ao gravar: mensagem, dados preservados e "Tentar novamente" (CA-13)',
      (tester) async {
        final env = await pumpApp(tester, location: newPath);
        env.animals.failNextSave = true;
        await tester.enterText(textFieldLabeled('Nome do animal'), 'Bolt');
        await tester.pump();
        await tester.tap(find.text('Salvar rascunho').last);
        await tester.pumpAndSettle();

        expect(currentPath(tester), newPath);
        expect(
          find.textContaining('Não foi possível salvar.', findRichText: true),
          findsOneWidget,
        );
        expect(find.text('Bolt'), findsOneWidget);
        expect(env.animals.all, isEmpty);

        await tester.tap(find.text('Tentar novamente'));
        await tester.pumpAndSettle();
        expect(env.animals.all.single.name, 'Bolt');
        expect(currentPath(tester), '/admin/animais');
      },
    );

    testWidgets(
      'enquanto salva mostra "Salvando…" e ignora toques repetidos (CA-13)',
      (tester) async {
        final env = await pumpApp(tester, location: newPath);
        env.animals.saveGate = Completer<void>();
        await tester.enterText(textFieldLabeled('Nome do animal'), 'Bolt');
        await tester.pump();

        await tester.tap(find.text('Salvar rascunho').last);
        await tester.pump();
        expect(find.text('Salvando…'), findsOneWidget);
        await tester.tap(find.text('Salvando…'));
        await tester.pump();
        expect(env.animals.saveCalls, 1);

        env.animals.saveGate!.complete();
        await tester.pumpAndSettle();
        expect(env.animals.saveCalls, 1);
        expect(currentPath(tester), '/admin/animais');
      },
    );
  });

  group('Foto (RF-07)', () {
    testWidgets('escolher, trocar e remover a foto (CA-17, CA-19)', (
      tester,
    ) async {
      final env = await pumpApp(
        tester,
        location: newPath,
        picker: FakePhotoPicker(fakeFile('thor.png')),
      );
      await tester.ensureVisible(find.text('Escolher foto'));
      await tester.tap(find.text('Escolher foto'));
      await tester.pumpAndSettle();

      expect(env.compressor.calls, 1);
      expect(find.text('Trocar foto'), findsOneWidget);
      expect(find.text('Remover foto'), findsOneWidget);

      env.picker.file = fakeFile('outra.webp');
      await tester.tap(find.text('Trocar foto'));
      await tester.pumpAndSettle();
      expect(env.compressor.calls, 2);
      expect(
        find.text('Trocar foto'),
        findsOneWidget,
        reason: 'continua uma foto só',
      );

      await tester.tap(find.text('Remover foto'));
      await tester.pumpAndSettle();
      expect(find.text('Escolher foto'), findsOneWidget);
    });

    testWidgets(
      'a foto escolhida é gravada com o animal e volta ao reabrir (CA-17)',
      (tester) async {
        final env = await pumpApp(
          tester,
          location: newPath,
          picker: FakePhotoPicker(fakeFile('thor.png')),
        );
        await tester.enterText(textFieldLabeled('Nome do animal'), 'Thor');
        await tester.ensureVisible(find.text('Escolher foto'));
        await tester.tap(find.text('Escolher foto'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Salvar rascunho').last);
        await tester.pumpAndSettle();

        final saved = env.animals.all.single;
        expect(saved.photo!.fileName, 'thor.jpg');

        await tester.tap(find.text('Editar'));
        await tester.pumpAndSettle();
        expect(
          find.text('Trocar foto'),
          findsOneWidget,
          reason: 'a foto voltou ao reabrir',
        );
      },
    );

    testWidgets(
      'PDF e arquivo acima de 5 MB são recusados com mensagem (CA-18)',
      (tester) async {
        final env = await pumpApp(
          tester,
          location: newPath,
          picker: FakePhotoPicker(fakeFile('ficha.pdf')),
        );
        await tester.ensureVisible(find.text('Escolher foto'));
        await tester.tap(find.text('Escolher foto'));
        await tester.pumpAndSettle();
        expect(
          find.textContaining('formato não aceito', findRichText: true),
          findsOneWidget,
        );
        expect(find.text('Escolher foto'), findsOneWidget);
        expect(env.compressor.calls, 0);

        env.picker.file = fakeFile(
          'grande.png',
          size: PhotoRules.maxInputBytes + 1,
        );
        await tester.tap(find.text('Escolher foto'));
        await tester.pumpAndSettle();
        expect(find.textContaining('5 MB', findRichText: true), findsWidgets);
        expect(env.compressor.calls, 0);
      },
    );

    testWidgets('foto que não consegue ser reduzida mostra o motivo', (
      tester,
    ) async {
      final env = await pumpApp(
        tester,
        location: newPath,
        picker: FakePhotoPicker(fakeFile('a.png')),
        compressor: FakePhotoCompressor(fail: true),
      );
      await tester.ensureVisible(find.text('Escolher foto'));
      await tester.tap(find.text('Escolher foto'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('imagem inválida', findRichText: true),
        findsOneWidget,
      );
      expect(env.compressor.calls, 1);
    });
  });

  group('Edição (RF-04, RF-10)', () {
    testWidgets(
      'abre com os valores salvos (inclusive observações internas) e atualiza o mesmo registro (CA-12)',
      (tester) async {
        final repo = InMemoryAnimalRepository()..seed(completeAnimal('a1'));
        await pumpApp(
          tester,
          location: '/admin/animais/a1/editar',
          animals: repo,
        );

        expect(find.text('Editar Thor'), findsOneWidget);
        expect(find.text('contato do resgatante'), findsOneWidget);

        await tester.enterText(textFieldLabeled('Raça'), 'Labrador');
        await tester.pump();
        await tester.tap(find.text('Salvar rascunho').last);
        await tester.pumpAndSettle();

        expect(repo.all, hasLength(1));
        expect((await repo.get('a1'))!.breed, 'Labrador');
        expect((await repo.get('a1'))!.internalNotes, 'contato do resgatante');
      },
    );

    testWidgets('mostra "carregando" enquanto lê e erro com nova tentativa', (
      tester,
    ) async {
      final repo = InMemoryAnimalRepository()
        ..seed(completeAnimal('a1'))
        ..failGet = true;
      await pumpApp(
        tester,
        location: '/admin/animais/a1/editar',
        animals: repo,
      );
      expect(
        find.text('Não foi possível carregar este animal'),
        findsOneWidget,
      );

      repo.failGet = false;
      await tester.tap(find.text('Tentar novamente'));
      await tester.pumpAndSettle();
      expect(find.text('Editar Thor'), findsOneWidget);
    });

    testWidgets(
      'animal publicado: avisa, usa "Salvar alterações" e exige todos os campos (CA-24)',
      (tester) async {
        final repo = InMemoryAnimalRepository()
          ..seed(
            completeAnimal(
              'a1',
              status: AnimalStatus.published,
              publishedAt: DateTime(2026, 11, 1),
            ),
          );
        await pumpApp(
          tester,
          location: '/admin/animais/a1/editar',
          animals: repo,
        );

        expect(
          find.textContaining('Este animal está publicado', findRichText: true),
          findsOneWidget,
        );
        expect(find.text('Salvar rascunho'), findsNothing);
        expect(find.text('Salvar alterações'), findsOneWidget);

        await tester.enterText(textFieldLabeled('Descrição e história'), '');
        await tester.pump();
        await tester.tap(find.text('Salvar alterações'));
        await tester.pumpAndSettle();

        expect(find.text('Preencha este campo.'), findsOneWidget);
        expect(currentPath(tester), '/admin/animais/a1/editar');
        expect(
          (await repo.get('a1'))!.description,
          isNotEmpty,
          reason: 'nada foi gravado',
        );
      },
    );

    testWidgets(
      'editar publicado salva sem republicar e mantém publicado (CA-23)',
      (tester) async {
        final repo = InMemoryAnimalRepository()
          ..seed(
            completeAnimal(
              'a1',
              status: AnimalStatus.published,
              publishedAt: DateTime(2026, 11, 1),
            ),
          );
        await pumpApp(
          tester,
          location: '/admin/animais/a1/editar',
          animals: repo,
        );

        await tester.enterText(textFieldLabeled('Nome do animal'), 'Thor Jr.');
        await tester.pump();
        await tester.tap(find.text('Salvar alterações'));
        await tester.pumpAndSettle();

        final stored = (await repo.get('a1'))!;
        expect(stored.name, 'Thor Jr.');
        expect(stored.status, AnimalStatus.published);
        expect(stored.publishedAt, DateTime(2026, 11, 1));
        expect(find.textContaining('já no site'), findsOneWidget);
      },
    );

    testWidgets(
      'rascunho incompleto continua podendo ser salvo só com o nome',
      (tester) async {
        final repo = InMemoryAnimalRepository()
          ..seed(completeAnimal('a1').copyWith(description: '', species: null));
        await pumpApp(
          tester,
          location: '/admin/animais/a1/editar',
          animals: repo,
        );
        await tester.tap(find.text('Salvar rascunho').last);
        await tester.pumpAndSettle();
        expect(currentPath(tester), '/admin/animais');
      },
    );
  });

  group('Saída com alterações não salvas (CA-32)', () {
    Future<void> typeNameAndCancel(WidgetTester tester) async {
      await tester.enterText(textFieldLabeled('Nome do animal'), 'Bolt');
      await tester.pump();
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
    }

    testWidgets('sem alterações sai sem diálogo', (tester) async {
      await pumpApp(tester, location: newPath);
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(find.text('Sair sem salvar?'), findsNothing);
      expect(currentPath(tester), '/admin/animais');
    });

    testWidgets('mostra as três ações', (tester) async {
      await pumpApp(tester, location: newPath);
      await typeNameAndCancel(tester);
      expect(find.text('Sair sem salvar?'), findsOneWidget);
      expect(find.text('Salvar e sair'), findsOneWidget);
      expect(find.text('Continuar editando'), findsOneWidget);
      expect(find.text('Descartar alterações'), findsOneWidget);
    });

    testWidgets('Continuar editando mantém o formulário', (tester) async {
      await pumpApp(tester, location: newPath);
      await typeNameAndCancel(tester);
      await tester.tap(find.text('Continuar editando'));
      await tester.pumpAndSettle();
      expect(currentPath(tester), newPath);
      expect(find.text('Bolt'), findsOneWidget);
    });

    testWidgets('Descartar sai sem salvar', (tester) async {
      final env = await pumpApp(tester, location: newPath);
      await typeNameAndCancel(tester);
      await tester.tap(find.text('Descartar alterações'));
      await tester.pumpAndSettle();
      expect(currentPath(tester), '/admin/animais');
      expect(env.animals.all, isEmpty);
    });

    testWidgets('Salvar e sair grava e sai', (tester) async {
      final env = await pumpApp(tester, location: newPath);
      await typeNameAndCancel(tester);
      await tester.tap(find.text('Salvar e sair'));
      await tester.pumpAndSettle();
      expect(currentPath(tester), '/admin/animais');
      expect(env.animals.all.single.name, 'Bolt');
    });

    testWidgets('a marca e o menu também passam pela confirmação', (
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

    testWidgets(
      '"Sair" da sessão com alterações pergunta uma vez; continuar editando mantém a sessão',
      (tester) async {
        final env = await pumpApp(tester, location: newPath);
        await tester.enterText(textFieldLabeled('Nome do animal'), 'Bolt');
        await tester.pump();
        await tester.tap(find.text('Sair'));
        await tester.pumpAndSettle();
        expect(find.text('Sair sem salvar?'), findsOneWidget);

        await tester.tap(find.text('Continuar editando'));
        await tester.pumpAndSettle();
        expect(env.authRepository.current, isNotNull);
        expect(currentPath(tester), newPath);
      },
    );

    testWidgets(
      '"Sair" da sessão e descartar encerra a sessão e vai à home, com um só aviso',
      (tester) async {
        final env = await pumpApp(tester, location: newPath);
        await tester.enterText(textFieldLabeled('Nome do animal'), 'Bolt');
        await tester.pump();
        await tester.tap(find.text('Sair'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Descartar alterações'));
        await tester.pumpAndSettle();

        expect(find.text('Sair sem salvar?'), findsNothing);
        expect(env.authRepository.current, isNull);
        expect(currentPath(tester), '/');
      },
    );
  });
}
