import 'dart:typed_data';

import 'package:freezed_annotation/freezed_annotation.dart';

part 'animal_photo.freezed.dart';

/// Foto selecionada do dispositivo, guardada só em memória.
@freezed
abstract class AnimalPhoto with _$AnimalPhoto {
  const factory AnimalPhoto({
    required String id,
    required String fileName,
    required Uint8List bytes,
  }) = _AnimalPhoto;
}
