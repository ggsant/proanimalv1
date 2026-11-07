import 'package:flutter_test/flutter_test.dart';
import 'package:proanimal/features/auth/models/auth_user.dart';
import 'package:proanimal/features/auth/state/auth_controller.dart';

import '../support/fakes.dart';

void main() {
  late FakeAuthRepository repo;
  late AuthController auth;

  setUp(() {
    repo = FakeAuthRepository();
    auth = AuthController(repo);
  });

  tearDown(() => auth.dispose());

  test('sem sessão guardada começa deslogado', () async {
    await auth.initialize();
    expect(auth.status, AuthStatus.signedOut);
    expect(auth.isAdmin, isFalse);
  });

  test('restaura a sessão de um administrador depois de atualizar a página (CA-05)', () async {
    repo = FakeAuthRepository(
      signedIn: const AuthUser(uid: 'uid-ana', email: 'ana@exemplo.test'),
    );
    auth = AuthController(repo);
    await auth.initialize();
    expect(auth.status, AuthStatus.admin);
    expect(auth.user?.uid, 'uid-ana');
  });

  test('entrar com e-mail e senha corretos (CA-01)', () async {
    await auth.initialize();
    await auth.signIn('ana@exemplo.test', 'senha-correta');
    expect(auth.isAdmin, isTrue);
    expect(auth.message, isNull);
    expect(auth.isBusy, isFalse);
  });

  test(
    'senha errada: mensagem genérica e continua deslogado (CA-02)',
    () async {
      await auth.initialize();
      await auth.signIn('ana@exemplo.test', 'errada');
      expect(auth.isAdmin, isFalse);
      expect(auth.message, 'E-mail ou senha incorretos.');
    },
  );

  test(
    'e-mail inexistente recebe a MESMA mensagem (não revela se existe) (CA-02)',
    () async {
      await auth.initialize();
      await auth.signIn('ninguem@exemplo.test', 'qualquer');
      final unknown = auth.message;
      await auth.signIn('ana@exemplo.test', 'errada');
      expect(unknown, auth.message);
    },
  );

  test(
    'conta autenticada fora da lista de administradores é desconectada (CA-10)',
    () async {
      repo.accounts['bia@exemplo.test'] = 'senha-bia';
      await auth.initialize();
      await auth.signIn('bia@exemplo.test', 'senha-bia');
      expect(auth.isAdmin, isFalse);
      expect(auth.message, 'Esta conta não tem acesso à gestão.');
      expect(repo.current, isNull, reason: 'a sessão foi encerrada');
    },
  );

  test('falha de rede ao verificar o acesso não desconecta e permite tentar de novo', () async {
    repo.failIsAdmin = true;
    await auth.initialize();
    await auth.signIn('ana@exemplo.test', 'senha-correta');
    expect(auth.status, AuthStatus.accessCheckFailed);
    expect(auth.message, contains('Não foi possível verificar o acesso'));
    expect(repo.current, isNotNull);

    repo.failIsAdmin = false;
    await auth.retryAccessCheck();
    expect(auth.isAdmin, isTrue);
    expect(auth.message, isNull);
  });

  test('sair volta ao estado deslogado (CA-06)', () async {
    await auth.initialize();
    await auth.signIn('ana@exemplo.test', 'senha-correta');
    await auth.signOut();
    expect(auth.status, AuthStatus.signedOut);
    expect(auth.user, isNull);
    expect(repo.current, isNull);
  });

  test('sair em outra aba também desloga aqui', () async {
    await auth.initialize();
    await auth.signIn('ana@exemplo.test', 'senha-correta');
    await repo.signOut();
    await Future<void>.delayed(Duration.zero);
    expect(auth.status, AuthStatus.signedOut);
  });

  test('não aceita dois envios ao mesmo tempo', () async {
    await auth.initialize();
    final first = auth.signIn('ana@exemplo.test', 'senha-correta');
    await auth.signIn(
      'ana@exemplo.test',
      'errada',
    ); // ignorado: já está entrando
    await first;
    expect(auth.isAdmin, isTrue);
  });
}
