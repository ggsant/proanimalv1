import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../shared/load_state.dart';
import '../data/animal_repository.dart';
import '../models/animal.dart';
import '../models/animal_field.dart';

/// Lista de animais da gestão, lida do Firestore em tempo real, e as ações de
/// publicar e retirar a publicação.
class AnimalsController extends ChangeNotifier {
  AnimalsController(this._repository);

  final AnimalRepository _repository;
  StreamSubscription<List<Animal>>? _subscription;

  LoadState<List<Animal>> _state = const LoadState.loading();
  String? _actionError;
  final Set<String> _working = {};

  LoadState<List<Animal>> get state => _state;

  /// Os animais carregados (vazio enquanto carrega ou se deu erro).
  List<Animal> get animals => switch (_state) {
    LoadStateData<List<Animal>>(:final value) => value,
    _ => const [],
  };

  /// Mensagem da última ação que falhou (publicar ou retirar).
  String? get actionError => _actionError;

  /// Animais com publicar/retirar em andamento (evita clique duplo).
  bool isWorking(String id) => _working.contains(id);

  /// Começa a ouvir o Firestore. Chamar de novo reinicia a leitura (usado em
  /// "Tentar novamente").
  void start() {
    unawaited(_subscription?.cancel());
    _state = const LoadState.loading();
    notifyListeners();
    _subscription = _repository.watchAll().listen(
      (animals) {
        _state = LoadState.data(animals);
        notifyListeners();
      },
      onError: (Object error) {
        _state = LoadState.error(error);
        notifyListeners();
      },
    );
  }

  /// Publica o animal. Devolve os campos obrigatórios que faltam; se a lista
  /// vier vazia, a publicação foi feita (ou falhou: veja [actionError]).
  Future<List<AnimalField>> publish(Animal animal) async {
    final missing = animal.missingForPublish;
    if (missing.isNotEmpty) return missing;
    await _run(
      animal.id,
      () => _repository.publish(animal.id),
      'Não foi possível publicar ${animal.name}. Tente de novo.',
    );
    return const [];
  }

  /// Retira a publicação (volta para rascunho).
  Future<void> unpublish(Animal animal) => _run(
    animal.id,
    () => _repository.unpublish(animal.id),
    'Não foi possível retirar a publicação de ${animal.name}. Tente de novo.',
  );

  void clearActionError() {
    if (_actionError == null) return;
    _actionError = null;
    notifyListeners();
  }

  Future<void> _run(
    String id,
    Future<void> Function() action,
    String error,
  ) async {
    if (!_working.add(id)) return;
    _actionError = null;
    notifyListeners();
    try {
      await action();
    } on Object {
      _actionError = error;
    } finally {
      _working.remove(id);
      notifyListeners();
    }
  }

  @override
  void dispose() {
    unawaited(_subscription?.cancel());
    super.dispose();
  }
}
