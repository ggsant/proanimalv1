import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../shared/load_state.dart';
import '../data/animal_repository.dart';
import '../models/animal.dart';

/// Um animal publicado, para a página de detalhe, lido em tempo real. O valor
/// `null` significa "não encontrado" (inexistente, rascunho ou retirado).
class PublishedAnimalController extends ChangeNotifier {
  PublishedAnimalController(this._repository, this.animalId);

  final AnimalRepository _repository;
  final String animalId;
  StreamSubscription<Animal?>? _subscription;
  LoadState<Animal?> _state = const LoadState.loading();

  LoadState<Animal?> get state => _state;

  void start() {
    unawaited(_subscription?.cancel());
    _state = const LoadState.loading();
    notifyListeners();
    _subscription = _repository
        .watchPublishedAnimal(animalId)
        .listen(
          (animal) {
            _state = LoadState.data(animal);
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
