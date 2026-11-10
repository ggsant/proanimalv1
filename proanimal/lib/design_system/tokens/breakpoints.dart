/// Classes de largura de janela.
enum PaWindowSize { compact, medium, expanded }

/// Pontos de quebra e limites de largura.
///
/// Hipótese da demanda 001: compacto < 768 px, médio 768–1023 px,
/// expandido ≥ 1024 px. O menu lateral fixo só aparece no expandido.
abstract final class PaBreakpoints {
  static const double medium = 768;
  static const double expanded = 1024;

  /// Largura máxima do conteúdo da área pública.
  static const double publicContentMaxWidth = 1200;

  /// Largura máxima do conteúdo da gestão.
  static const double adminContentMaxWidth = 1120;

  static PaWindowSize of(double width) {
    if (width >= expanded) return PaWindowSize.expanded;
    if (width >= medium) return PaWindowSize.medium;
    return PaWindowSize.compact;
  }
}
