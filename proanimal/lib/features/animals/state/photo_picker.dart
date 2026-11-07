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

/// Seletor de fotos do dispositivo. Abstração para trocar a implementação em
/// testes.
abstract class PhotoPicker {
  const PhotoPicker();

  /// Devolve os arquivos escolhidos (lista vazia se a pessoa cancelar).
  Future<List<PickedPhotoFile>> pick();
}
