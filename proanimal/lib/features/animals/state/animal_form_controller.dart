import 'package:flutter/foundation.dart';

import '../models/animal.dart';
import '../models/animal_enums.dart';
import '../models/animal_photo.dart';
import '../models/photo_rules.dart';
import 'animals_controller.dart';
import 'photo_picker.dart';

/// Estado do formulário de cadastro/edição: cópia de trabalho do animal,
/// alterações pendentes, validação e fotos.
class AnimalFormController extends ChangeNotifier {
  AnimalFormController({
    required AnimalsController repository,
    Animal? existing,
  }) : _repository = repository,
       _isNew = existing == null {
    _initial = existing ?? repository.createBlank();
    _current = _initial;
  }

  final AnimalsController _repository;
  late Animal _initial;
  late Animal _current;
  bool _isNew;
  bool _submitted = false;
  bool _pickingPhotos = false;
  DateTime? _savedAt;
  List<String> _photoMessages = const [];
  int _photoSequence = 0;

  Animal get current => _current;
  bool get isNew => _isNew;
  bool get isPickingPhotos => _pickingPhotos;
  DateTime? get savedAt => _savedAt;
  List<String> get photoMessages => _photoMessages;

  /// Há alterações que ainda não foram salvas.
  bool get isDirty => _current != _initial;

  /// Mensagem de erro do nome, mostrada depois da primeira tentativa de salvar.
  String? get nameError => _submitted && _current.name.trim().isEmpty
      ? 'Informe o nome do animal.'
      : null;

  bool get hasErrors => nameError != null;

  void _update(Animal Function(Animal) change) {
    _current = change(_current);
    notifyListeners();
  }

  void setName(String value) => _update((a) => a.copyWith(name: value));
  void setSpecies(AnimalSpecies? value) =>
      _update((a) => a.copyWith(species: value));
  void setSex(AnimalSex? value) => _update((a) => a.copyWith(sex: value));
  void setSize(AnimalSize? value) => _update((a) => a.copyWith(size: value));
  void setAgeGroup(AnimalAgeGroup? value) =>
      _update((a) => a.copyWith(ageGroup: value));
  void setAgeYears(String value) =>
      _update((a) => a.copyWith(ageYears: int.tryParse(value.trim())));
  void setBreed(String value) => _update((a) => a.copyWith(breed: value));
  void setDescription(String value) =>
      _update((a) => a.copyWith(description: value));
  void setCare(String value) => _update((a) => a.copyWith(care: value));
  void setPublicLocation(String value) =>
      _update((a) => a.copyWith(publicLocation: value));
  void setInternalNotes(String value) =>
      _update((a) => a.copyWith(internalNotes: value));

  /// Abre o seletor, recusa o que não cumpre as regras e adiciona o restante.
  Future<void> addPhotosFrom(PhotoPicker picker) async {
    _pickingPhotos = true;
    notifyListeners();
    try {
      final files = await picker.pick();
      final messages = <String>[];
      final added = <AnimalPhoto>[];
      for (final file in files) {
        final problem = PhotoRules.check(
          fileName: file.name,
          sizeInBytes: file.sizeInBytes,
          currentCount: _current.photos.length + added.length,
        );
        if (problem != null) {
          messages.add(problem);
          continue;
        }
        added.add(
          AnimalPhoto(
            id: '${_current.id}-foto-${_photoSequence++}',
            fileName: file.name,
            bytes: await file.readBytes(),
          ),
        );
      }
      _photoMessages = messages;
      if (added.isNotEmpty) {
        _update(
          (a) => a.copyWith(
            photos: [...a.photos, ...added],
            mainPhotoId: a.mainPhotoId ?? added.first.id,
          ),
        );
      }
    } on Exception {
      _photoMessages = const [
        'Não foi possível abrir o seletor de fotos. Tente novamente.',
      ];
    } finally {
      _pickingPhotos = false;
      notifyListeners();
    }
  }

  void setMainPhoto(String id) => _update((a) => a.copyWith(mainPhotoId: id));

  /// Remove a foto. Se era a principal, a próxima foto (ou a anterior, se era
  /// a última) passa a ser a principal.
  void removePhoto(String id) {
    final photos = _current.photos;
    final index = photos.indexWhere((p) => p.id == id);
    if (index < 0) return;
    final remaining = [...photos]..removeAt(index);
    var mainId = _current.mainPhotoId;
    if (mainId == id) {
      mainId = remaining.isEmpty
          ? null
          : remaining[index < remaining.length ? index : remaining.length - 1]
                .id;
    }
    _photoMessages = const [];
    _update((a) => a.copyWith(photos: remaining, mainPhotoId: mainId));
  }

  /// Salva o rascunho. Devolve o animal salvo, ou `null` se o nome faltar
  /// (nada é gravado e o que foi digitado permanece).
  Animal? save() {
    _submitted = true;
    if (_current.name.trim().isEmpty) {
      notifyListeners();
      return null;
    }
    final saved = _repository.save(
      _current.copyWith(name: _current.name.trim()),
    );
    _initial = saved;
    _current = saved;
    _isNew = false;
    _savedAt = saved.updatedAt;
    notifyListeners();
    return saved;
  }
}
