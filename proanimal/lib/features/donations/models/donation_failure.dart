/// Motivo pelo qual uma doação (aviso) não foi gravada.
enum DonationFailureKind {
  /// As regras recusaram o aviso.
  notAccepted,

  /// Qualquer outra falha (rede, indisponibilidade).
  unavailable,
}

class DonationFailure implements Exception {
  const DonationFailure(this.kind);

  final DonationFailureKind kind;

  @override
  String toString() => 'DonationFailure($kind)';
}
