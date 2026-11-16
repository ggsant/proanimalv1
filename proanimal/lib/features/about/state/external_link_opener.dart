/// Abre um endereço externo (ex.: formulário do Google) numa nova aba.
/// Abstração para trocar a implementação nos testes.
abstract class ExternalLinkOpener {
  const ExternalLinkOpener();

  void open(String url);
}
