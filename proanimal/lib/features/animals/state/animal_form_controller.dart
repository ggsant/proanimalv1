import 'package:flutter/foundation.dart';

import '../data/animal_repository.dart';
import '../data/photo_compressor.dart';
import '../models/animal.dart';
import '../models/animal_enums.dart';
import '../models/animal_field.dart';
import '../models/animal_photo.dart';
import '../models/photo_rules.dart';
import 'photo_picker.dart';

/// Estado do formulário de cadastro/edição: cópia de trabalho do animal,
/// alterações pendentes, validação, foto e gravação.
///
/// Rascunho: só o nome é obrigatório. Animal **publicado**: todos os campos
/// obrigatórios (as observações internas continuam opcionais).
class AnimalFormController extends ChangeNotifier {
  AnimalFormController({
    required AnimalRepository repository,
    required PhotoCompressor compressor,
    Animal? existing,
  }) : _repository = repository,
       // ignore: prefer_initializing_formals
       _compressor = compressor,
       _isNew = existing == null {
    _initial =
        existing ?? Animal.blank(id: repository.newId(), now: DateTime.now());
    _current = _initial;
  }

  final AnimalRepository _repository;
  final PhotoCompressor _compressor;
  late Animal _initial;
  late Animal _current;
  bool _isNew;
  bool _submitted = false;
  bool _saving = false;
  bool _processingPhoto = false;
  DateTime? _savedAt;
  String? _saveError;
  String? _photoMessage;

  Animal get current => _current;
  bool get isNew => _isNew;
  bool get isSaving => _saving;
  bool get isProcessingPhoto => _processingPhoto;
  DateTime? get savedAt => _savedAt;

  /// Falha da última gravação (o que foi digitado continua na tela).
  String? get saveError => _saveError;

  /// Aviso sobre a última foto recusada.
  String? get photoMessage => _photoMessage;

  /// Há alterações que ainda não foram salvas.
  bool get isDirty => _current != _initial;

  /// Campos que precisam ser preenchidos para salvar agora: só o nome em
  /// rascunho; todos os obrigatórios em animal publicado.
  List<AnimalField> get requiredMissing => _current.isPublished
      ? _current.missingForPublish
      : [if (_current.name.trim().isEmpty) AnimalField.name];

  /// Mensagem de erro do campo, mostrada depois da primeira tentativa de salvar.
  String? errorFor(AnimalField field) {
    if (!_submitted || !requiredMissing.contains(field)) return null;
    return switch (field) {
      AnimalField.name => 'Informe o nome do animal.',
      AnimalField.species ||
      AnimalField.sex ||
      AnimalField.size ||
      AnimalField.ageGroup ||
      AnimalField.availability => 'Escolha uma opção.',
      AnimalField.photo => 'Escolha uma foto.',
      _ => 'Preencha este campo.',
    };
  }

  bool get hasErrors => _submitted && requiredMissing.isNotEmpty;

  void _update(Animal Function(Animal) change) {
    _current = change(_current);
    _saveError = null;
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
  void setAvailability(AnimalAvailability? value) =>
      _update((a) => a.copyWith(availability: value));
  void setInternalNotes(String value) =>
      _update((a) => a.copyWith(internalNotes: value));

  /// Escolhe uma foto. Substitui a atual. Recusa formato ou tamanho fora do
  /// permitido e reduz a imagem antes de guardar.
  Future<void> pickPhoto(PhotoPicker picker) async {
    final PickedPhotoFile? file;
    try {
      file = await picker.pick();
    } on Exception {
      _photoMessage =
          'Não foi possível abrir o seletor de fotos. Tente de novo.';
      notifyListeners();
      return;
    }
    if (file == null) return;

    final problem = PhotoRules.check(
      fileName: file.name,
      sizeInBytes: file.sizeInBytes,
    );
    if (problem != null) {
      _photoMessage = problem;
      notifyListeners();
      return;
    }

    _processingPhoto = true;
    _photoMessage = null;
    notifyListeners();
    try {
      final reduced = await _compressor.compress(await file.readBytes());
      _current = _current.copyWith(
        photo: AnimalPhoto(fileName: _jpegName(file.name), bytes: reduced),
      );
      _saveError = null;
    } on PhotoCompressionException catch (e) {
      _photoMessage = '"${file.name}": ${e.message}';
    } on Exception {
      _photoMessage = '"${file.name}": não foi possível processar a foto.';
    } finally {
      _processingPhoto = false;
      notifyListeners();
    }
  }

  void removePhoto() {
    _photoMessage = null;
    _update((a) => a.copyWith(photo: null));
  }

  /// Salva. Devolve o animal salvo, ou `null` se faltar campo obrigatório ou a
  /// gravação falhar (nada digitado se perde). Ignora toques repetidos.
  Future<Animal?> save() async {
    if (_saving) return null;
    _submitted = true;
    _saveError = null;
    if (requiredMissing.isNotEmpty) {
      notifyListeners();
      return null;
    }
    _saving = true;
    notifyListeners();
    try {
      final saved = await _repository.save(
        _current.copyWith(name: _current.name.trim()),
      );
      _initial = saved;
      _current = saved;
      _isNew = false;
      _savedAt = saved.updatedAt;
      return saved;
    } on Object {
      _saveError =
          'Não foi possível salvar. Suas informações continuam nesta '
          'tela. Verifique a conexão e tente de novo.';
      return null;
    } finally {
      _saving = false;
      notifyListeners();
    }
  }

  static String _jpegName(String name) {
    final dot = name.lastIndexOf('.');
    final base = dot <= 0 ? name : name.substring(0, dot);
    return '$base.jpg';
  }
}
