import 'package:web/web.dart' as web;

import 'external_link_opener.dart';

ExternalLinkOpener createExternalLinkOpener() => const WebExternalLinkOpener();

/// Abre o endereço numa nova aba do navegador. Se o navegador bloquear a
/// aba, nada acontece (sem alternativa; decisão da responsável).
class WebExternalLinkOpener extends ExternalLinkOpener {
  const WebExternalLinkOpener();

  @override
  void open(String url) {
    web.window.open(url, '_blank', 'noopener,noreferrer');
  }
}
