/// Motivo pelo qual uma doação (aviso) não foi gravada.
enum DonationFailureKind {
  /// As regras recusaram o aviso.
  notAccepted,

  /// Qualquer outra falha (rede, indisponibilidade).
  unavailable,

  /// A doação financeira não tem comprovante gravado (doações anteriores ao
  /// comprovante obrigatório): não dá para confirmar e criar a receita.
  missingReceipt,
}

class DonationFailure implements Exception {
  const DonationFailure(this.kind);

  final DonationFailureKind kind;

  @override
  String toString() => 'DonationFailure($kind)';
}
