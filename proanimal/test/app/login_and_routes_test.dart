import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:proanimal/app/router.dart';
import 'package:proanimal/design_system/design_system.dart';

import '../support/test_app.dart';

Future<void> typeLogin(
  WidgetTester tester,
  String email,
  String password,
) async {
  await tester.enterText(textFieldLabeled('E-mail'), email);
  await tester.enterText(textFieldLabeled('Senha'), password);
  await tester.pump();
  await tester.tap(find.widgetWithText(PaButton, 'Entrar'));
  await tester.pumpAndSettle();
}

void main() {
  group('Login (RF-01)', () {
    testWidgets('dados corretos entram e mostram a lista (CA-01)', (
      tester,
    ) async {
      await pumpApp(tester, signedIn: false, location: '/entrar');
      await typeLogin(tester, 'ana@exemplo.test', 'senha-correta');

      expect(currentPath(tester), '/admin/animais');
      expect(find.text('Animais'), findsWidgets);
    });

    testWidgets(
      'dados errados mostram mensagem genérica e ficam no login (CA-02)',
      (tester) async {
        await pumpApp(tester, signedIn: false, location: '/entrar');
        await typeLogin(tester, 'ana@exemplo.test', 'errada');

        expect(currentPath(tester), '/entrar');
        expect(
          find.textContaining(
            'E-mail ou senha incorretos.',
            findRichText: true,
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets('e-mail que não existe recebe a mesma mensagem (CA-02)', (
      tester,
    ) async {
      await pumpApp(tester, signedIn: false, location: '/entrar');
      await typeLogin(tester, 'ninguem@exemplo.test', 'qualquer');
      expect(
        find.textContaining('E-mail ou senha incorretos.', findRichText: true),
        findsOneWidget,
      );
    });

    testWidgets('campos vazios pedem o e-mail e a senha, sem tentar entrar', (
      tester,
    ) async {
      final env = await pumpApp(tester, signedIn: false, location: '/entrar');
      await tester.tap(find.widgetWithText(PaButton, 'Entrar'));
      await tester.pumpAndSettle();
      expect(find.text('Informe o e-mail.'), findsOneWidget);
      expect(find.text('Informe a senha.'), findsOneWidget);
      expect(env.auth.isBusy, isFalse);
    });

    testWidgets('conta fora da lista de administradores não entra (CA-10)', (
      tester,
    ) async {
      final env = await pumpApp(tester, signedIn: false, location: '/entrar');
      env.authRepository.accounts['bia@exemplo.test'] = 'senha-bia';
      await typeLogin(tester, 'bia@exemplo.test', 'senha-bia');
      expect(currentPath(tester), '/entrar');
      expect(
        find.textContaining('não tem acesso à gestão', findRichText: true),
        findsOneWidget,
      );
    });

    testWidgets('não tem cadastro de conta nem "esqueci a senha" (CA-03)', (
      tester,
    ) async {
      await pumpApp(tester, signedIn: false, location: '/entrar');
      for (final text in [
        'Cadastr',
        'Criar conta',
        'Esqueci',
        'Recuperar',
        'Registr',
      ]) {
        expect(
          find.textContaining(text, findRichText: true),
          findsNothing,
          reason: text,
        );
      }
    });

    testWidgets('a senha começa escondida e pode ser mostrada', (tester) async {
      await pumpApp(tester, signedIn: false, location: '/entrar');
      expect(
        tester.widget<EditableText>(find.byType(EditableText).last).obscureText,
        isTrue,
      );
      await tester.tap(find.byTooltip('Mostrar senha'));
      await tester.pump();
      expect(
        tester.widget<EditableText>(find.byType(EditableText).last).obscureText,
        isFalse,
      );
    });

    testWidgets('falha de rede na verificação oferece tentar de novo', (
      tester,
    ) async {
      final env = await pumpApp(tester, signedIn: false, location: '/entrar');
      env.authRepository.failIsAdmin = true;
      await typeLogin(tester, 'ana@exemplo.test', 'senha-correta');
      expect(
        find.textContaining(
          'Não foi possível verificar o acesso',
          findRichText: true,
        ),
        findsOneWidget,
      );
      expect(find.text('Tentar novamente'), findsOneWidget);

      env.authRepository.failIsAdmin = false;
      await tester.tap(find.text('Tentar novamente'));
      await tester.pumpAndSettle();
      expect(currentPath(tester), '/admin/animais');
    });
  });

  group('Proteção da gestão e sessão (RF-02)', () {
    testWidgets(
      'sem login, /admin… vai ao login e volta ao destino pedido (CA-04)',
      (tester) async {
        await pumpApp(tester, signedIn: false, location: '/admin/animais/novo');
        expect(currentPath(tester), '/entrar');
        expect(currentUri(tester), contains('voltar='));

        await typeLogin(tester, 'ana@exemplo.test', 'senha-correta');
        expect(currentPath(tester), '/admin/animais/novo');
      },
    );

    testWidgets('/admin sem login também vai ao login', (tester) async {
      await pumpApp(tester, signedIn: false, location: '/admin');
      expect(currentPath(tester), '/entrar');
    });

    testWidgets(
      'sessão restaurada: continua logado depois de atualizar (CA-05)',
      (tester) async {
        await pumpApp(tester, location: '/admin/animais');
        expect(currentPath(tester), '/admin/animais');
      },
    );

    testWidgets('logado, abrir o login vai para a gestão (CA-07)', (
      tester,
    ) async {
      await pumpApp(tester, location: '/entrar');
      expect(currentPath(tester), '/admin/animais');
    });

    testWidgets('"Sair" volta à home e a gestão volta a exigir login (CA-06)', (
      tester,
    ) async {
      await pumpApp(tester, location: '/admin/animais');
      await tester.tap(find.text('Sair'));
      await tester.pumpAndSettle();

      expect(currentPath(tester), '/');
      await tester.tap(find.text('Administração'));
      await tester.pumpAndSettle();
      expect(currentPath(tester), '/entrar');
    });

    testWidgets('no celular, "Sair" está no menu recolhível', (tester) async {
      await pumpApp(tester, size: phone, location: '/admin/animais');
      expect(find.text('Sair'), findsNothing);
      await tester.tap(find.text('Menu'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sair'));
      await tester.pumpAndSettle();
      expect(currentPath(tester), '/');
    });

    testWidgets('sessão que acaba em outra aba leva ao login', (tester) async {
      final env = await pumpApp(tester, location: '/admin/animais');
      await env.authRepository.signOut();
      await tester.pumpAndSettle();
      expect(currentPath(tester), '/entrar');
    });

    testWidgets('visitante abrindo a home não precisa de login', (
      tester,
    ) async {
      await pumpApp(tester, signedIn: false);
      expect(currentPath(tester), '/');
    });

    testWidgets(
      'a gestão não mostra mais o aviso de registros temporários (CA-31)',
      (tester) async {
        await pumpApp(tester, location: '/admin/animais');
        expect(find.textContaining('temporários'), findsNothing);
        expect(find.textContaining('somem ao atualizar'), findsNothing);
      },
    );
  });

  group('safeBackPath', () {
    test('aceita só destinos da gestão', () {
      expect(safeBackPath('/admin/animais/novo'), '/admin/animais/novo');
      expect(safeBackPath('/admin'), '/admin');
      expect(safeBackPath('/admin/animais?x=1'), '/admin/animais?x=1');
    });

    test('recusa endereços de fora e vazios', () {
      expect(safeBackPath(null), isNull);
      expect(safeBackPath(''), isNull);
      expect(safeBackPath('https://mal.exemplo/admin'), isNull);
      expect(safeBackPath('//mal.exemplo/admin'), isNull);
      expect(safeBackPath('/outra-pagina'), isNull);
      expect(safeBackPath('/administrador'), isNull);
      expect(safeBackPath('/admin//x'), isNull);
    });
  });

  group('Rotas da 001 (CA-32)', () {
    testWidgets('acesso direto a cada destino', (tester) async {
      for (final path in [
        '/',
        '/entrar',
        '/admin',
        '/admin/animais',
        '/admin/animais/novo',
      ]) {
        await pumpApp(tester, location: path);
        expect(tester.takeException(), isNull, reason: path);
      }
    });

    testWidgets(
      'edição de animal inexistente mostra mensagem e volta à lista (CA-32)',
      (tester) async {
        await pumpApp(tester, location: '/admin/animais/inexistente/editar');
        expect(find.text('Não encontramos este animal'), findsOneWidget);
        await tester.tap(find.text('Voltar à lista'));
        await tester.pumpAndSettle();
        expect(currentPath(tester), '/admin/animais');
      },
    );

    testWidgets('endereço desconhecido mostra página não encontrada', (
      tester,
    ) async {
      await pumpApp(tester, signedIn: false, location: '/nada-aqui');
      expect(find.text('Página não encontrada'), findsOneWidget);
    });

    testWidgets('tablet usa o menu recolhível', (tester) async {
      await pumpApp(tester, size: tablet, location: '/admin/animais');
      expect(find.text('Menu'), findsOneWidget);
    });

    testWidgets('desktop tem menu lateral fixo', (tester) async {
      await pumpApp(tester, location: '/admin/animais');
      expect(find.byType(Drawer), findsNothing);
      expect(find.text('Ver site público'), findsOneWidget);
    });

    testWidgets('a marca leva à home', (tester) async {
      await pumpApp(tester, location: '/admin/animais');
      await tester.tap(find.byType(PaBrandMark).first);
      await tester.pumpAndSettle();
      expect(currentPath(tester), '/');
    });

    testWidgets('os textos padrão do Flutter estão em português', (
      tester,
    ) async {
      await pumpApp(tester, signedIn: false);
      final context = tester.element(find.byType(Scaffold).first);
      expect(Localizations.localeOf(context), const Locale('pt', 'BR'));
      expect(MaterialLocalizations.of(context).backButtonTooltip, 'Voltar');
    });
  });
}
