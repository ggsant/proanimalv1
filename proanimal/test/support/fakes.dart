import 'dart:async';
import 'dart:typed_data';

import 'package:proanimal/features/animals/data/animal_repository.dart';
import 'package:proanimal/features/animals/data/photo_compressor.dart';
import 'package:proanimal/features/animals/models/animal.dart';
import 'package:proanimal/features/animals/models/animal_enums.dart';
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
  Future<Uint8List> compress(Uint8List input) async {
    calls++;
    if (fail) throw const PhotoCompressionException('imagem inválida');
    return input;
  }
}
