/// Motivo pelo qual o pedido não foi gravado.
enum AdoptionFailureKind {
  /// As regras recusaram: este e-mail já pediu este animal, já pediu 3
  /// animais ou o animal deixou de aceitar pedidos. A tela não distingue
  /// (ADR 0009).
  notAccepted,

  /// Qualquer outra falha (rede, indisponibilidade).
  unavailable,
}

class AdoptionFailure implements Exception {
  const AdoptionFailure(this.kind);

  final AdoptionFailureKind kind;

  @override
  String toString() => 'AdoptionFailure($kind)';
}
