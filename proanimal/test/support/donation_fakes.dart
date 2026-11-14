import 'dart:async';

import 'package:proanimal/features/donations/data/donation_catalog_repository.dart';
import 'package:proanimal/features/donations/data/donation_repository.dart';
import 'package:proanimal/features/donations/models/donation.dart';
import 'package:proanimal/features/donations/models/donation_failure.dart';
import 'package:proanimal/features/donations/models/donation_need.dart';
import 'package:proanimal/features/donations/models/donation_options.dart';
import 'package:proanimal/features/donations/models/donation_status.dart';
import 'package:proanimal/features/donations/models/donation_type.dart';

/// Doações em memória. Emite em tempo real, como o Firestore, e permite
/// injetar falhas.
class InMemoryDonationRepository implements DonationRepository {
  InMemoryDonationRepository({DateTime Function()? clock})
    : clock = clock ?? DateTime.now;

  DateTime Function() clock;
  final Map<String, Donation> _donations = {};
  final StreamController<void> _changes = StreamController<void>.broadcast();
  int _sequence = 0;

  /// Faz o próximo `submit` falhar como falha de rede.
  bool failNextSubmit = false;

  /// Faz o próximo `submit` ser recusado pelas regras.
  bool rejectNextSubmit = false;

  /// Faz `watchAll` emitir erro.
  bool failWatch = false;

  /// Faz `updateStatus` e `delete` falharem.
  bool failWrites = false;

  /// Segura o `submit` (para testar o estado "enviando" e toques repetidos).
  Completer<void>? submitGate;

  /// Segura a primeira emissão de `watchAll` (para testar "carregando").
  Completer<void>? watchGate;

  int submitCalls = 0;
  final List<NewDonation> submitted = [];

  List<Donation> get all =>
      _donations.values.toList()
        ..sort((a, b) => b.donatedAt.compareTo(a.donatedAt));

  @override
  Future<void> submit(NewDonation donation) async {
    submitCalls++;
    final gate = submitGate;
    if (gate != null) await gate.future;
    if (failNextSubmit) {
      failNextSubmit = false;
      throw const DonationFailure(DonationFailureKind.unavailable);
    }
    if (rejectNextSubmit) {
      rejectNextSubmit = false;
      throw const DonationFailure(DonationFailureKind.notAccepted);
    }
    submitted.add(donation);
    final now = clock();
    final id = 'd${++_sequence}';
    _donations[id] = Donation(
      id: id,
      type: donation.type,
      donorName: donation.donorName,
      phone: donation.phone,
      showName: donation.showName,
      status: donation.status,
      method: donation.method,
      origin: donation.origin,
      donatedAt: donation.donatedAt ?? now,
      createdAt: now,
      amountCents: donation.amountCents,
      itemName: donation.itemName,
      quantity: donation.quantity,
      message: donation.message,
      confirmedAt: donation.status == DonationStatus.confirmed ? now : null,
    );
    _changes.add(null);
  }

  @override
  Stream<List<Donation>> watchAll() async* {
    final gate = watchGate;
    if (gate != null) await gate.future;
    if (failWatch) throw StateError('sem permissão');
    yield all;
    await for (final _ in _changes.stream) {
      if (failWatch) throw StateError('sem permissão');
      yield all;
    }
  }

  @override
  Future<void> updateStatus(String id, DonationStatus status) async {
    if (failWrites) throw StateError('falha ao gravar');
    final d = _donations[id]!;
    _donations[id] = Donation(
      id: d.id,
      type: d.type,
      donorName: d.donorName,
      phone: d.phone,
      showName: d.showName,
      status: status,
      method: d.method,
      origin: d.origin,
      donatedAt: d.donatedAt,
      createdAt: d.createdAt,
      amountCents: d.amountCents,
      itemName: d.itemName,
      quantity: d.quantity,
      message: d.message,
      confirmedAt: status == DonationStatus.confirmed ? clock() : null,
    );
    _changes.add(null);
  }

  @override
  Future<void> delete(String id) async {
    if (failWrites) throw StateError('falha ao apagar');
    _donations.remove(id);
    _changes.add(null);
  }

  /// Coloca uma doação direto (monta cenários da gestão).
  Donation seed(Donation donation) {
    _donations[donation.id] = donation;
    _changes.add(null);
    return donation;
  }
}

