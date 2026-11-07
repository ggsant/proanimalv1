import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../shared/load_state.dart';
import '../data/animal_repository.dart';
import '../models/animal.dart';

/// Animais publicados para a home, lidos em tempo real. Funciona sem login.
class PublishedAnimalsController extends ChangeNotifier {
  PublishedAnimalsController(this._repository);

  final AnimalRepository _repository;
  StreamSubscription<List<Animal>>? _subscription;
  LoadState<List<Animal>> _state = const LoadState.loading();

  LoadState<List<Animal>> get state => _state;

  /// Começa (ou recomeça, em "Tentar novamente") a ouvir o Firestore.
  void start() {
    unawaited(_subscription?.cancel());
    _state = const LoadState.loading();
    notifyListeners();
    _subscription = _repository.watchPublished().listen(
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

  @override
  void dispose() {
    unawaited(_subscription?.cancel());
    super.dispose();
  }
}
