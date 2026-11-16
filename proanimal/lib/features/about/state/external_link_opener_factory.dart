// Escolhe a implementação por plataforma: no navegador, `window.open`; fora
// dele, um stub (os testes usam um abridor falso).
export 'external_link_opener_stub.dart'
    if (dart.library.js_interop) 'external_link_opener_web.dart';
