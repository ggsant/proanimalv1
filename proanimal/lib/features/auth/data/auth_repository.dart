import '../models/auth_user.dart';

enum AuthFailureKind { invalidCredentials, tooManyRequests, network, unknown }

/// Falha de login ou de verificação de acesso.
class AuthFailure implements Exception {
  const AuthFailure(this.kind);
  final AuthFailureKind kind;

  @override
  String toString() => 'AuthFailure($kind)';
}

/// Login e lista de administradores. A implementação real usa o Firebase
/// Authentication e o documento `admins/{uid}` (ADR 0006).
abstract class AuthRepository {
  /// Estado de login atual, já resolvido (a sessão guardada no navegador é
  /// restaurada antes de responder).
  Future<AuthUser?> restoreSession();

  /// Mudanças de login depois do estado inicial.
  Stream<AuthUser?> userChanges();

  /// Entra com e-mail e senha. Lança [AuthFailure].
  Future<AuthUser> signIn(String email, String password);

  Future<void> signOut();

  /// Se o UID está na lista de administradores. Lança [AuthFailure] com
  /// `network` quando não consegue verificar.
  Future<bool> isAdmin(String uid);
}
