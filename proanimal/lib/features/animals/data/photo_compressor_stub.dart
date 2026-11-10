import 'photo_compressor.dart';

/// Usado fora do navegador (por exemplo, na VM dos testes): a compressão real
/// só existe na web. Os testes usam um compressor falso.
PhotoCompressor createPhotoCompressor() =>
    throw UnsupportedError('A compressão de fotos só funciona no navegador.');
