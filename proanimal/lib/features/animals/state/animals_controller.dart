import 'dart:collection';

import 'package:flutter/foundation.dart';

import '../models/animal.dart';

/// Lista de animais da sessão, somente em memória.
///
/// Nada é gravado em armazenamento do navegador nem enviado a serviço
/// nenhum: ao atualizar a página, tudo se perde.
class AnimalsController extends ChangeNotifier {
  AnimalsController({DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;
  final List<Animal> _animals = [];
  int _sequence = 0;

  /// Animais ordenados do mais recentemente alterado para o mais antigo.
  UnmodifiableListView<Animal> get animals {
    final sorted = [..._animals]
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return UnmodifiableListView(sorted);
  }

  Animal? byId(String id) {
    for (final animal in _animals) {
      if (animal.id == id) return animal;
    }
    return null;
  }

  /// Registro em branco com um identificador novo.
  Animal createBlank() => Animal.blank(id: _newId(), now: _clock());

  /// Grava o animal: atualiza o existente (mesmo id) ou adiciona um novo.
  /// Nunca duplica.
  Animal save(Animal animal) {
    final stored = animal.copyWith(updatedAt: _clock());
    final index = _animals.indexWhere((a) => a.id == stored.id);
    if (index >= 0) {
      _animals[index] = stored;
    } else {
      _animals.add(stored);
    }
    notifyListeners();
    return stored;
  }

  String _newId() => 'animal-${_clock().microsecondsSinceEpoch}-${_sequence++}';
}
