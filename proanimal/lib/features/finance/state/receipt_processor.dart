import 'dart:typed_data';

import '../../animals/data/photo_compressor.dart';
import '../models/receipt.dart';
import '../models/receipt_rules.dart';
import 'receipt_picker.dart';

/// Arquivo de comprovante recusado (formato, tamanho ou conteúdo).
class ReceiptException implements Exception {
  const ReceiptException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Prepara o comprovante para gravar no Firestore (ADR 0012): PDF só é
/// conferido; imagem é reduzida no navegador até caber em 700 KB.
class ReceiptProcessor {
  const ReceiptProcessor(this._compressor);

  final PhotoCompressor _compressor;

  /// Imagem de comprovante: mais larga que a foto, para continuar legível.
  static const ImageTarget imageTarget = ImageTarget(
    maxBytes: ReceiptRules.maxStoredBytes,
    attempts: [(1600, 0.8), (1400, 0.7), (1200, 0.6), (1000, 0.5), (800, 0.45)],
  );

  /// Lança [ReceiptException] com a mensagem para a tela.
  Future<Receipt> process(PickedReceiptFile file) async {
    final refusal = ReceiptRules.check(
      fileName: file.name,
      sizeInBytes: file.sizeInBytes,
    );
    if (refusal != null) throw ReceiptException(refusal);
    final type = ReceiptRules.contentTypeFor(file.name)!;

    final Uint8List bytes;
    try {
      bytes = await file.readBytes();
    } catch (_) {
      throw ReceiptException('"${file.name}": não foi possível ler o arquivo.');
    }

    if (ReceiptRules.isPdf(type)) {
      if (!_looksLikePdf(bytes)) {
        throw ReceiptException('"${file.name}": o arquivo não parece um PDF.');
      }
      if (bytes.length > ReceiptRules.maxStoredBytes) {
        throw ReceiptException(
          '"${file.name}": o PDF passa de 700 KB. Envie um PDF menor ou uma '
          'foto do comprovante.',
        );
      }
      return Receipt(
        name: _limited(file.name),
        contentType: type,
        bytes: bytes,
      );
    }

    try {
      final reduced = await _compressor.compress(bytes, target: imageTarget);
      return Receipt(
        name: _limited(_withExtension(file.name, 'jpg')),
        contentType: 'image/jpeg',
        bytes: reduced,
      );
    } on PhotoCompressionException {
      throw ReceiptException(
        '"${file.name}": não foi possível reduzir a imagem. Escolha outra '
        'imagem ou um PDF.',
      );
    }
  }

  static bool _looksLikePdf(Uint8List bytes) =>
      bytes.length >= 4 &&
      bytes[0] == 0x25 &&
      bytes[1] == 0x50 &&
      bytes[2] == 0x44 &&
      bytes[3] == 0x46;

  static String _withExtension(String name, String extension) {
    final dot = name.lastIndexOf('.');
    return '${dot < 0 ? name : name.substring(0, dot)}.$extension';
  }

  /// O nome gravado cabe no limite das regras (120), mantendo a extensão.
  static String _limited(String name) {
    if (name.length <= ReceiptRules.nameMax) return name;
    final dot = name.lastIndexOf('.');
    final extension = dot < 0 ? '' : name.substring(dot);
    final keep = ReceiptRules.nameMax - extension.length;
    return '${name.substring(0, keep)}$extension';
  }
}
