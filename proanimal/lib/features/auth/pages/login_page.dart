import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../design_system/design_system.dart';
import '../state/auth_controller.dart';

/// Login do administrador (e-mail e senha). Não há cadastro de conta nem
/// "esqueci a senha" nesta etapa: o primeiro administrador é criado no console
/// do Firebase.
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  String _email = '';
  String _password = '';
  String? _emailError;
  String? _passwordError;

  Future<void> _submit() async {
    final auth = context.read<AuthController>();
    setState(() {
      _emailError = _email.trim().isEmpty ? 'Informe o e-mail.' : null;
      _passwordError = _password.isEmpty ? 'Informe a senha.' : null;
    });
    if (_emailError != null || _passwordError != null) return;
    await auth.signIn(_email, _password);
  }

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    final auth = context.watch<AuthController>();
    final compact = context.windowSize == PaWindowSize.compact;

    return Scaffold(
      body: Column(
        children: [
          PaPublicHeader(
            onBrandPressed: () => context.go('/'),
            actions: [
              PaButton(
                label: 'Voltar ao site',
                variant: PaButtonVariant.secondary,
                dense: compact,
                onPressed: () => context.go('/'),
              ),
            ],
          ),
          Expanded(
            child: SingleChildScrollView(
              child: PaContentContainer(
                maxWidth: PaBreakpoints.publicContentMaxWidth,
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: AutofillGroup(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Semantics(
                            header: true,
                            child: Text(
                              'Entrar na gestão',
                              style: compact
                                  ? pa.text.displaySmall
                                  : pa.text.displayLarge,
                            ),
                          ),
                          const SizedBox(height: PaSpace.sm),
                          Text(
                            'Acesso restrito à equipe do ${pa.brand.organization}.',
                            style: pa.text.bodyLarge.copyWith(
                              color: pa.colors.muted,
                            ),
                          ),
                          const SizedBox(height: PaSpace.xl),
                          if (auth.message != null) ...[
                            PaBanner(
                              tone: PaTone.error,
                              message: auth.message!,
                              action:
                                  auth.status == AuthStatus.accessCheckFailed
                                  ? Wrap(
                                      spacing: PaSpace.sm,
                                      children: [
                                        PaButton(
                                          label: 'Tentar novamente',
                                          dense: true,
                                          isLoading: auth.isBusy,
                                          loadingLabel: 'Verificando…',
                                          onPressed: auth.retryAccessCheck,
                                        ),
                                        PaButton(
                                          label: 'Sair',
                                          variant: PaButtonVariant.secondary,
                                          dense: true,
                                          onPressed: auth.signOut,
                                        ),
                                      ],
                                    )
                                  : null,
                            ),
                            const SizedBox(height: PaSpace.lg),
                          ],
                          PaTextField(
                            label: 'E-mail',
                            isRequired: true,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            autofillHints: const [AutofillHints.email],
                            enabled: !auth.isBusy,
                            errorText: _emailError,
                            onChanged: (value) => _email = value,
                          ),
                          const SizedBox(height: PaSpace.lg),
                          PaPasswordField(
                            label: 'Senha',
                            enabled: !auth.isBusy,
                            errorText: _passwordError,
                            textInputAction: TextInputAction.done,
                            onChanged: (value) => _password = value,
                            onSubmitted: (_) => _submit(),
                          ),
                          const SizedBox(height: PaSpace.xl),
                          PaButton(
                            label: 'Entrar',
                            isLoading: auth.isBusy,
                            loadingLabel: 'Entrando…',
                            expanded: true,
                            onPressed: _submit,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
