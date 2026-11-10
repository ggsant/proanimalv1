/// Ponte entre a rota e o formulário: a rota pergunta se pode sair e o
/// formulário (se estiver aberto com alterações) mostra a confirmação.
class UnsavedChangesGuard {
  Future<bool> Function()? _confirmLeave;
  bool _approved = false;

  /// Registra a função do formulário aberto.
  void attach(Future<bool> Function() confirmLeave) {
    _confirmLeave = confirmLeave;
    _approved = false;
  }

  /// Remove o registro, se ainda for o mesmo formulário.
  void detach(Future<bool> Function() confirmLeave) {
    if (identical(_confirmLeave, confirmLeave)) {
      _confirmLeave = null;
      _approved = false;
    }
  }

  /// `true` se a navegação pode continuar.
  Future<bool> canLeave() => _approved
      ? Future.value(true)
      : (_confirmLeave?.call() ?? Future.value(true));

  /// Pergunta uma vez e, se a pessoa aceitar sair, não pergunta de novo para as
  /// navegações seguintes (usado ao encerrar a sessão, que navega sozinha).
  Future<bool> confirmAndApprove() async {
    final ok = await canLeave();
    if (ok) _approved = true;
    return ok;
  }
}
