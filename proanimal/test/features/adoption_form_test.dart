import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:proanimal/features/adoptions/models/adoption_request.dart';
import 'package:proanimal/features/adoptions/models/adoption_request_status.dart';
import 'package:proanimal/features/adoptions/state/adoption_form_controller.dart';
import 'package:proanimal/features/animals/models/animal_enums.dart';
import 'package:proanimal/shared/app_clock.dart';

import '../support/test_app.dart';

void main() {
  var now = DateTime(2026, 11, 8, 10);
  const question =
      'O que fez você querer adotar este animal e como imagina que ele fará '
      'parte da sua vida?';

  late InMemoryAnimalRepository animals;
  late TestEnv env;

  setUp(() => now = DateTime(2026, 11, 8, 10));

  Future<void> openForm(
    WidgetTester tester, {
    InMemoryAdoptionRepository? adoptions,
    String id = 'a1',
    Size size = desktop,
  }) async {
    animals = InMemoryAnimalRepository()
      ..seed(
        completeAnimal('a1', status: AnimalStatus.published, publishedAt: now),
      )
      ..seed(
        completeAnimal(
          'a2',
          name: 'Mel',
          status: AnimalStatus.published,
          publishedAt: now,
        ),
      );
    env = await pumpApp(
      tester,
      size: size,
      signedIn: false,
      animals: animals,
      adoptions: adoptions,
      location: '/animais/$id',
      clock: AppClock(() => now),
    );
    await reveal(tester, find.text('Quero adotar'));
    await tester.tap(find.text('Quero adotar'));
    await tester.pumpAndSettle();
  }

  Future<void> fill(
    WidgetTester tester, {
    String name = 'Ana Teste',
    String phone = '(16) 90000-0000',
    String email = ' Ana@exemplo.test ',
    String message = 'Quero muito um companheiro.',
  }) async {
    await tester.enterText(textFieldLabeled('Nome completo'), name);
    await tester.enterText(textFieldLabeled('Telefone'), phone);
    await tester.enterText(textFieldLabeled('E-mail'), email);
    await tester.enterText(textFieldLabeled(question), message);
    await tester.pump();
  }

  Future<void> send(WidgetTester tester, {bool human = true}) async {
    if (human) now = now.add(const Duration(seconds: 10));
    await reveal(tester, find.text('Enviar pedido'));
    await tester.tap(find.text('Enviar pedido'));
    await tester.pumpAndSettle();
  }

  group('Validação (RF-10, RF-12)', () {
    testWidgets(
      'campos vazios mostram um erro por campo e levam o foco ao primeiro (CA-16)',
      (tester) async {
        await openForm(tester);
        await send(tester);
        expect(find.text('Informe seu nome completo.'), findsOneWidget);
        expect(find.textContaining('telefone com DDD'), findsOneWidget);
        expect(find.textContaining('e-mail válido'), findsOneWidget);
        expect(find.textContaining('Conte o que fez'), findsOneWidget);
        expect(env.adoptions.submitCalls, 0);
        expect(fieldHasFocus(tester, 'Nome completo'), isTrue);
      },
    );

    testWidgets('e-mail inválido, telefone curto e textos longos (CA-16)', (
      tester,
    ) async {
      await openForm(tester);
      await fill(
        tester,
        phone: '3333-4444',
        email: 'sem-arroba',
        message: 'x' * 1001,
      );
      await send(tester);
      expect(find.text('Informe seu nome completo.'), findsNothing);
      expect(find.textContaining('telefone com DDD'), findsOneWidget);
      expect(find.textContaining('e-mail válido'), findsOneWidget);
      expect(find.text('Use até 1000 caracteres.'), findsOneWidget);
      expect(env.adoptions.submitCalls, 0);
      expect(fieldHasFocus(tester, 'Telefone'), isTrue);
    });

    testWidgets(
      'depois da primeira tentativa o erro some ao corrigir o campo',
      (tester) async {
        await openForm(tester);
        await send(tester);
        expect(find.text('Informe seu nome completo.'), findsOneWidget);
        await tester.enterText(textFieldLabeled('Nome completo'), 'Ana Teste');
        await tester.pump();
        expect(find.text('Informe seu nome completo.'), findsNothing);
      },
    );
  });

  group('Contador de caracteres', () {
    testWidgets('acompanha a digitação da resposta desde a primeira letra', (
      tester,
    ) async {
      await openForm(tester);
      expect(find.text('0/1000'), findsOneWidget);
      await tester.enterText(textFieldLabeled(question), 'Quero adotar');
      await tester.pump();
      expect(find.text('12/1000'), findsOneWidget);
      await tester.enterText(textFieldLabeled(question), 'x' * 1001);
      await tester.pump();
      expect(find.text('1001/1000'), findsOneWidget);
    });
  });

  group('Máscaras (telefone e e-mail)', () {
    String valueOf(WidgetTester tester, String label) => tester
        .widget<EditableText>(
          find.descendant(
            of: textFieldLabeled(label),
            matching: find.byType(EditableText),
          ),
        )
        .controller
        .text;

    testWidgets(
      'o telefone é formatado enquanto se digita e só aceita números',
      (tester) async {
        await openForm(tester);
        await tester.enterText(textFieldLabeled('Telefone'), '16');
        expect(valueOf(tester, 'Telefone'), '(16');
        await tester.enterText(textFieldLabeled('Telefone'), '16933334444');
        expect(valueOf(tester, 'Telefone'), '(16) 93333-4444');
        await tester.enterText(textFieldLabeled('Telefone'), '1633ab334444');
        expect(valueOf(tester, 'Telefone'), '(16) 3333-4444');
      },
    );

    testWidgets(
      'o e-mail fica sem espaços e em minúsculas, e é enviado assim',
      (tester) async {
        await openForm(tester);
        await fill(
          tester,
          phone: '16933334444',
          email: ' Ana.Teste@exemplo.test ',
        );
        expect(valueOf(tester, 'E-mail'), 'ana.teste@exemplo.test');
        expect(valueOf(tester, 'Telefone'), '(16) 93333-4444');
        await send(tester);
        final sent = env.adoptions.submitted.single;
        expect(sent.email, 'ana.teste@exemplo.test');
        expect(sent.phone, '16933334444');
      },
    );
  });

  group('Envio (RF-12)', () {
    testWidgets('grava o pedido normalizado e confirma (CA-17)', (
      tester,
    ) async {
      await openForm(tester);
      await fill(tester);
      await send(tester);
      final sent = env.adoptions.submitted.single;
      expect(sent.animalId, 'a1');
      expect(sent.name, 'Ana Teste');
      expect(sent.phone, '16900000000');
      expect(sent.email, 'ana@exemplo.test');
      expect(sent.message, 'Quero muito um companheiro.');
      expect(sent.requestId, 'a1_ana@exemplo.test');
      expect(find.textContaining('Pedido enviado'), findsOneWidget);
      expect(find.textContaining('entrará em contato'), findsOneWidget);
      expect(textFieldLabeled('Nome completo'), findsNothing);
    });

    testWidgets('toques repetidos gravam um único pedido (CA-18)', (
      tester,
    ) async {
      final adoptions = InMemoryAdoptionRepository()
        ..submitGate = Completer<void>();
      await openForm(tester, adoptions: adoptions);
      await fill(tester);
      now = now.add(const Duration(seconds: 10));
      await reveal(tester, find.text('Enviar pedido'));
      await tester.tap(find.text('Enviar pedido'));
      await tester.pump();
      expect(find.text('Enviando…'), findsOneWidget);
      for (var i = 0; i < 3; i++) {
        await tester.tap(find.text('Enviando…'), warnIfMissed: false);
        await tester.pump();
      }
      adoptions.submitGate!.complete();
      await tester.pumpAndSettle();
      expect(adoptions.submitCalls, 1);
      expect(adoptions.all, hasLength(1));
    });

    testWidgets('falha mantém os dados e permite tentar de novo (CA-19)', (
      tester,
    ) async {
      final adoptions = InMemoryAdoptionRepository()..failNextSubmit = true;
      await openForm(tester, adoptions: adoptions);
      await fill(tester);
      await send(tester);
      expect(
        find.textContaining('Não foi possível enviar agora'),
        findsOneWidget,
      );
      expect(find.textContaining('Pedido enviado'), findsNothing);
      EditableText field(String label) => tester.widget<EditableText>(
        find.descendant(
          of: textFieldLabeled(label),
          matching: find.byType(EditableText),
        ),
      );
      expect(field('Nome completo').controller.text, 'Ana Teste');
      expect(field('Telefone').controller.text, '(16) 90000-0000');
      expect(field(question).controller.text, 'Quero muito um companheiro.');
      await send(tester);
      expect(find.textContaining('Pedido enviado'), findsOneWidget);
      expect(adoptions.all, hasLength(1));
    });
  });

  group('Recusas (RF-13, RF-14)', () {
    AdoptionRequest existing(
      String animalId, {
      String email = 'ana@exemplo.test',
    }) => AdoptionRequest(
      id: '${animalId}_$email',
      animalId: animalId,
      name: 'Ana Teste',
      phone: '16900000000',
      email: email,
      message: 'x',
      status: AdoptionRequestStatus.newRequest,
      createdAt: DateTime(2026, 11, 1),
    );

    testWidgets('mesmo e-mail pedindo o mesmo animal: mensagem única (CA-20)', (
      tester,
    ) async {
      final adoptions = InMemoryAdoptionRepository()..seed(existing('a1'));
      await openForm(tester, adoptions: adoptions);
      await fill(tester);
      await send(tester);
      expect(
        find.textContaining('Não foi possível registrar este pedido'),
        findsOneWidget,
      );
      expect(
        find.textContaining('já pediu este animal ou já pediu 3'),
        findsOneWidget,
      );
      expect(adoptions.all, hasLength(1));
      expect(textFieldLabeled('Nome completo'), findsOneWidget);
    });

    testWidgets('quarto animal: mensagem única (CA-21)', (tester) async {
      final adoptions = InMemoryAdoptionRepository()
        ..seed(existing('x1'))
        ..seed(existing('x2'))
        ..seed(existing('x3'));
      await openForm(tester, adoptions: adoptions);
      await fill(tester);
      await send(tester);
      expect(
        find.textContaining('Não foi possível registrar este pedido'),
        findsOneWidget,
      );
      expect(adoptions.all, hasLength(3));
    });

    testWidgets('outro e-mail não é afetado', (tester) async {
      final adoptions = InMemoryAdoptionRepository()
        ..seed(existing('x1'))
        ..seed(existing('x2'))
        ..seed(existing('x3'));
      await openForm(tester, adoptions: adoptions);
      await fill(tester, email: 'bia@exemplo.test');
      await send(tester);
      expect(find.textContaining('Pedido enviado'), findsOneWidget);
    });
  });

  group('Robôs (RF-15)', () {
    testWidgets('preencher rápido demais finge sucesso e não grava (CA-22)', (
      tester,
    ) async {
      await openForm(tester);
      await fill(tester);
      await send(tester, human: false);
      expect(find.textContaining('Pedido enviado'), findsOneWidget);
      expect(env.adoptions.submitCalls, 0);
      expect(env.adoptions.all, isEmpty);
    });

    test('campo-isca preenchido finge sucesso e não grava (CA-22)', () async {
      final repo = InMemoryAdoptionRepository();
      var t = DateTime(2026, 11, 8, 10);
      final controller = AdoptionFormController(
        repo,
        animalId: 'a1',
        clock: AppClock(() => t),
      );
      controller
        ..setName('Ana Teste')
        ..setPhone('16900000000')
        ..setEmail('ana@exemplo.test')
        ..setMessage('Quero.')
        ..setWebsite('http://spam.example');
      t = t.add(const Duration(minutes: 1));
      expect(await controller.submit(), isNull);
      expect(controller.isSent, isTrue);
      expect(repo.submitCalls, 0);
    });

    test('depois do tempo mínimo e sem isca grava de verdade', () async {
      final repo = InMemoryAdoptionRepository();
      var t = DateTime(2026, 11, 8, 10);
      final controller = AdoptionFormController(
        repo,
        animalId: 'a1',
        clock: AppClock(() => t),
      );
      controller
        ..setName('Ana Teste')
        ..setPhone('16900000000')
        ..setEmail('ana@exemplo.test')
        ..setMessage('Quero.');
      t = t.add(const Duration(seconds: 3));
      await controller.submit();
      expect(repo.submitCalls, 1);
    });
  });
}
