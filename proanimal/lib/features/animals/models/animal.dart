import 'package:freezed_annotation/freezed_annotation.dart';

import 'animal_enums.dart';
import 'animal_field.dart';
import 'animal_photo.dart';

part 'animal.freezed.dart';

/// Quanto tempo o selo "Novo" aparece depois da publicação.
const Duration newBadgeDuration = Duration(days: 30);

/// Animal cadastrado.
///
/// Rascunho: só o [name] é obrigatório. Para publicar, todos os campos do
/// formulário (exceto as [internalNotes]) precisam estar preenchidos
/// ([missingForPublish]).
@freezed
abstract class Animal with _$Animal {
  const Animal._();

  const factory Animal({
    /// Identificador estável (o do documento no Firestore).
    required String id,
    required String name,
    required DateTime updatedAt,
    AnimalSpecies? species,
    AnimalSex? sex,
    AnimalSize? size,
    AnimalAgeGroup? ageGroup,

    /// Idade estimada em anos.
    int? ageYears,
    @Default('') String breed,
    @Default('') String description,
    @Default('') String care,
    @Default('') String publicLocation,
    AnimalAvailability? availability,
    @Default(AnimalStatus.draft) AnimalStatus status,

    /// Quando foi publicado pela última vez (horário do servidor).
    DateTime? publishedAt,
    AnimalPhoto? photo,

    /// Observações da equipe. Nunca públicas: ficam em outro documento.
    @Default('') String internalNotes,
  }) = _Animal;

  /// Registro em branco, ainda não salvo.
  factory Animal.blank({required String id, required DateTime now}) =>
      Animal(id: id, name: '', updatedAt: now);

  bool get isPublished => status == AnimalStatus.published;

  /// Campos obrigatórios que ainda faltam para publicar (vazio = pode publicar).
  List<AnimalField> get missingForPublish => [
    if (name.trim().isEmpty) AnimalField.name,
    if (species == null) AnimalField.species,
    if (sex == null) AnimalField.sex,
    if (size == null) AnimalField.size,
    if (ageGroup == null) AnimalField.ageGroup,
    if (ageYears == null) AnimalField.ageYears,
    if (breed.trim().isEmpty) AnimalField.breed,
    if (description.trim().isEmpty) AnimalField.description,
    if (care.trim().isEmpty) AnimalField.care,
    if (publicLocation.trim().isEmpty) AnimalField.publicLocation,
    if (availability == null) AnimalField.availability,
    if (photo == null) AnimalField.photo,
  ];

  bool get canPublish => missingForPublish.isEmpty;

  /// O selo "Novo" aparece por 30 dias depois da última publicação. Editar um
  /// animal publicado não reinicia a contagem.
  bool isNewAt(DateTime now) {
    final at = publishedAt;
    if (!isPublished || at == null) return false;
    return now.difference(at) < newBadgeDuration;
  }

  /// Resumo para listas da gestão (ex.: "Cão · Macho · Adulto · 4 anos").
  String get summary => [
    species?.label,
    sex?.label,
    ageGroup?.label,
    if (ageYears != null) '$ageYears ${ageYears == 1 ? 'ano' : 'anos'}',
  ].whereType<String>().join(' · ');

  /// Linha do card da home: sexo · espécie · porte · idade · localização.
  String get cardSummary => [
    sex?.label,
    species?.label,
    size?.label,
    ageGroup?.label,
    if (publicLocation.trim().isNotEmpty) publicLocation.trim(),
  ].whereType<String>().join(' · ');
}
