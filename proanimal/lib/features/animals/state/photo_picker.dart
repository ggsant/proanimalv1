import 'dart:typed_data';

/// Arquivo escolhido pela pessoa. Os bytes só são lidos depois que o tamanho
/// e o formato forem aceitos.
class PickedPhotoFile {
  const PickedPhotoFile({
    required this.name,
    required this.sizeInBytes,
    required this.readBytes,
  });

  final String name;
  final int sizeInBytes;
  final Future<Uint8List> Function() readBytes;
}

/// Seletor de foto do dispositivo (uma foto por vez). Abstração para trocar a
/// implementação nos testes.
abstract class PhotoPicker {
  const PhotoPicker();

  /// Devolve o arquivo escolhido, ou `null` se a pessoa cancelar.
  Future<PickedPhotoFile?> pick();
}
