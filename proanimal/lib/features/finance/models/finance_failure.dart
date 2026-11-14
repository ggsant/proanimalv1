/// Motivo pelo qual uma operação de finanças não foi concluída.
enum FinanceFailureKind {
  /// As regras do Firestore recusaram a gravação.
  notAccepted,

  /// Qualquer outra falha (rede, indisponibilidade).
  unavailable,
}

class FinanceFailure implements Exception {
  const FinanceFailure(this.kind);

  final FinanceFailureKind kind;

  @override
  String toString() => 'FinanceFailure($kind)';
}
