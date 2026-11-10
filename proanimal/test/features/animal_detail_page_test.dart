import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:proanimal/design_system/design_system.dart';
import 'package:proanimal/features/animals/models/animal.dart';
import 'package:proanimal/features/animals/models/animal_enums.dart';
import 'package:proanimal/shared/app_clock.dart';

import '../support/test_app.dart';

void main() {
  final now = DateTime(2026, 11, 8, 10);

  Animal published(
    String id, {
    String name = 'Thor',
    AnimalAvailability availability = AnimalAvailability.available,
    DateTime? publishedAt,
  }) => completeAnimal(
    id,
    name: name,
    status: AnimalStatus.published,
    publishedAt: publishedAt ?? now,
  ).copyWith(availability: availability);

  Future<InMemoryAnimalRepository> open(
    WidgetTester tester,
    Animal animal, {
    String? location,
    Size size = desktop,
  }) async {
    final repo = InMemoryAnimalRepository()..seed(animal);
    await pumpApp(
      tester,
      size: size,
      signedIn: false,
      animals: repo,
      location: location ?? '/animais/${animal.id}',
      clock: AppClock(() => now),
    );
    return repo;
  }

  group('Conteúdo (RF-07)', () {
    testWidgets('mostra todas as informações públicas (CA-11)', (tester) async {
      await open(tester, published('a1'));
      expect(find.text('Thor'), findsOneWidget);
      for (final text in [
        'Cão',
        'Macho',
        'Grande',
        'Adulto · 4 anos',
        'SRD',
        'São Carlos',
        'Disponível',
        'A história de Thor',
        'Encontrado na rodoviária, magro e assustado.',
        'Cuidados',
        'Passeios diários e quintal protegido.',
      ]) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
      expect(find.byType(Image), findsOneWidget, reason: 'a foto');
      expect(find.text('Animais'), findsWidgets);
    });

    testWidgets('o selo "Novo" só nos 30 dias depois da publicação (CA-11)', (
      tester,
    ) async {
      await open(tester, published('a1', publishedAt: now));
      expect(find.text('Novo'), findsOneWidget);
      await open(
        tester,
        published('a1', publishedAt: now.subtract(const Duration(days: 31))),
      );
      expect(find.text('Novo'), findsNothing);
    });

    testWidgets('nunca mostra as observações internas (CA-12)', (tester) async {
      await open(tester, published('a1'));
      expect(find.textContaining('contato do resgatante'), findsNothing);
      expect(find.textContaining('Observações internas'), findsNothing);
    });

    testWidgets('1 ano no singular', (tester) async {
      await open(
        tester,
        published('a1').copyWith(ageYears: 1, ageGroup: AnimalAgeGroup.young),
      );
      expect(find.text('Jovem · 1 ano'), findsOneWidget);
    });
  });

  group('Animal não encontrado (RF-08)', () {
    testWidgets('inexistente e rascunho mostram a mesma mensagem (CA-13)', (
      tester,
    ) async {
      final repo = InMemoryAnimalRepository()
        ..seed(completeAnimal('rascunho', name: 'Rascunho'));
      await pumpApp(
        tester,
        signedIn: false,
        animals: repo,
        location: '/animais/nao-existe',
      );
      expect(find.text('Animal não encontrado'), findsOneWidget);
      expect(find.text('Ver animais'), findsOneWidget);

      await pumpApp(
        tester,
        signedIn: false,
        animals: repo,
        location: '/animais/rascunho',
      );
      expect(find.text('Animal não encontrado'), findsOneWidget);
      expect(find.text('Rascunho'), findsNothing);
    });

    testWidgets(
      'retirar a publicação com a página aberta troca o conteúdo (CA-13)',
      (tester) async {
        final repo = await open(tester, published('a1'));
        expect(find.text('A história de Thor'), findsOneWidget);
        await repo.unpublish('a1');
        await tester.pumpAndSettle();
        expect(find.text('Animal não encontrado'), findsOneWidget);
        expect(find.text('A história de Thor'), findsNothing);
        await tester.tap(find.text('Ver animais'));
        await tester.pumpAndSettle();
        expect(currentPath(tester), '/');
      },
    );

    testWidgets('erro de leitura oferece nova tentativa', (tester) async {
      final repo = InMemoryAnimalRepository()
        ..seed(published('a1'))
        ..failWatch = true;
      await pumpApp(
        tester,
        signedIn: false,
        animals: repo,
        location: '/animais/a1',
      );
      expect(find.text('Não foi possível carregar o animal'), findsOneWidget);
      repo.failWatch = false;
      await tester.tap(find.text('Tentar novamente'));
      await tester.pumpAndSettle();
      expect(find.text('A história de Thor'), findsOneWidget);
    });
  });

  group('Situação e chamada para adoção (RF-09)', () {
    testWidgets('Disponível: botão "Quero adotar" abre o formulário (CA-14)', (
      tester,
    ) async {
      await open(tester, published('a1'));
      expect(textFieldLabeled('Nome completo'), findsNothing);
      await reveal(tester, find.text('Quero adotar'));
      await tester.tap(find.text('Quero adotar'));
      await tester.pumpAndSettle();
      for (final label in ['Nome completo', 'Telefone', 'E-mail']) {
        expect(textFieldLabeled(label), findsOneWidget, reason: label);
      }
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is PaTextField &&
              w.label ==
                  'O que fez você querer adotar este animal e como imagina '
                      'que ele fará parte da sua vida?',
        ),
        findsOneWidget,
      );
      expect(
        find.textContaining('somente para que o Grupo ProAnimal entre em'),
        findsOneWidget,
      );
    });

    testWidgets(
      'Em avaliação e Reservado: explicação e nenhum formulário (CA-15)',
      (tester) async {
        await open(
          tester,
          published('a1', availability: AnimalAvailability.underEvaluation),
        );
        expect(find.text('Em avaliação de pedidos'), findsOneWidget);
        expect(
          find.textContaining('não estamos recebendo novos pedidos'),
          findsOneWidget,
        );
        expect(find.text('Quero adotar'), findsNothing);
        expect(textFieldLabeled('Nome completo'), findsNothing);

        await open(
          tester,
          published('a1', availability: AnimalAvailability.reserved),
        );
        expect(
          find.textContaining('está reservado para uma família'),
          findsOneWidget,
        );
        expect(find.text('Quero adotar'), findsNothing);
      },
    );

    testWidgets(
      'se o animal deixa de estar Disponível com a página aberta, o formulário some',
      (tester) async {
        final repo = await open(tester, published('a1'));
        await reveal(tester, find.text('Quero adotar'));
        await tester.tap(find.text('Quero adotar'));
        await tester.pumpAndSettle();
        expect(textFieldLabeled('Nome completo'), findsOneWidget);
        repo.seed(published('a1', availability: AnimalAvailability.reserved));
        await tester.pumpAndSettle();
        expect(textFieldLabeled('Nome completo'), findsNothing);
        expect(find.textContaining('está reservado'), findsOneWidget);
      },
    );
  });
}
