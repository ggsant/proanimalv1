import 'dart:async';
import 'dart:typed_data';

import 'package:proanimal/features/animals/data/animal_repository.dart';
import 'package:proanimal/features/animals/data/photo_compressor.dart';
import 'package:proanimal/features/animals/models/animal.dart';
import 'package:proanimal/features/animals/models/animal_enums.dart';
import 'package:proanimal/features/adoptions/data/adoption_repository.dart';
import 'package:proanimal/features/adoptions/models/adoption_application.dart';
import 'package:proanimal/features/adoptions/models/adoption_failure.dart';
import 'package:proanimal/features/adoptions/models/adoption_request.dart';
import 'package:proanimal/features/adoptions/models/adoption_request_status.dart';
import 'package:proanimal/features/auth/data/auth_repository.dart';
import 'package:proanimal/features/auth/models/auth_user.dart';

/// Repositório de animais em memória, para testes. Emite em tempo real, como o
/// Firestore, e permite injetar falhas.
class InMemoryAnimalRepository implements AnimalRepository {
  InMemoryAnimalRepository({DateTime Function()? clock})
    : clock = clock ?? DateTime.now;

  DateTime Function() clock;
  final Map<String, Animal> _animals = {};
  final StreamController<void> _changes = StreamController<void>.broadcast();
  int _sequence = 0;

  /// Faz o próximo `save` falhar.
  bool failNextSave = false;

  /// Faz os fluxos `watch…` emitirem erro.
  bool failWatch = false;

  /// Atraso artificial de `save` (para testar o estado "salvando").
  Completer<void>? saveGate;

  /// Segura a primeira emissão dos fluxos `watch…` (para testar "carregando").
  Completer<void>? watchGate;

  /// Faz publicar e retirar a publicação falharem.
  bool failPublish = false;

  /// Faz `get` falhar (leitura de um animal para editar).
  bool failGet = false;

  int saveCalls = 0;

  List<Animal> get all => _sorted(_animals.values);

  List<Animal> _sorted(Iterable<Animal> items) =>
      items.toList()..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

  Stream<List<Animal>> _watch(List<Animal> Function() read) async* {
    final gate = watchGate;
    if (gate != null) await gate.future;
    if (failWatch) throw StateError('sem permissão');
    yield read();
    await for (final _ in _changes.stream) {
      if (failWatch) throw StateError('sem permissão');
      yield read();
    }
  }

  @override
  Stream<List<Animal>> watchAll() => _watch(() => all);

  @override
  Stream<List<Animal>> watchPublished() => _watch(
    () =>
        (_animals.values.where((a) => a.isPublished).toList()
          ..sort((a, b) => b.publishedAt!.compareTo(a.publishedAt!))),
  );

  @override
  Stream<Animal?> watchPublishedAnimal(String id) async* {
    final gate = watchGate;
    if (gate != null) await gate.future;
    if (failWatch) throw StateError('sem rede');
    Animal? read() {
      final a = _animals[id];
      return a != null && a.isPublished ? a : null;
    }

    yield read();
    await for (final _ in _changes.stream) {
      yield read();
    }
  }

  @override
  Future<Animal?> get(String id) async {
    if (failGet) throw StateError('sem rede');
    return _animals[id];
  }

  @override
  String newId() => 'animal-${_sequence++}';

  @override
  Future<Animal> save(Animal animal) async {
    saveCalls++;
    final gate = saveGate;
    if (gate != null) await gate.future;
    if (failNextSave) {
      failNextSave = false;
      throw StateError('falha ao gravar');
    }
    final stored = animal.copyWith(updatedAt: clock());
    _animals[stored.id] = stored;
    _changes.add(null);
    return stored;
  }

  @override
  Future<void> publish(String id) async {
    if (failPublish) throw StateError('falha ao publicar');
    final a = _animals[id]!;
    _animals[id] = a.copyWith(
      status: AnimalStatus.published,
      publishedAt: clock(),
      updatedAt: clock(),
    );
    _changes.add(null);
  }

  @override
  Future<void> unpublish(String id) async {
    if (failPublish) throw StateError('falha ao retirar');
    final a = _animals[id]!;
    _animals[id] = a.copyWith(
      status: AnimalStatus.draft,
      publishedAt: null,
      updatedAt: clock(),
    );
    _changes.add(null);
  }

  /// Coloca um animal direto, sem passar por `save` (para montar cenários).
  Animal seed(Animal animal) {
    _animals[animal.id] = animal;
    _changes.add(null);
    return animal;
  }
}

