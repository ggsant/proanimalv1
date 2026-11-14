/// Situação de uma doação. A equipe pode corrigir a situação a qualquer
/// momento (decisão da demanda 004).
enum DonationStatus {
  pending('pending', 'Pendente'),
  confirmed('confirmed', 'Confirmada'),
  notReceived('notReceived', 'Não recebida');

  const DonationStatus(this.code, this.label);

  /// Valor gravado no Firestore.
  final String code;
  final String label;

  static DonationStatus fromCode(Object? code) => values.firstWhere(
    (status) => status.code == code,
    orElse: () => DonationStatus.pending,
  );
}

/// De onde veio a doação: aviso do visitante ou registro da equipe.
enum DonationOrigin {
  public('public'),
  manual('manual');

  const DonationOrigin(this.code);

  final String code;

  static DonationOrigin fromCode(Object? code) => values.firstWhere(
    (origin) => origin.code == code,
    orElse: () => DonationOrigin.public,
  );
}
