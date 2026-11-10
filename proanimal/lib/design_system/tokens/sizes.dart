/// Dimensões recorrentes: ícones, alvos de interação, bordas e larguras fixas.
abstract final class PaSizes {
  /// Alvo mínimo de toque/clique (requisito de acessibilidade: 44 × 44 px).
  static const double minTouch = 44;

  /// Altura padrão de botões e campos.
  static const double control = 48;

  static const double iconSm = 18;
  static const double iconMd = 24;
  static const double iconLg = 32;

  static const double borderThin = 1;
  static const double borderStrong = 1.5;

  /// Espessura do anel de foco do teclado.
  static const double focusRing = 3;

  static const double headerLogo = 52;
  static const double chipLogo = 36;
  static const double sidebarLogo = 56;

  static const double sidebarWidth = 248;
  static const double drawerWidth = 296;
  static const double dialogMaxWidth = 460;

  static const double thumbSmall = 52;
  static const double thumbMedium = 64;
  static const double photoTileMinWidth = 150;
}
