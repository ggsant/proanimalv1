/// Ponte entre a rota e o formulário: a rota pergunta se pode sair e o
/// formulário (se estiver aberto com alterações) mostra a confirmação.
class UnsavedChangesGuard {
  Future<bool> Function()? _confirmLeave;

  /// Registra a função do formulário aberto.
  void attach(Future<bool> Function() confirmLeave) =>
      _confirmLeave = confirmLeave;

  /// Remove o registro, se ainda for o mesmo formulário.
  void detach(Future<bool> Function() confirmLeave) {
    if (identical(_confirmLeave, confirmLeave)) _confirmLeave = null;
  }

  /// `true` se a navegação pode continuar.
  Future<bool> canLeave() => _confirmLeave?.call() ?? Future.value(true);
}
