import 'external_link_opener.dart';

/// Usado fora do navegador (por exemplo, na VM dos testes): abrir uma aba só
/// existe na web. Os testes usam um abridor falso.
ExternalLinkOpener createExternalLinkOpener() =>
    throw UnsupportedError('Abrir links só funciona no navegador.');
