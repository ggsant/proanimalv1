import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/animal.dart';
import '../models/animal_enums.dart';
import '../models/animal_photo.dart';

/// Converte entre [Animal] e os documentos do Firestore (ADR 0007).
///
/// São funções puras, sem rede nem inicialização do Firebase: por isso podem
/// ser testadas direto. Os dados públicos **nunca** incluem as observações
/// internas, que vão para outro documento (`animals/{id}/private/notes`).
abstract final class AnimalMapper {
  /// Documento `animals/{id}`: dados públicos e situação.
  ///
  /// [serverTime] é o valor que o Firestore substitui pelo horário do servidor
  /// (`FieldValue.serverTimestamp()`); nos testes pode ser um `DateTime`.
  static Map<String, Object?> toData(Animal a, {required Object serverTime}) {
    if (a.isPublished && a.publishedAt == null) {
      throw StateError('Animal publicado precisa de publishedAt.');
    }
    return {
      'name': a.name,
      'species': a.species?.name,
      'sex': a.sex?.name,
      'size': a.size?.name,
      'ageGroup': a.ageGroup?.name,
      'ageYears': a.ageYears,
      'breed': a.breed,
      'description': a.description,
      'care': a.care,
      'publicLocation': a.publicLocation,
      'availability': a.availability?.name,
      'status': a.status.name,
      'publishedAt': a.isPublished ? Timestamp.fromDate(a.publishedAt!) : null,
      'updatedAt': serverTime,
      'photo': a.photo == null ? null : Blob(a.photo!.bytes),
      'photoName': a.photo?.fileName,
    };
  }

  /// Documento `animals/{id}/private/notes`: observações internas.
  static Map<String, Object?> notesData(
    String internalNotes, {
    required Object serverTime,
  }) => {'internalNotes': internalNotes, 'updatedAt': serverTime};

  /// Lê um animal. [now] é usado quando o horário do servidor ainda não
  /// chegou (gravação recém-feita, pendente).
  static Animal fromData(
    String id,
    Map<String, Object?> data, {
    String internalNotes = '',
    required DateTime now,
  }) {
    final blob = data['photo'];
    final status = _byName(AnimalStatus.values, data['status']);
    return Animal(
      id: id,
      name: (data['name'] as String?) ?? '',
      updatedAt: _date(data['updatedAt']) ?? now,
      species: _byName(AnimalSpecies.values, data['species']),
      sex: _byName(AnimalSex.values, data['sex']),
      size: _byName(AnimalSize.values, data['size']),
      ageGroup: _byName(AnimalAgeGroup.values, data['ageGroup']),
      ageYears: (data['ageYears'] as num?)?.toInt(),
      breed: (data['breed'] as String?) ?? '',
      description: (data['description'] as String?) ?? '',
      care: (data['care'] as String?) ?? '',
      publicLocation: (data['publicLocation'] as String?) ?? '',
      availability: _byName(AnimalAvailability.values, data['availability']),
      status: status ?? AnimalStatus.draft,
      publishedAt: status == AnimalStatus.published
          ? (_date(data['publishedAt']) ?? now)
          : null,
      photo: blob is Blob
          ? AnimalPhoto(
              fileName: (data['photoName'] as String?) ?? 'foto.jpg',
              bytes: blob.bytes,
            )
          : null,
      internalNotes: internalNotes,
    );
  }

  static DateTime? _date(Object? value) =>
      value is Timestamp ? value.toDate() : (value is DateTime ? value : null);

  static T? _byName<T extends Enum>(List<T> values, Object? name) {
    for (final value in values) {
      if (value.name == name) return value;
    }
    return null;
  }
}
