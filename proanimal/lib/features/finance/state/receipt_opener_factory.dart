// Escolhe a implementação por plataforma: no navegador, o endereço `blob:`;
// fora dele, um stub (os testes usam um abridor falso).
export 'receipt_opener_stub.dart'
    if (dart.library.js_interop) 'receipt_opener_web.dart';
