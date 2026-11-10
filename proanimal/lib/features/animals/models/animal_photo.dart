import 'dart:typed_data';

import 'package:freezed_annotation/freezed_annotation.dart';

part 'animal_photo.freezed.dart';

/// Foto do animal (uma só por animal nesta etapa).
///
/// Os [bytes] são o JPEG já reduzido; é isso que vai para o Firestore.
@freezed
abstract class AnimalPhoto with _$AnimalPhoto {
  const factory AnimalPhoto({
    required String fileName,
    required Uint8List bytes,
  }) = _AnimalPhoto;
}