/// Atalho para montar doações de teste (dados fictícios).
Donation fakeDonation(
  String id, {
  DonationType type = DonationType.money,
  String donorName = 'Doador Teste',
  String phone = '16900000000',
  bool showName = true,
  DonationStatus status = DonationStatus.pending,
  String? method,
  DonationOrigin origin = DonationOrigin.public,
  required DateTime donatedAt,
  int? amountCents,
  String? itemName,
  String? quantity,
  String? message,
  DateTime? confirmedAt,
}) => Donation(
  id: id,
  type: type,
  donorName: donorName,
  phone: phone,
  showName: showName,
  status: status,
  method: method ?? (type == DonationType.money ? 'Pix' : 'Entrega no abrigo'),
  origin: origin,
  donatedAt: donatedAt,
  createdAt: donatedAt,
  amountCents: type == DonationType.money ? (amountCents ?? 5000) : null,
  itemName: type == DonationType.materials
      ? (itemName ?? 'Ração para filhotes')
      : null,
  quantity: type == DonationType.materials ? (quantity ?? '10 kg') : null,
  message: message,
  confirmedAt:
      confirmedAt ?? (status == DonationStatus.confirmed ? donatedAt : null),
);

/// Itens necessários e listas em memória.
class InMemoryDonationCatalogRepository implements DonationCatalogRepository {
  InMemoryDonationCatalogRepository({
    List<NewDonationNeed> needs = const [],
    DonationOptions? options,
  }) : _options = options ?? DonationDefaults.options {
    needs.forEach(_add);
  }

  final List<DonationNeed> _needs = [];
  DonationOptions _options;
  final StreamController<void> _changes = StreamController<void>.broadcast();
  int _sequence = 0;

  /// Faz os fluxos `watch…` emitirem erro.
  bool failWatch = false;

  /// Faz as gravações falharem.
  bool failWrites = false;

  List<DonationNeed> get needs => List.unmodifiable(_needs);
  DonationOptions get options => _options;

  void _add(NewDonationNeed need) {
    _needs.add(
      DonationNeed(
        id: 'n${++_sequence}',
        name: need.name,
        status: need.status,
        featured: need.featured,
      ),
    );
  }

  @override
  Stream<List<DonationNeed>> watchNeeds() async* {
    if (failWatch) throw StateError('sem rede');
    yield needs;
    await for (final _ in _changes.stream) {
      yield needs;
    }
  }

  @override
  Stream<DonationOptions> watchOptions() async* {
    if (failWatch) throw StateError('sem rede');
    yield _options;
    await for (final _ in _changes.stream) {
      yield _options;
    }
  }

  void _write() {
    if (failWrites) throw StateError('falha ao gravar');
  }

  @override
  Future<void> addNeed(NewDonationNeed need) async {
    _write();
    _add(need);
    _changes.add(null);
  }

  @override
  Future<void> updateNeed(
    String id, {
    NeedStatus? status,
    bool? featured,
  }) async {
    _write();
    final i = _needs.indexWhere((n) => n.id == id);
    if (i < 0) return;
    _needs[i] = _needs[i].copyWith(
      status: status ?? _needs[i].status,
      featured: featured ?? _needs[i].featured,
    );
    _changes.add(null);
  }

  @override
  Future<void> removeNeed(String id) async {
    _write();
    _needs.removeWhere((n) => n.id == id);
    _changes.add(null);
  }

  @override
  Future<void> addSuggestedNeeds(List<NewDonationNeed> items) async {
    _write();
    items.forEach(_add);
    _changes.add(null);
  }

  @override
  Future<void> saveOptions(DonationOptions options) async {
    _write();
    _options = options;
    _changes.add(null);
  }
}

/// Cenário dos protótipos (hoje = 10/11/2026): 2 pendentes, 3 confirmadas e 1
/// não recebida; 4 financeiras e 2 de materiais. Dados fictícios.
void seedPrintScenario(InMemoryDonationRepository repo) {
  repo
    ..seed(
      fakeDonation(
        'a',
        donorName: 'Marcos Exemplo',
        donatedAt: DateTime(2026, 11, 10),
        amountCents: 15000,
        message: 'Para a castração dos próximos animais.',
      ),
    )
    ..seed(
      fakeDonation(
        'b',
        type: DonationType.materials,
        donorName: 'Padaria Exemplo',
        donatedAt: DateTime(2026, 11, 9),
        itemName: 'Ração para cães adultos',
        quantity: '30 kg',
      ),
    )
    ..seed(
      fakeDonation(
        'c',
        donorName: 'Luciana Teste',
        status: DonationStatus.confirmed,
        donatedAt: DateTime(2026, 11, 5),
        amountCents: 8000,
      ),
    )
    ..seed(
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
    )
    ..seed(
      fakeDonation(
        'e',
        donorName: 'Anônimo Teste',
        showName: false,
        status: DonationStatus.confirmed,
        donatedAt: DateTime(2026, 10, 27),
        amountCents: 30000,
        method: 'Transferência',
      ),
    )
    ..seed(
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
