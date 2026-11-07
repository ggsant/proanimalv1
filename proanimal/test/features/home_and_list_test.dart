import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:proanimal/design_system/design_system.dart';
import 'package:proanimal/features/animals/models/animal_enums.dart';
import 'package:proanimal/features/animals/widgets/animal_list_items.dart';

import '../support/test_app.dart';

void main() {
  final now = DateTime.now();

  group('Home com animais publicados (RF-11)', () {
    testWidgets(
      'visitante vê cards com nome, resumo e disponibilidade (CA-25)',
      (tester) async {
        final repo = InMemoryAnimalRepository()
          ..seed(
            completeAnimal(
              'a1',
              status: AnimalStatus.published,
              publishedAt: now,
            ),
          );
        await pumpApp(tester, signedIn: false, animals: repo);

        expect(find.byType(AnimalCatalogCard), findsOneWidget);
        expect(find.text('Thor'), findsOneWidget);
        expect(
          find.text('Macho · Cão · Grande · Adulto · São Carlos'),
          findsOneWidget,
        );
        expect(find.text('Disponível'), findsOneWidget);
        expect(find.byType(Image), findsOneWidget, reason: 'a foto do animal');
      },
    );

    testWidgets('não mostra rascunhos (CA-26)', (tester) async {
      final repo = InMemoryAnimalRepository()
        ..seed(
          completeAnimal(
            'a1',
            name: 'Publicado',
            status: AnimalStatus.published,
            publishedAt: now,
          ),
        )
        ..seed(completeAnimal('a2', name: 'Rascunho'));
      await pumpApp(tester, signedIn: false, animals: repo);

      expect(find.text('Publicado'), findsOneWidget);
      expect(find.text('Rascunho'), findsNothing);
    });

    testWidgets('mais recentes primeiro (sem paginação)', (tester) async {
      final repo = InMemoryAnimalRepository()
        ..seed(
          completeAnimal(
            'velho',
            name: 'Velho',
            status: AnimalStatus.published,
            publishedAt: now.subtract(const Duration(days: 60)),
          ),
        )
        ..seed(
          completeAnimal(
            'novo',
            name: 'Recente',
            status: AnimalStatus.published,
            publishedAt: now.subtract(const Duration(days: 1)),
          ),
        );
      await pumpApp(tester, signedIn: false, animals: repo);

      final recente = tester.getTopLeft(find.text('Recente'));
      final velho = tester.getTopLeft(find.text('Velho'));
      expect(recente.dx < velho.dx || recente.dy < velho.dy, isTrue);
    });

    testWidgets('selo "Novo" só nos publicados há menos de 30 dias (CA-29)', (
      tester,
    ) async {
      final repo = InMemoryAnimalRepository()
        ..seed(
          completeAnimal(
            'n',
            name: 'Recente',
            status: AnimalStatus.published,
            publishedAt: now.subtract(const Duration(days: 5)),
          ),
        )
        ..seed(
          completeAnimal(
            'o',
            name: 'Antigo',
            status: AnimalStatus.published,
            publishedAt: now.subtract(const Duration(days: 45)),
          ),
        );
      await pumpApp(tester, signedIn: false, animals: repo);

      expect(find.text('Novo'), findsOneWidget);
      final novoCard = find.ancestor(
        of: find.text('Novo'),
        matching: find.byType(AnimalCatalogCard),
      );
      expect(
        find.descendant(of: novoCard, matching: find.text('Recente')),
        findsOneWidget,
      );
    });

    testWidgets('mostra o carregamento (esqueleto) e depois os cards (CA-27)', (
      tester,
    ) async {
      final repo = InMemoryAnimalRepository()
        ..seed(
          completeAnimal(
            'a1',
            status: AnimalStatus.published,
            publishedAt: now,
          ),
        )
        ..watchGate = Completer<void>();
      await pumpApp(tester, signedIn: false, animals: repo, settle: false);
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(PaSkeleton), findsWidgets);
      expect(find.byType(AnimalCatalogCard), findsNothing);

      repo.watchGate!.complete();
      await tester.pumpAndSettle();
      expect(find.byType(PaSkeleton), findsNothing);
      expect(find.byType(AnimalCatalogCard), findsOneWidget);
    });

    testWidgets('sem publicados mostra o estado vazio (CA-27)', (tester) async {
      await pumpApp(tester, signedIn: false);
      expect(find.text('Nenhum animal no catálogo agora'), findsOneWidget);
    });

    testWidgets(
      'erro de leitura mostra "Tentar novamente" e recupera (CA-27)',
      (tester) async {
        final repo = InMemoryAnimalRepository()
          ..seed(
            completeAnimal(
              'a1',
              status: AnimalStatus.published,
              publishedAt: now,
            ),
          )
          ..failWatch = true;
        await pumpApp(tester, signedIn: false, animals: repo);
        expect(
          find.text('Não foi possível carregar os animais'),
          findsOneWidget,
        );

        repo.failWatch = false;
        await tester.tap(find.text('Tentar novamente'));
        await tester.pumpAndSettle();
        expect(find.byType(AnimalCatalogCard), findsOneWidget);
      },
    );

    testWidgets(
      'não tem busca, filtros nem detalhe; os cards não são clicáveis (CA-28)',
      (tester) async {
        final repo = InMemoryAnimalRepository()
          ..seed(
            completeAnimal(
              'a1',
              status: AnimalStatus.published,
              publishedAt: now,
            ),
          );
        await pumpApp(tester, signedIn: false, animals: repo);

        expect(find.byType(TextField), findsNothing);
        expect(find.byType(TextFormField), findsNothing);
        expect(
          find.descendant(
            of: find.byType(AnimalCatalogCard),
            matching: find.byType(InkWell),
          ),
          findsNothing,
        );
        expect(
          find.descendant(
            of: find.byType(AnimalCatalogCard),
            matching: find.byType(GestureDetector),
          ),
          findsNothing,
        );
      },
    );

    testWidgets(
      'grade: 2 colunas em 360 px e cards de pelo menos 250 px em 1280 px (CA-28)',
      (tester) async {
        final repo = InMemoryAnimalRepository();
        for (var i = 0; i < 6; i++) {
          repo.seed(
            completeAnimal(
              'a$i',
              name: 'Animal $i',
              status: AnimalStatus.published,
              publishedAt: now.subtract(Duration(days: i)),
            ),
          );
        }
        await pumpApp(tester, signedIn: false, size: phone, animals: repo);
        var w = tester.getSize(find.byType(AnimalCatalogCard).first).width;
        expect(((phone.width - 32) / w).round(), 2);
        expect(tester.takeException(), isNull);

        await pumpApp(tester, signedIn: false, size: desktop, animals: repo);
        w = tester.getSize(find.byType(AnimalCatalogCard).first).width;
        expect(w, greaterThanOrEqualTo(250));
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'a home muda em tempo real: publicar aparece, retirar some, editar atualiza (CA-22, CA-23)',
      (tester) async {
        final repo = InMemoryAnimalRepository()..seed(completeAnimal('a1'));
        await pumpApp(tester, signedIn: false, animals: repo);
        expect(find.byType(AnimalCatalogCard), findsNothing);

        await repo.publish('a1');
        await tester.pumpAndSettle();
        expect(find.text('Thor'), findsOneWidget);

        final published = (await repo.get('a1'))!;
        await repo.save(published.copyWith(name: 'Thor Jr.'));
        await tester.pumpAndSettle();
        expect(find.text('Thor Jr.'), findsOneWidget);
        expect(find.text('Thor'), findsNothing);
        expect(
          (await repo.get('a1'))!.publishedAt,
          published.publishedAt,
          reason: 'editar não republica',
        );

        await repo.unpublish('a1');
        await tester.pumpAndSettle();
        expect(find.byType(AnimalCatalogCard), findsNothing);
      },
    );
  });

  group('Lista da gestão (RF-05)', () {
    testWidgets('começa vazia, com a ação de cadastrar (CA-14)', (
      tester,
    ) async {
      await pumpApp(tester, location: '/admin/animais');
      expect(find.text('Nenhum animal cadastrado'), findsOneWidget);
      expect(find.text('Cadastrar animal'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
    });

    testWidgets('mostra carregando, depois a lista (CA-14)', (tester) async {
      final repo = InMemoryAnimalRepository()
        ..seed(completeAnimal('a1'))
        ..watchGate = Completer<void>();
      await pumpApp(
        tester,
        location: '/admin/animais',
        animals: repo,
        settle: false,
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(PaSkeleton), findsWidgets);

      repo.watchGate!.complete();
      await tester.pumpAndSettle();
      expect(find.text('Thor'), findsOneWidget);
    });

    testWidgets(
      'erro de leitura mostra mensagem e "Tentar novamente" (CA-14)',
      (tester) async {
        final repo = InMemoryAnimalRepository()..failWatch = true;
        await pumpApp(tester, location: '/admin/animais', animals: repo);
        expect(
          find.text('Não foi possível carregar os animais'),
          findsOneWidget,
        );

        repo.failWatch = false;
        await tester.tap(find.text('Tentar novamente'));
        await tester.pumpAndSettle();
        expect(find.text('Nenhum animal cadastrado'), findsOneWidget);
      },
    );

    testWidgets('mostra a situação de cada animal (CA-14)', (tester) async {
      final repo = InMemoryAnimalRepository()
        ..seed(
          completeAnimal(
            'a1',
            name: 'Publicado',
            status: AnimalStatus.published,
            publishedAt: now,
          ),
        )
        ..seed(completeAnimal('a2', name: 'Rascunho'));
      await pumpApp(tester, location: '/admin/animais', animals: repo);

      expect(find.byType(AnimalStatusBadge), findsNWidgets(2));
      expect(
        find.text('Publicado'),
        findsNWidgets(2),
        reason: 'nome do animal e selo',
      );
      expect(
        find.text('Rascunho'),
        findsNWidgets(2),
        reason: 'nome do animal e selo',
      );
    });

    testWidgets(
      'um animal salvo por outra pessoa aparece sem recarregar (CA-15)',
      (tester) async {
        final repo = InMemoryAnimalRepository();
        await pumpApp(tester, location: '/admin/animais', animals: repo);
        expect(find.text('Nenhum animal cadastrado'), findsOneWidget);

        await repo.save(completeAnimal('x1', name: 'Mel'));
        await tester.pumpAndSettle();
        expect(find.text('Mel'), findsOneWidget);
        expect(find.text('Nenhum animal cadastrado'), findsNothing);
      },
    );

    testWidgets('celular lista em cartões com as ações', (tester) async {
      final repo = InMemoryAnimalRepository()..seed(completeAnimal('a1'));
      await pumpApp(
        tester,
        size: phone,
        location: '/admin/animais',
        animals: repo,
      );
      expect(find.byType(AnimalCard), findsOneWidget);
      expect(find.text('Editar'), findsOneWidget);
      expect(find.text('Publicar'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('Publicar e retirar na listagem (RF-08, RF-09)', () {
    testWidgets(
      'publicar com campos faltando lista o que falta e não publica (CA-20)',
      (tester) async {
        final repo = InMemoryAnimalRepository()
          ..seed(
            completeAnimal('a1')
                .copyWith(species: null, breed: '', photo: null),
          );
        await pumpApp(tester, location: '/admin/animais', animals: repo);

        await tester.tap(find.widgetWithText(PaButton, 'Publicar'));
        await tester.pumpAndSettle();

        expect(find.text('Faltam informações para publicar'), findsOneWidget);
        expect(
          find.textContaining('Espécie', findRichText: true),
          findsOneWidget,
        );
        expect(find.textContaining('Raça', findRichText: true), findsOneWidget);
        expect(find.textContaining('Foto', findRichText: true), findsOneWidget);

        await tester.tap(find.text('Fechar'));
        await tester.pumpAndSettle();
        expect((await repo.get('a1'))!.isPublished, isFalse);
      },
    );

    testWidgets('"Editar animal" no aviso leva ao formulário', (tester) async {
      final repo = InMemoryAnimalRepository()
        ..seed(completeAnimal('a1').copyWith(species: null));
      await pumpApp(tester, location: '/admin/animais', animals: repo);
      await tester.tap(find.widgetWithText(PaButton, 'Publicar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Editar animal'));
      await tester.pumpAndSettle();
      expect(currentPath(tester), '/admin/animais/a1/editar');
    });

    testWidgets(
      'publicar pede confirmação e depois publica, com aviso de sucesso (CA-21)',
      (tester) async {
        final repo = InMemoryAnimalRepository()..seed(completeAnimal('a1'));
        await pumpApp(tester, location: '/admin/animais', animals: repo);

        await tester.tap(find.widgetWithText(PaButton, 'Publicar'));
        await tester.pumpAndSettle();
        expect(find.text('Publicar Thor?'), findsOneWidget);
        expect(
          (await repo.get('a1'))!.isPublished,
          isFalse,
          reason: 'ainda não confirmou',
        );

        await tester.tap(find.widgetWithText(PaButton, 'Publicar').last);
        await tester.pumpAndSettle();
        expect((await repo.get('a1'))!.isPublished, isTrue);
        expect(find.textContaining('foi publicado'), findsOneWidget);
        expect(
          find.widgetWithText(PaButton, 'Retirar publicação'),
          findsOneWidget,
        );
      },
    );

    testWidgets('cancelar a confirmação não publica', (tester) async {
      final repo = InMemoryAnimalRepository()..seed(completeAnimal('a1'));
      await pumpApp(tester, location: '/admin/animais', animals: repo);
      await tester.tap(find.widgetWithText(PaButton, 'Publicar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect((await repo.get('a1'))!.isPublished, isFalse);
    });

    testWidgets(
      'retirar a publicação pede confirmação, volta a rascunho e mantém os dados (CA-22)',
      (tester) async {
        final repo = InMemoryAnimalRepository()
          ..seed(
            completeAnimal(
              'a1',
              status: AnimalStatus.published,
              publishedAt: now,
            ),
          );
        await pumpApp(tester, location: '/admin/animais', animals: repo);

        await tester.tap(find.widgetWithText(PaButton, 'Retirar publicação'));
        await tester.pumpAndSettle();
        expect(find.text('Retirar Thor da home?'), findsOneWidget);
        await tester.tap(
          find.widgetWithText(PaButton, 'Retirar publicação').last,
        );
        await tester.pumpAndSettle();

        final stored = (await repo.get('a1'))!;
        expect(stored.status, AnimalStatus.draft);
        expect(stored.name, 'Thor');
        expect(stored.photo, isNotNull);
        expect(find.widgetWithText(PaButton, 'Publicar'), findsOneWidget);
      },
    );

    testWidgets(
      'falha ao publicar mostra mensagem e o animal continua rascunho',
      (tester) async {
        final repo = InMemoryAnimalRepository()
          ..seed(completeAnimal('a1'))
          ..failPublish = true;
        await pumpApp(tester, location: '/admin/animais', animals: repo);
        await tester.tap(find.widgetWithText(PaButton, 'Publicar'));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(PaButton, 'Publicar').last);
        await tester.pumpAndSettle();
        expect(
          find.textContaining('Não foi possível publicar Thor'),
          findsOneWidget,
        );
        expect((await repo.get('a1'))!.isPublished, isFalse);
      },
    );

    testWidgets('no celular também publica', (tester) async {
      final repo = InMemoryAnimalRepository()..seed(completeAnimal('a1'));
      await pumpApp(
        tester,
        size: phone,
        location: '/admin/animais',
        animals: repo,
      );
      await tester.tap(find.widgetWithText(PaButton, 'Publicar'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(PaButton, 'Publicar').last);
      await tester.pumpAndSettle();
      expect((await repo.get('a1'))!.isPublished, isTrue);
    });
  });
}
