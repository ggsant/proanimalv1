/// Limites dos formulários de doação (espelham as regras do Firestore).
abstract final class DonationLimits {
  static const int amountMinCents = 100;
  static const int amountMaxCents = 10000000;
  static const int nameMin = 2;
  static const int nameMax = 120;
  static const int itemMax = 100;
  static const int quantityMax = 200;
  static const int methodMax = 60;
  static const int messageMax = 500;

  /// No máximo de itens necessários (conferido na tela).
  static const int maxNeeds = 30;

  /// No máximo de meios e de formas de entrega (também nas regras).
  static const int maxOptions = 20;
}

/// Valores sugeridos e chave Pix fixos (decisão da responsável: por enquanto
/// não são configuráveis). A chave Pix é a real, informada por ela.
abstract final class DonationConstants {
  static const List<int> suggestedAmountsCents = [2500, 5000, 10000, 20000];
  static const String pixKey = 'ajudaproanimal@gmail.com';
  static const String pixQrAsset = 'assets/pix/qr-code-pix.png';
  static const String pixMethod = 'Pix';
}
