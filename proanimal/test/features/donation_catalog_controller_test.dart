import 'package:flutter_test/flutter_test.dart';
import 'package:proanimal/features/donations/models/donation_limits.dart';
import 'package:proanimal/features/donations/models/donation_need.dart';
import 'package:proanimal/features/donations/models/donation_options.dart';
import 'package:proanimal/features/donations/state/donation_catalog_controller.dart';
import 'package:proanimal/shared/load_state.dart';

import '../support/donation_fakes.dart';

void main() {
  late InMemoryDonationCatalogRepository repo;
  late DonationCatalogController controller;

  Future<void> started() async {
    controller.start();
    await pumpEventQueue();
  }

  void create({List<NewDonationNeed> needs = const []}) {
    repo = InMemoryDonationCatalogRepository(needs: needs);
    controller = DonationCatalogController(repo);
    addTearDown(controller.dispose);
  }

  test(
    'CA-24: sem itens, a lista sugerida tem 12 itens e 4 na lista inicial',
    () async {
      create();
      await started();
      expect(controller.needs, isEmpty);
      await controller.applySuggestedNeeds();
      await pumpEventQueue();
      expect(controller.needs, hasLength(12));
      expect(controller.featuredNeeds.map((n) => n.name), [
        'Ração para cães adultos',
        'Ração para filhotes',
        'Areia sanitária',
        'Cobertores e mantas',
      ]);
    },
  );

  test('aplicar a lista sugerida de novo não duplica itens', () async {
    create(needs: [DonationDefaults.suggestedNeeds.first]);
    await started();
    await controller.applySuggestedNeeds();
    await pumpEventQueue();
    expect(controller.needs, hasLength(12));
  });

  test('CA-24: formas iniciais valem sem lista salva', () async {
    create();
    await started();
    expect(controller.paymentMethods, ['Pix', 'Transferência', 'Boleto']);
    expect(controller.deliveryOptions, [
      'Entrega no abrigo',
      'Retirada pela equipe',
    ]);
  });

  group('CA-22: itens', () {
    test('adiciona com nome, situação e lista inicial', () async {
      create();
      await started();
      final error = await controller.addNeed(
        name: '  Fraldas geriátricas ',
        status: NeedStatus.urgent,
        featured: true,
      );
      await pumpEventQueue();
      expect(error, isNull);
      expect(controller.needs.single.name, 'Fraldas geriátricas');
      expect(controller.needs.single.status, NeedStatus.urgent);
      expect(controller.featuredNeeds, hasLength(1));
    });

    test('recusa nome vazio, curto, longo, repetido e lista cheia', () async {
      create(
        needs: [
          const NewDonationNeed(
            name: 'Areia sanitária',
            status: NeedStatus.low,
            featured: true,
          ),
        ],
      );
      await started();
      Future<String?> add(String name) => controller.addNeed(
        name: name,
        status: NeedStatus.needed,
        featured: false,
      );
      expect(await add(''), isNotNull);
      expect(await add('a'), isNotNull);
      expect(await add('n' * 101), isNotNull);
      expect(await add('  AREIA sanitaria '), 'Este item já está na lista.');
      expect(repo.needs, hasLength(1));

      for (var i = 1; i < DonationLimits.maxNeeds; i++) {
        expect(await add('Item $i'), isNull);
      }
      await pumpEventQueue();
      expect(await add('Item extra'), contains('${DonationLimits.maxNeeds}'));
    });

    test('muda a situação e a lista inicial; remove', () async {
      create(needs: [DonationDefaults.suggestedNeeds.first]);
      await started();
      final need = controller.needs.single;
      await controller.updateNeed(need, status: NeedStatus.inStock);
      await controller.updateNeed(need, featured: false);
      await pumpEventQueue();
      expect(controller.needs.single.status, NeedStatus.inStock);
      expect(controller.featuredNeeds, isEmpty);
      await controller.removeNeed(controller.needs.single);
      await pumpEventQueue();
      expect(controller.needs, isEmpty);
    });

    test('falha ao gravar mostra a mensagem', () async {
      create();
      await started();
      repo.failWrites = true;
      await controller.addNeed(
        name: 'Coleiras',
        status: NeedStatus.needed,
        featured: false,
      );
      expect(controller.actionError, isNotNull);
      expect(controller.isWorking, isFalse);
    });

    test('erro de leitura vira estado de erro', () async {
      create();
      repo.failWatch = true;
      await started();
      expect(controller.needsState, isA<LoadStateError<List<dynamic>>>());
      // Sem as listas salvas valem os valores iniciais.
      expect(controller.paymentMethods, isNotEmpty);
    });
  });

  group('CA-23: meios e formas', () {
    test('adiciona e remove meios e formas de entrega', () async {
      create();
      await started();
      expect(await controller.addPaymentMethod('Cartão'), isNull);
      expect(await controller.addDeliveryOption('Entrega em casa'), isNull);
      await pumpEventQueue();
      expect(controller.paymentMethods, contains('Cartão'));
      expect(controller.deliveryOptions, contains('Entrega em casa'));
      expect(repo.options.paymentMethods, contains('Cartão'));

      expect(await controller.removePaymentMethod('Boleto'), isNull);
      expect(await controller.removeDeliveryOption('Entrega em casa'), isNull);
      await pumpEventQueue();
      expect(controller.paymentMethods, isNot(contains('Boleto')));
      expect(controller.deliveryOptions, [
        'Entrega no abrigo',
        'Retirada pela equipe',
      ]);
    });

    test('recusa nome repetido, vazio e remover o último', () async {
      create();
      await started();
      expect(await controller.addPaymentMethod('pix'), 'Já está na lista.');
      expect(await controller.addPaymentMethod('  '), isNotNull);
      expect(await controller.addDeliveryOption('x' * 61), isNotNull);

      await controller.removeDeliveryOption('Retirada pela equipe');
      await pumpEventQueue();
      expect(
        await controller.removeDeliveryOption('Entrega no abrigo'),
        contains('pelo menos'),
      );
      expect(controller.deliveryOptions, ['Entrega no abrigo']);
    });

    test('lista salva pela ONG substitui os valores iniciais', () async {
      create();
      await repo.saveOptions(
        const DonationOptions(
          paymentMethods: ['Pix'],
          deliveryOptions: ['Retirada pela equipe'],
        ),
      );
      await started();
      expect(controller.paymentMethods, ['Pix']);
      expect(controller.deliveryOptions, ['Retirada pela equipe']);
    });
  });
}
