/// Andamento de um pedido de adoção (hipótese da demanda 003, a validar com a
/// ONG). A troca entre os estados é livre.
enum AdoptionRequestStatus {
  newRequest('new', 'Novo'),
  contacted('contacted', 'Em contato'),
  closed('closed', 'Encerrado');

  const AdoptionRequestStatus(this.code, this.label);

  /// Valor gravado no Firestore.
  final String code;
  final String label;

  static AdoptionRequestStatus fromCode(Object? code) {
    for (final status in values) {
      if (status.code == code) return status;
    }
    return AdoptionRequestStatus.newRequest;
  }
}
