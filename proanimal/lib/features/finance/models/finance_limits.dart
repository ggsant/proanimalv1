/// Limites dos formulários de finanças (espelham as regras do Firestore).
abstract final class FinanceLimits {
  static const int descriptionMin = 2;
  static const int descriptionMax = 120;

  /// De R$ 0,01 a R$ 1.000.000,00.
  static const int amountMinCents = 1;
  static const int amountMaxCents = 100000000;
}
