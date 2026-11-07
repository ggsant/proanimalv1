import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/auth_repository.dart';
import '../models/auth_user.dart';

/// Situação do login.
enum AuthStatus {
  /// Sem login.
  signedOut,

  /// Logado e na lista de administradores.
  admin,

  /// Logado, mas não foi possível verificar se é administrador (rede).
  accessCheckFailed,
}

/// Login do administrador: entrar, sair e saber se a conta é da gestão.
class AuthController extends ChangeNotifier {
  AuthController(this._repository);

  final AuthRepository _repository;
  StreamSubscription<AuthUser?>? _subscription;

  AuthStatus _status = AuthStatus.signedOut;
  AuthUser? _user;
  String? _message;
  bool _busy = false;
  bool _leftByChoice = false;

  AuthStatus get status => _status;
  AuthUser? get user => _user;
  bool get isAdmin => _status == AuthStatus.admin;

  /// Mensagem de erro ou aviso para a tela de login.
  String? get message => _message;

  /// Entrando ou verificando o acesso.
  bool get isBusy => _busy;

  /// Restaura a sessão guardada no navegador e verifica o acesso. Chamado
  /// antes de `runApp`, para as rotas já nascerem com o estado certo.
  Future<void> initialize() async {
    final restored = await _repository.restoreSession();
    if (restored != null) await _verify(restored);
    _subscription = _repository.userChanges().listen((user) {
      // Saiu em outra aba, ou a sessão expirou.
      if (user == null && _status != AuthStatus.signedOut) {
        _setSignedOut();
      }
    });
  }

  /// Entra com e-mail e senha. O erro nunca revela se o e-mail existe.
  Future<void> signIn(String email, String password) async {
    if (_busy) return;
    _busy = true;
    _message = null;
    _leftByChoice = false;
    notifyListeners();
    try {
      final user = await _repository.signIn(email, password);
      await _verify(user);
    } on AuthFailure catch (e) {
      _message = _messageFor(e.kind);
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  /// Tenta de novo a verificação de acesso (depois de falha de rede).
  Future<void> retryAccessCheck() async {
    final user = _user;
    if (user == null || _busy) return;
    _busy = true;
    _message = null;
    notifyListeners();
    try {
      await _verify(user);
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    await _repository.signOut();
    _message = null;
    _leftByChoice = true;
    _setSignedOut();
  }

  /// Verdadeiro uma vez depois que a pessoa clicou em "Sair": o roteador usa
  /// isso para voltar à home em vez de pedir login de novo.
  bool takeLeftByChoice() {
    final value = _leftByChoice;
    _leftByChoice = false;
    return value;
  }

  Future<void> _verify(AuthUser user) async {
    _user = user;
    try {
      if (await _repository.isAdmin(user.uid)) {
        _status = AuthStatus.admin;
        _message = null;
      } else {
        await _repository.signOut();
        _user = null;
        _status = AuthStatus.signedOut;
        _message = 'Esta conta não tem acesso à gestão.';
      }
    } on AuthFailure {
      _status = AuthStatus.accessCheckFailed;
      _message = 'Não foi possível verificar o acesso. Verifique a conexão e tente de novo.';
    }
    notifyListeners();
  }

  void _setSignedOut() {
    _user = null;
    _status = AuthStatus.signedOut;
    notifyListeners();
  }

  String _messageFor(AuthFailureKind kind) => switch (kind) {
    AuthFailureKind.invalidCredentials => 'E-mail ou senha incorretos.',
    AuthFailureKind.tooManyRequests =>
      'Muitas tentativas. Aguarde um pouco e tente de novo.',
    AuthFailureKind.network =>
      'Sem conexão. Verifique a internet e tente de novo.',
    AuthFailureKind.unknown => 'Não foi possível entrar. Tente de novo.',
  };

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
