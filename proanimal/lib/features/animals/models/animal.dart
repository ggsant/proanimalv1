import 'package:freezed_annotation/freezed_annotation.dart';

import 'animal_enums.dart';
import 'animal_photo.dart';

part 'animal.freezed.dart';

/// Registro de animal (rascunho) mantido em memória.
///
/// Só o [name] é obrigatório para salvar um rascunho. Publicar exigirá todas
/// as informações, mas publicar está fora da demanda 001.
@freezed
abstract class Animal with _$Animal {
  const Animal._();

  const factory Animal({
    /// Identificador local estável: não muda ao editar.
    required String id,
    required String name,
    required DateTime updatedAt,
    AnimalSpecies? species,
    AnimalSex? sex,
    AnimalSize? size,
    AnimalAgeGroup? ageGroup,

    /// Idade estimada em anos (opcional).
    int? ageYears,
    @Default('') String breed,
    @Default('') String description,
    @Default('') String care,
    @Default('') String publicLocation,

    /// Observações da equipe. Nunca públicas.
    @Default('') String internalNotes,
    @Default(<AnimalPhoto>[]) List<AnimalPhoto> photos,
    String? mainPhotoId,
  }) = _Animal;

  /// Registro em branco, ainda não salvo.
  factory Animal.blank({required String id, required DateTime now}) =>
      Animal(id: id, name: '', updatedAt: now);

  /// Foto principal, ou `null` se não houver fotos.
  AnimalPhoto? get mainPhoto {
    for (final photo in photos) {
      if (photo.id == mainPhotoId) return photo;
    }
    return null;
  }

  /// Resumo curto para listas (ex.: "Cão · Fêmea · Adulto").
  String get summary => [
    species?.label,
    sex?.label,
    ageGroup?.label,
    if (ageYears != null) '$ageYears ${ageYears == 1 ? 'ano' : 'anos'}',
  ].whereType<String>().join(' · ');
}
