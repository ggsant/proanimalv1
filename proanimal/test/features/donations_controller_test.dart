import 'package:flutter_test/flutter_test.dart';
import 'package:proanimal/features/donations/models/donation_status.dart';
import 'package:proanimal/features/donations/models/donation_type.dart';
import 'package:proanimal/features/donations/state/donations_controller.dart';
import 'package:proanimal/shared/app_clock.dart';
import 'package:proanimal/shared/load_state.dart';

import '../support/donation_fakes.dart';

void main() {
  final now = DateTime(2026, 11, 10, 12);
  late InMemoryDonationRepository repo;
  late DonationsController controller;

  // Cenário do print: 2 pendentes, 3 confirmadas, 1 não recebida.
  void seedScenario() {
    repo.seed(
      fakeDonation(
        'a',
        donorName: 'Marcos Exemplo',
        donatedAt: DateTime(2026, 11, 10),
        amountCents: 15000,
      ),
    );
    repo.seed(
      fakeDonation(
        'b',
        type: DonationType.materials,
        donorName: 'Padaria Exemplo',
        donatedAt: DateTime(2026, 11, 9),
        itemName: 'Ração para cães adultos',
        quantity: '30 kg',
      ),
    );
    repo.seed(
      fakeDonation(
        'c',
        donorName: 'Luciana Teste',
        status: DonationStatus.confirmed,
        donatedAt: DateTime(2026, 11, 5),
        amountCents: 8000,
      ),
    );
    repo.seed(
      fakeDonation(
        'd',
        type: DonationType.materials,
        donorName: 'Clínica Exemplo',
        status: DonationStatus.confirmed,
        donatedAt: DateTime(2026, 11, 2),
        itemName: 'Vermífugo',
        quantity: '12 caixas',
        method: 'Retirada pela equipe',
      ),
    );
    repo.seed(
      fakeDonation(
        'e',
        donorName: 'Anônimo Teste',
        showName: false,
        status: DonationStatus.confirmed,
        donatedAt: DateTime(2026, 10, 27),
        amountCents: 30000,
        method: 'Transferência',
      ),
    );
    repo.seed(
      fakeDonation(
        'f',
        donorName: 'Sérgio Teste',
        status: DonationStatus.notReceived,
        donatedAt: DateTime(2026, 10, 23),
        amountCents: 5000,
        method: 'Boleto',
      ),
    );
  }

  Future<void> started() async {
    controller.start();
    await pumpEventQueue();
  }

  setUp(() {
    repo = InMemoryDonationRepository(clock: () => now);
    controller = DonationsController(repo, clock: AppClock(() => now));
    addTearDown(controller.dispose);
  });

  test('carrega em tempo real, da mais recente para a mais antiga', () async {
    seedScenario();
    expect(controller.state, isA<LoadStateLoading<List<dynamic>>>());
    await started();
    expect(controller.donations.map((d) => d.id), [
      'a',
      'b',
      'c',
      'd',
      'e',
      'f',
    ]);
  });

  test('falha ao carregar vira estado de erro e start tenta de novo', () async {
    repo.failWatch = true;
    await started();
    expect(controller.state, isA<LoadStateError<List<dynamic>>>());
    repo.failWatch = false;
    await started();
    expect(controller.state, isA<LoadStateData<List<dynamic>>>());
  });

  test('CA-16: filtros e contagens', () async {
    seedScenario();
    await started();
    expect(controller.countFor(DonationFilter.all), 6);
    expect(controller.countFor(DonationFilter.pending), 2);
    expect(controller.countFor(DonationFilter.money), 4);
    expect(controller.countFor(DonationFilter.materials), 2);

    controller.setFilter(DonationFilter.materials);
    expect(controller.visible.map((d) => d.id), ['b', 'd']);
    controller.setFilter(DonationFilter.pending);
    expect(controller.visible.map((d) => d.id), ['a', 'b']);
  });

  test(
    'CA-16: busca ignora maiúsculas e acentos e combina com o filtro',
    () async {
      seedScenario();
      await started();
      controller.setQuery('RACAO');
      expect(controller.visible.map((d) => d.id), ['b']);
      controller.setQuery('serg');
      expect(controller.visible.map((d) => d.id), ['f']);
      controller.setQuery('boleto');
      expect(controller.visible.map((d) => d.id), ['f']);
      controller.setQuery('12 caixas');
      expect(controller.visible.map((d) => d.id), ['d']);

      controller.setQuery('exemplo');
      controller.setFilter(DonationFilter.pending);
      expect(controller.visible.map((d) => d.id), ['a', 'b']);
      // As contagens dos chips não mudam com a busca.
      expect(controller.countFor(DonationFilter.all), 6);

      controller.setQuery('nada disso');
      expect(controller.visible, isEmpty);
      controller.clearSearchAndFilter();
      expect(controller.visible, hasLength(6));
    },
  );

  test('CA-15: cartões-resumo (30 dias pela data da confirmação)', () async {
    seedScenario();
    await started();
    expect(controller.pendingCount, 2);
    expect(controller.confirmedLast30Count, 3);
    // R$ 80,00 + R$ 300,00; a de materiais e as não confirmadas não entram.
    expect(controller.moneyLast30Cents, 38000);
  });

  test('CA-15: confirmada há mais de 30 dias não entra nos cartões', () async {
    repo.seed(
      fakeDonation(
        'velha',
        status: DonationStatus.confirmed,
        donatedAt: DateTime(2026, 9, 1),
        confirmedAt: DateTime(2026, 9, 1),
        amountCents: 99900,
      ),
    );
    // Doada há muito, mas confirmada ontem: conta.
    repo.seed(
      fakeDonation(
        'recente',
        status: DonationStatus.confirmed,
        donatedAt: DateTime(2026, 8, 1),
        confirmedAt: DateTime(2026, 11, 9),
        amountCents: 1000,
      ),
    );
    await started();
    expect(controller.confirmedLast30Count, 1);
    expect(controller.moneyLast30Cents, 1000);
  });

  test('CA-14: confirmar atualiza a lista, o contador e os cartões', () async {
    seedScenario();
    await started();
    await controller.confirm(controller.byId('a')!);
    await pumpEventQueue();
    expect(controller.byId('a')!.status, DonationStatus.confirmed);
    expect(controller.pendingCount, 1);
    expect(controller.confirmedLast30Count, 4);
    expect(controller.moneyLast30Cents, 53000);
  });

  test('CA-18: não recebida e correção de situação', () async {
    seedScenario();
    await started();
    await controller.markNotReceived(controller.byId('a')!);
    await pumpEventQueue();
    expect(controller.byId('a')!.status, DonationStatus.notReceived);
    expect(controller.pendingCount, 1);

    // Corrige: de confirmada para pendente, e de não recebida para confirmada.
    await controller.setStatus(controller.byId('c')!, DonationStatus.pending);
    await controller.setStatus(controller.byId('f')!, DonationStatus.confirmed);
    await pumpEventQueue();
    expect(controller.byId('c')!.status, DonationStatus.pending);
    expect(controller.byId('c')!.confirmedAt, isNull);
    expect(controller.byId('f')!.status, DonationStatus.confirmed);
    expect(controller.pendingCount, 2);
  });

  test('CA-21: excluir remove a doação das contagens', () async {
    seedScenario();
    await started();
    await controller.remove(controller.byId('a')!);
    await pumpEventQueue();
    expect(controller.byId('a'), isNull);
    expect(controller.countFor(DonationFilter.all), 5);
    expect(controller.pendingCount, 1);
  });

  test('falha ao gravar mostra mensagem e a lista continua igual', () async {
    seedScenario();
    await started();
    repo.failWrites = true;
    await controller.confirm(controller.byId('a')!);
    expect(controller.actionError, isNotNull);
    expect(controller.byId('a')!.status, DonationStatus.pending);
    expect(controller.isWorking('a'), isFalse);
    repo.failWrites = false;
    await controller.confirm(controller.byId('a')!);
    expect(controller.actionError, isNull);
  });
}
