import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:proanimal/design_system/design_system.dart';
import 'package:proanimal/features/adoptions/models/adoption_request.dart';
import 'package:proanimal/features/adoptions/models/adoption_request_status.dart';
import 'package:proanimal/features/adoptions/widgets/adoption_requests_list_items.dart';
import 'package:proanimal/features/animals/models/animal_enums.dart';

import '../support/test_app.dart';

void main() {
  AdoptionRequest request(
    String animalId,
    String name,
    String email, {
    DateTime? at,
    AdoptionRequestStatus status = AdoptionRequestStatus.newRequest,
  }) => AdoptionRequest(
    id: '${animalId}_$email',
    animalId: animalId,
    name: name,
    phone: '16900000000',
    email: email,
    message: 'Quero adotar porque moro em casa com quintal.',
    status: status,
    createdAt: at ?? DateTime(2026, 11, 8, 9),
  );

  InMemoryAnimalRepository animals() => InMemoryAnimalRepository()
    ..seed(completeAnimal('a1', name: 'Thor'))
    ..seed(
      completeAnimal(
        'a2',
        name: 'Mel',
        status: AnimalStatus.published,
        publishedAt: DateTime(2026, 11, 1),
      ),
    );

  Future<TestEnv> openPage(
    WidgetTester tester, {
    Size size = desktop,
    InMemoryAdoptionRepository? adoptions,
    bool signedIn = true,
  }) => pumpApp(
    tester,
    size: size,
    animals: animals(),
    adoptions: adoptions,
    location: '/admin/pedidos',
    signedIn: signedIn,
  );

  group('Acesso (RF-17)', () {
    testWidgets('sem login vai para /entrar (CA-25)', (tester) async {
      await openPage(tester, signedIn: false);
      expect(currentPath(tester), '/entrar');
    });

    testWidgets('o menu da gestão tem "Pedidos de adoção" (CA-25)', (
      tester,
    ) async {
      await pumpApp(tester, animals: animals(), location: '/admin/animais');
      expect(find.text('Pedidos de adoção'), findsOneWidget);
      await tester.tap(find.text('Pedidos de adoção'));
      await tester.pumpAndSettle();
      expect(currentPath(tester), '/admin/pedidos');
      expect(find.text('Nenhum pedido de adoção ainda'), findsOneWidget);
    });
  });

  group('Lista (RF-18)', () {
    testWidgets(
      '1280 px: tabela com pessoa, animal, contato, data e andamento, mais recente primeiro (CA-26)',
      (tester) async {
        final adoptions = InMemoryAdoptionRepository()
          ..seed(
            request(
              'a1',
              'Ana Antiga',
              'ana@exemplo.test',
              at: DateTime(2026, 11, 1, 8),
            ),
          )
          ..seed(
            request(
              'a2',
              'Bia Recente',
              'bia@exemplo.test',
              at: DateTime(2026, 11, 8, 8),
            ),
          );
        await openPage(tester, adoptions: adoptions);
        expect(find.byType(AdoptionRequestsTable), findsOneWidget);
        expect(find.byType(AdoptionRequestCard), findsNothing);
        for (final header in [
          'PESSOA',
          'ANIMAL',
          'CONTATO',
          'RECEBIDO',
          'ANDAMENTO',
        ]) {
          expect(find.text(header), findsOneWidget, reason: header);
        }
        expect(find.text('bia@exemplo.test'), findsOneWidget);
        expect(find.text('16900000000'), findsNWidgets(2));
        expect(find.text('08/11/2026 08:00'), findsOneWidget);
        expect(find.text('Novo'), findsNWidgets(2));
        expect(
          tester.getTopLeft(find.text('Bia Recente')).dy,
          lessThan(tester.getTopLeft(find.text('Ana Antiga')).dy),
          reason: 'o mais recente vem primeiro',
        );
        expect(
          find.text('Mel'),
          findsOneWidget,
          reason: 'nome do animal pedido',
        );
      },
    );

    for (final entry in {'360 px': phone, '768 px': tablet}.entries) {
      testWidgets('${entry.key}: cartões (CA-26)', (tester) async {
        final adoptions = InMemoryAdoptionRepository()
          ..seed(request('a1', 'Ana Teste', 'ana@exemplo.test'));
        await openPage(tester, size: entry.value, adoptions: adoptions);
        expect(find.byType(AdoptionRequestCard), findsOneWidget);
        expect(find.byType(AdoptionRequestsTable), findsNothing);
        expect(find.text('Quer adotar Thor'), findsOneWidget);
      });
    }

    testWidgets('atualiza quando chega um pedido novo (CA-26)', (tester) async {
      final adoptions = InMemoryAdoptionRepository();
      await openPage(tester, adoptions: adoptions);
      expect(find.text('Nenhum pedido de adoção ainda'), findsOneWidget);
      adoptions.seed(request('a1', 'Ana Teste', 'ana@exemplo.test'));
      await tester.pumpAndSettle();
      expect(find.text('Ana Teste'), findsOneWidget);
      expect(find.text('Nenhum pedido de adoção ainda'), findsNothing);
    });

    testWidgets('estado de erro com nova tentativa (CA-26)', (tester) async {
      final adoptions = InMemoryAdoptionRepository()..failWatch = true;
      await openPage(tester, adoptions: adoptions);
      expect(find.text('Não foi possível carregar os pedidos'), findsOneWidget);
      adoptions
        ..failWatch = false
        ..seed(request('a1', 'Ana Teste', 'ana@exemplo.test'));
      await tester.tap(find.text('Tentar novamente'));
      await tester.pumpAndSettle();
      expect(find.text('Ana Teste'), findsOneWidget);
    });
  });

  group('Detalhe do pedido (RF-19, RF-20, RF-21)', () {
    testWidgets('mostra a resposta completa e leva ao animal (CA-27)', (
      tester,
    ) async {
      final adoptions = InMemoryAdoptionRepository()
        ..seed(request('a1', 'Ana Teste', 'ana@exemplo.test'));
      await openPage(tester, adoptions: adoptions);
      await tester.tap(find.text('Ver pedido'));
      await tester.pumpAndSettle();
      expect(find.text('Pedido de Ana Teste'), findsOneWidget);
      expect(
        find.text('Quero adotar porque moro em casa com quintal.'),
        findsOneWidget,
      );
      expect(find.text('ana@exemplo.test'), findsWidgets);
      await tester.tap(find.text('Ver animal na gestão'));
      await tester.pumpAndSettle();
      expect(currentPath(tester), '/admin/animais/a1/editar');
    });

    testWidgets(
      '"Pediu por N animais" na lista e no detalhe, com os outros pedidos (CA-28)',
      (tester) async {
        final adoptions = InMemoryAdoptionRepository()
          ..seed(
            request(
              'a1',
              'Ana Teste',
              'ana@exemplo.test',
              at: DateTime(2026, 11, 8, 9),
            ),
          )
          ..seed(
            request(
              'a2',
              'Ana Teste',
              'ana@exemplo.test',
              at: DateTime(2026, 11, 7, 9),
            ),
          )
          ..seed(
            request(
              'a1',
              'Bia Solo',
              'bia@exemplo.test',
              at: DateTime(2026, 11, 6, 9),
            ),
          );
        await openPage(tester, adoptions: adoptions);
        expect(find.text('Pediu por 2 animais'), findsNWidgets(2));
        await tester.tap(find.text('Ver pedido').first);
        await tester.pumpAndSettle();
        expect(find.text('Pediu por 2 animais'), findsNWidgets(3));
        expect(find.text('Outros pedidos desta pessoa'), findsOneWidget);
        expect(find.textContaining('Mel · 07/11/2026 09:00'), findsOneWidget);
      },
    );

    testWidgets('troca o andamento e persiste (CA-29)', (tester) async {
      final adoptions = InMemoryAdoptionRepository()
        ..seed(request('a1', 'Ana Teste', 'ana@exemplo.test'));
      await openPage(tester, adoptions: adoptions);
      await tester.tap(find.text('Ver pedido'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(PaChoiceChip, 'Em contato'));
      await tester.pumpAndSettle();
      expect(adoptions.all.single.status, AdoptionRequestStatus.contacted);
      await tester.tap(find.widgetWithText(PaChoiceChip, 'Encerrado'));
      await tester.pumpAndSettle();
      expect(adoptions.all.single.status, AdoptionRequestStatus.closed);
      // A escolha atual não é desmarcada ao tocar nela de novo.
      await tester.tap(find.widgetWithText(PaChoiceChip, 'Encerrado'));
      await tester.pumpAndSettle();
      expect(adoptions.all.single.status, AdoptionRequestStatus.closed);
      await tester.tap(find.text('Fechar'));
      await tester.pumpAndSettle();
      expect(find.text('Encerrado'), findsOneWidget);
    });

    testWidgets('falha ao mudar o andamento avisa', (tester) async {
      final adoptions = InMemoryAdoptionRepository()
        ..seed(request('a1', 'Ana Teste', 'ana@exemplo.test'))
        ..failWrites = true;
      await openPage(tester, adoptions: adoptions);
      await tester.tap(find.text('Ver pedido'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(PaChoiceChip, 'Em contato'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Não foi possível mudar o andamento'),
        findsOneWidget,
      );
      expect(adoptions.all.single.status, AdoptionRequestStatus.newRequest);
    });

    testWidgets('apagar pede confirmação e remove o pedido', (tester) async {
      final adoptions = InMemoryAdoptionRepository()
        ..seed(request('a1', 'Ana Teste', 'ana@exemplo.test'));
      await openPage(tester, adoptions: adoptions);
      await tester.tap(find.text('Ver pedido'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Apagar pedido'));
      await tester.pumpAndSettle();
      expect(find.text('Apagar o pedido de Ana Teste?'), findsOneWidget);
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(adoptions.all, hasLength(1));

      await tester.tap(find.text('Apagar pedido'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Apagar pedido').last);
      await tester.pumpAndSettle();
      expect(adoptions.all, isEmpty);
      expect(find.text('Nenhum pedido de adoção ainda'), findsOneWidget);
    });
  });
}
