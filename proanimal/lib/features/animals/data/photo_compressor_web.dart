import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

import '../models/photo_rules.dart';
import 'photo_compressor.dart';

PhotoCompressor createPhotoCompressor() => const WebPhotoCompressor();

/// Reduz a foto com o canvas do próprio navegador (rápido e sem travar a
/// tela): decodifica, redimensiona e gera um JPEG. Se o resultado ainda passar
/// do limite do Firestore, tenta de novo com menos qualidade e tamanho.
class WebPhotoCompressor extends PhotoCompressor {
  const WebPhotoCompressor();

  /// Tentativas, da melhor para a mais agressiva: (largura máxima, qualidade).
  static const List<(int, double)> _attempts = [
    (800, 0.75),
    (800, 0.6),
    (640, 0.5),
    (480, 0.45),
  ];

  @override
  Future<Uint8List> compress(Uint8List input) async {
    final web.ImageBitmap bitmap;
    try {
      final blob = web.Blob([input.toJS].toJS);
      bitmap = await web.window.createImageBitmap(blob).toDart;
    } catch (_) {
      throw const PhotoCompressionException(
        'Não foi possível abrir a imagem. O arquivo pode estar corrompido.',
      );
    }
    try {
      for (final (maxWidth, quality) in _attempts) {
        final out = await _encode(bitmap, maxWidth, quality);
        if (out.length <= PhotoRules.maxStoredBytes) return out;
      }
    } finally {
      bitmap.close();
    }
    throw const PhotoCompressionException(
      'A foto continua grande demais depois de reduzida. Escolha outra imagem.',
    );
  }

  Future<Uint8List> _encode(
    web.ImageBitmap bitmap,
    int maxWidth,
    double quality,
  ) async {
    final scale = bitmap.width > maxWidth ? maxWidth / bitmap.width : 1.0;
    final width = (bitmap.width * scale).round();
    final height = (bitmap.height * scale).round();

    final canvas = web.HTMLCanvasElement()
      ..width = width
      ..height = height;
    final context = canvas.getContext('2d')! as web.CanvasRenderingContext2D;
    // JPEG não tem transparência: fundo branco para PNG/WebP com alfa.
    context.fillStyle = '#ffffff'.toJS;
    context.fillRect(0, 0, width.toDouble(), height.toDouble());
    context.drawImage(bitmap, 0, 0, width.toDouble(), height.toDouble());

    final done = Completer<web.Blob?>();
    canvas.toBlob(
      ((web.Blob? blob) => done.complete(blob)).toJS,
      'image/jpeg',
      quality.toJS,
    );
    final jpeg = await done.future;
    if (jpeg == null) {
      throw const PhotoCompressionException('Não foi possível reduzir a foto.');
    }
    final buffer = await jpeg.arrayBuffer().toDart;
    return buffer.toDart.asUint8List();
  }
}
