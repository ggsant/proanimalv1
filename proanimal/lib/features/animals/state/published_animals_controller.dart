import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../shared/load_state.dart';
import '../data/animal_repository.dart';
import '../models/animal.dart';
import '../models/animal_enums.dart';
import '../models/animal_filters.dart';

/// Animais publicados para a home, lidos em tempo real, com busca e filtros
/// aplicados no navegador. Funciona sem login.
class PublishedAnimalsController extends ChangeNotifier {
  PublishedAnimalsController(this._repository);

  final AnimalRepository _repository;
  StreamSubscription<List<Animal>>? _subscription;
  LoadState<List<Animal>> _state = const LoadState.loading();
  AnimalFilters _filters = const AnimalFilters();

  /// Todos os publicados (sem busca nem filtros).
  LoadState<List<Animal>> get state => _state;

  AnimalFilters get filters => _filters;

  /// Os publicados que passam pela busca e pelos filtros.
  List<Animal> get visible => switch (_state) {
    LoadStateData<List<Animal>>(:final value) => applyAnimalFilters(
      value,
      _filters,
    ),
    _ => const [],
  };

  /// Os publicados **Disponível**, do publicado mais recente ao mais antigo
  /// (sem data, por último), sem busca nem filtros. Alimenta a página inicial.
  List<Animal> get featured => switch (_state) {
    LoadStateData<List<Animal>>(:final value) => featuredAnimals(value),
    _ => const [],
  };

  void setQuery(String value) => _update(_filters.copyWith(query: value));

  void setSpecies(AnimalSpecies? value) =>
      _update(_filters.copyWith(species: value));

  void setSize(AnimalSize? value) => _update(_filters.copyWith(size: value));

  void setSex(AnimalSex? value) => _update(_filters.copyWith(sex: value));

  void setAgeGroup(AnimalAgeGroup? value) =>
      _update(_filters.copyWith(ageGroup: value));

  /// Tira a busca e todos os filtros.
  void clearFilters() => _update(const AnimalFilters());

  void _update(AnimalFilters next) {
    if (next == _filters) return;
    _filters = next;
    notifyListeners();
  }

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

/// Os animais Disponível, do publicado mais recente ao mais antigo (sem data
/// de publicação, por último; empate mantém a ordem recebida).
List<Animal> featuredAnimals(List<Animal> animals) {
  final available = [
    for (final a in animals)
      if (a.availability == AnimalAvailability.available) a,
  ];
  final indexed = available.asMap().entries.toList()
    ..sort((x, y) {
      final a = x.value.publishedAt;
      final b = y.value.publishedAt;
      if (a == null && b == null) return x.key.compareTo(y.key);
      if (a == null) return 1;
      if (b == null) return -1;
      final byDate = b.compareTo(a);
      return byDate != 0 ? byDate : x.key.compareTo(y.key);
    });
  return [for (final e in indexed) e.value];
}
