// Escolhe a implementação por plataforma: no navegador, o canvas; fora dele,
// um stub (os testes usam um compressor falso).
export 'photo_compressor_stub.dart'
    if (dart.library.js_interop) 'photo_compressor_web.dart';
