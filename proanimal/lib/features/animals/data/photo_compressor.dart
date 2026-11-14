import 'dart:typed_data';

import '../models/photo_rules.dart';

/// Falha ao reduzir a foto (arquivo corrompido, formato não suportado etc.).
class PhotoCompressionException implements Exception {
  const PhotoCompressionException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Até onde reduzir uma imagem: tamanho máximo do resultado e as tentativas,
/// da melhor para a mais agressiva (largura máxima, qualidade).
class ImageTarget {
  const ImageTarget({required this.maxBytes, required this.attempts});

  final int maxBytes;
  final List<(int, double)> attempts;

  /// Foto do animal (demanda 002).
  static const ImageTarget photo = ImageTarget(
    maxBytes: PhotoRules.maxStoredBytes,
    attempts: [(800, 0.75), (800, 0.6), (640, 0.5), (480, 0.45)],
  );
}

/// Reduz e comprime a imagem antes de gravar (limite do Firestore).
abstract class PhotoCompressor {
  const PhotoCompressor();

  /// Devolve um JPEG reduzido (a foto do animal, se [target] for `null`).
  /// Lança [PhotoCompressionException] se não conseguir.
  Future<Uint8List> compress(Uint8List input, {ImageTarget? target});
}