/// Login falso: contas `email → senha`, e UIDs administradores.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({
    Map<String, String>? accounts,
    Set<String>? adminUids,
    AuthUser? signedIn,
  }) : accounts = accounts ?? {'ana@exemplo.test': 'senha-correta'},
       adminUids = adminUids ?? {'uid-ana'},
       _current = signedIn;

  final Map<String, String> accounts;
  final Set<String> adminUids;
  AuthUser? _current;
  final StreamController<AuthUser?> _controller =
      StreamController<AuthUser?>.broadcast();

  /// Faz `isAdmin` falhar por rede.
  bool failIsAdmin = false;

  AuthUser? get current => _current;

  @override
  Future<AuthUser?> restoreSession() async => _current;

  @override
  Stream<AuthUser?> userChanges() => _controller.stream;

  @override
  Future<AuthUser> signIn(String email, String password) async {
    if (accounts[email] != password) {
      throw const AuthFailure(AuthFailureKind.invalidCredentials);
    }
    final user = AuthUser(uid: 'uid-${email.split('@').first}', email: email);
    _current = user;
    _controller.add(user);
    return user;
  }

  @override
  Future<void> signOut() async {
    _current = null;
    _controller.add(null);
  }

  @override
  Future<bool> isAdmin(String uid) async {
    if (failIsAdmin) throw const AuthFailure(AuthFailureKind.network);
    return adminUids.contains(uid);
  }
}

/// Compressor falso: devolve os mesmos bytes (ou falha).
class FakePhotoCompressor extends PhotoCompressor {
  FakePhotoCompressor({this.fail = false});

  bool fail;
  int calls = 0;

  @override
  Future<Uint8List> compress(Uint8List input, {ImageTarget? target}) async {
    calls++;
    if (fail) throw const PhotoCompressionException('imagem inválida');
    return input;
  }
}

/// Pedidos de adoção em memória. Imita as regras do Firestore: um pedido por
/// animal e por e-mail, no máximo 3 animais por e-mail, e apagar um pedido
/// não devolve a vaga.
class InMemoryAdoptionRepository implements AdoptionRepository {
  InMemoryAdoptionRepository({DateTime Function()? clock})
    : clock = clock ?? DateTime.now;

  DateTime Function() clock;
  final Map<String, AdoptionRequest> _requests = {};
  final Map<String, int> _counters = {};
  final StreamController<void> _changes = StreamController<void>.broadcast();

  /// Faz o próximo `submit` falhar como falha de rede.
  bool failNextSubmit = false;

  /// Faz `watchAll` emitir erro.
  bool failWatch = false;

  /// Segura o `submit` (para testar o estado "enviando" e toques repetidos).
  Completer<void>? submitGate;

  /// Faz `updateStatus` e `delete` falharem.
  bool failWrites = false;

  /// Animais que aceitam pedidos (as regras consultam o animal).
  Set<String>? acceptingAnimalIds;

  int submitCalls = 0;
  final List<AdoptionApplication> submitted = [];

  List<AdoptionRequest> get all =>
      _requests.values.toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  @override
  Future<void> submit(AdoptionApplication application) async {
    submitCalls++;
    final gate = submitGate;
    if (gate != null) await gate.future;
    if (failNextSubmit) {
      failNextSubmit = false;
      throw const AdoptionFailure(AdoptionFailureKind.unavailable);
    }
    final accepting = acceptingAnimalIds;
    final duplicate = _requests.containsKey(application.requestId);
    final used = _counters[application.email] ?? 0;
    if ((accepting != null && !accepting.contains(application.animalId)) ||
        duplicate ||
        used >= AdoptionLimits.maxAnimalsPerPerson) {
      throw const AdoptionFailure(AdoptionFailureKind.notAccepted);
    }
    submitted.add(application);
    _counters[application.email] = used + 1;
    _requests[application.requestId] = AdoptionRequest(
      id: application.requestId,
      animalId: application.animalId,
      name: application.name,
      phone: application.phone,
      email: application.email,
      message: application.message,
      status: AdoptionRequestStatus.newRequest,
      createdAt: clock(),
    );
    _changes.add(null);
  }

  @override
  Stream<List<AdoptionRequest>> watchAll() async* {
    if (failWatch) throw StateError('sem permissão');
    yield all;
    await for (final _ in _changes.stream) {
      if (failWatch) throw StateError('sem permissão');
      yield all;
    }
  }

  @override
  Future<void> updateStatus(String id, AdoptionRequestStatus status) async {
    if (failWrites) throw StateError('falha ao gravar');
    final r = _requests[id]!;
    _requests[id] = r.copyWith(status: status);
    _changes.add(null);
  }

  @override
  Future<void> delete(String id) async {
    if (failWrites) throw StateError('falha ao apagar');
    _requests.remove(id);
    _changes.add(null);
  }

  /// Coloca um pedido direto (monta cenários da gestão).
  AdoptionRequest seed(AdoptionRequest request) {
    _requests[request.id] = request;
    _counters[request.email] = (_counters[request.email] ?? 0) + 1;
    _changes.add(null);
    return request;
  }
}
