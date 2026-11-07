import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../design_system/design_system.dart';

/// Casca da gestão: menu, retorno ao site público e aviso de dados temporários.
///
/// O acesso é aberto nesta etapa (sem login) e **não** representa autorização
/// real; deve ser substituído antes de qualquer operação com dados reais.
class AdminShell extends StatelessWidget {
  const AdminShell({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final path = GoRouterState.of(context).uri.path;
    return PaAdminShell(
      notice: 'Os registros desta etapa são temporários e somem ao atualizar a página.',
      onBrandPressed: () => context.go('/'),
      footerLabel: 'Ver site público',
      onFooterPressed: () => context.go('/'),
      navItems: [
        PaNavItem(
          label: 'Animais',
          icon: Icons.pets_outlined,
          selected: path.startsWith('/admin/animais'),
          onPressed: () => context.go('/admin/animais'),
        ),
      ],
      child: child,
    );
  }
}
