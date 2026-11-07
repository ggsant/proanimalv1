import 'dart:typed_data';

/// Falha ao reduzir a foto (arquivo corrompido, formato não suportado etc.).
class PhotoCompressionException implements Exception {
  const PhotoCompressionException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Reduz e comprime a foto antes de gravar (limite do Firestore).
abstract class PhotoCompressor {
  const PhotoCompressor();

  /// Devolve um JPEG reduzido. Lança [PhotoCompressionException] se não
  /// conseguir.
  Future<Uint8List> compress(Uint8List input);
}
