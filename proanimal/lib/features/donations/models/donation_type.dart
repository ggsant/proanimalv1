/// Tipo de doação (ADR 0011).
enum DonationType {
  money('money', 'Financeira'),
  materials('materials', 'Materiais');

  const DonationType(this.code, this.label);

  /// Valor gravado no Firestore.
  final String code;
  final String label;

  static DonationType fromCode(Object? code) => values.firstWhere(
    (type) => type.code == code,
    orElse: () => DonationType.money,
  );
}
