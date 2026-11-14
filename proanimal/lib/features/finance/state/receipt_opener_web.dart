import 'dart:js_interop';

import 'package:web/web.dart' as web;

import '../models/receipt.dart';
import 'receipt_opener.dart';

ReceiptOpener createReceiptOpener() => const WebReceiptOpener();

/// Abre o comprovante numa nova aba do navegador, por um endereço temporário
/// (`blob:`) criado na hora. Se o navegador bloquear a nova aba, baixa o
/// arquivo.
class WebReceiptOpener extends ReceiptOpener {
  const WebReceiptOpener();

  @override
  Future<void> open(Receipt receipt) async {
    final blob = web.Blob(
      [receipt.bytes.toJS].toJS,
      web.BlobPropertyBag(type: receipt.contentType),
    );
    final url = web.URL.createObjectURL(blob);
    final opened = web.window.open(url, '_blank');
    if (opened == null) {
      final link = web.HTMLAnchorElement()
        ..href = url
        ..download = receipt.name;
      link.click();
    }
    // Solta o endereço temporário depois que a aba teve tempo de carregar.
    await Future<void>.delayed(const Duration(minutes: 1));
    web.URL.revokeObjectURL(url);
  }
}
