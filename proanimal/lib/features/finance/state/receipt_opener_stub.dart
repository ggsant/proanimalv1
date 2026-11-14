import 'receipt_opener.dart';

/// Usado fora do navegador (por exemplo, na VM dos testes): abrir arquivo só
/// existe na web. Os testes usam um abridor falso.
ReceiptOpener createReceiptOpener() =>
    throw UnsupportedError('Abrir comprovantes só funciona no navegador.');
