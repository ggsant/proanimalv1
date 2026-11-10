import 'package:freezed_annotation/freezed_annotation.dart';

import 'animal.dart';
import 'animal_enums.dart';

part 'animal_filters.freezed.dart';

/// Busca e filtros da lista pública (feitos no navegador, sobre os animais já
/// carregados). Cada filtro guarda uma opção; vazio = sem filtro.
@freezed
abstract class AnimalFilters with _$AnimalFilters {
  const AnimalFilters._();

  const factory AnimalFilters({
    /// Texto digitado na busca (nome, raça ou cidade).
    @Default('') String query,
    AnimalSpecies? species,
    AnimalSize? size,
    AnimalSex? sex,
    AnimalAgeGroup? ageGroup,
  }) = _AnimalFilters;

  /// Quantos dos quatro filtros de opção estão ativos (a busca não conta).
  int get activeFilterCount =>
      [species, size, sex, ageGroup].where((value) => value != null).length;

  /// Nada digitado e nenhum filtro ativo.
  bool get isEmpty => query.trim().isEmpty && activeFilterCount == 0;

  bool matches(Animal animal) {
    if (species != null && animal.species != species) return false;
    if (size != null && animal.size != size) return false;
    if (sex != null && animal.sex != sex) return false;
    if (ageGroup != null && animal.ageGroup != ageGroup) return false;
    final needle = normalizeSearchText(query);
    if (needle.isEmpty) return true;
    return [
      animal.name,
      animal.breed,
      animal.publicLocation,
    ].any((field) => normalizeSearchText(field).contains(needle));
  }
}

/// Animais que passam pela busca e por todos os filtros ativos, na mesma ordem.
List<Animal> applyAnimalFilters(List<Animal> animals, AnimalFilters filters) =>
    filters.isEmpty
    ? animals
    : animals.where(filters.matches).toList(growable: false);

const _accents = {
  'á': 'a',
  'à': 'a',
  'â': 'a',
  'ã': 'a',
  'ä': 'a',
  'é': 'e',
  'è': 'e',
  'ê': 'e',
  'ë': 'e',
  'í': 'i',
  'ì': 'i',
  'î': 'i',
  'ï': 'i',
  'ó': 'o',
  'ò': 'o',
  'ô': 'o',
  'õ': 'o',
  'ö': 'o',
  'ú': 'u',
  'ù': 'u',
  'û': 'u',
  'ü': 'u',
  'ç': 'c',
  'ñ': 'n',
};

/// Minúsculas, sem acentos e com espaços simples: base da busca.
String normalizeSearchText(String value) {
  final lower = value.trim().toLowerCase();
  final buffer = StringBuffer();
  for (final rune in lower.runes) {
    final char = String.fromCharCode(rune);
    buffer.write(_accents[char] ?? char);
  }
  return buffer.toString().replaceAll(RegExp(r'\s+'), ' ');
}
