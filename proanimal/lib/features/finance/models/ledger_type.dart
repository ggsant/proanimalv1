/// Tipo de lançamento financeiro (ADR 0012).
enum LedgerType {
  income('income', 'Receita'),
  expense('expense', 'Despesa');

  const LedgerType(this.code, this.label);

  /// Valor gravado no Firestore.
  final String code;
  final String label;

  bool get isIncome => this == LedgerType.income;

  static LedgerType fromCode(Object? code) => values.firstWhere(
    (type) => type.code == code,
    orElse: () => LedgerType.expense,
  );
}

/// De onde veio o lançamento: registro da equipe ou doação confirmada.
enum LedgerSource {
  manual('manual'),
  donation('donation');

  const LedgerSource(this.code);

  final String code;

  static LedgerSource fromCode(Object? code) => values.firstWhere(
    (source) => source.code == code,
    orElse: () => LedgerSource.manual,
  );
}

/// Categorias fixas dos lançamentos (print 3 da demanda 005).
enum LedgerCategory {
  donations('donations', 'Doações'),
  events('events', 'Eventos'),
  vet('vet', 'Veterinário'),
  food('food', 'Alimentação'),
  structure('structure', 'Estrutura'),
  other('other', 'Outros');

  const LedgerCategory(this.code, this.label);

  final String code;
  final String label;

  static LedgerCategory fromCode(Object? code) => values.firstWhere(
    (category) => category.code == code,
    orElse: () => LedgerCategory.other,
  );
}
