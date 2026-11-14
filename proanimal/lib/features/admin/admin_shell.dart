import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../design_system/design_system.dart';
import '../animals/state/unsaved_changes_guard.dart';
import '../auth/state/auth_controller.dart';
import '../donations/state/donations_controller.dart';

/// Casca da gestão: menu, retorno ao site público e "Sair". Só é montada para
/// administradores logados (o roteador protege `/admin…`).
class AdminShell extends StatelessWidget {
  const AdminShell({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final path = GoRouterState.of(context).uri.path;
    final auth = context.read<AuthController>();
    final guard = context.read<UnsavedChangesGuard>();
    final donations = context.watch<DonationsController>();
    return PaAdminShell(
      onBrandPressed: () => context.go('/'),
      footerLabel: 'Ver site público',
      onFooterPressed: () => context.go('/'),
      signOutLabel: 'Sair',
      // Com alterações não salvas, pergunta antes de encerrar a sessão.
      onSignOut: () async {
        if (await guard.confirmAndApprove()) await auth.signOut();
      },
      navItems: [
        PaNavItem(
          label: 'Animais',
          icon: Icons.pets_outlined,
          selected: path.startsWith('/admin/animais'),
          onPressed: () => context.go('/admin/animais'),
        ),
        PaNavItem(
          label: 'Pedidos de adoção',
          icon: Icons.mail_outline,
          selected: path.startsWith('/admin/pedidos'),
          onPressed: () => context.go('/admin/pedidos'),
        ),
        PaNavItem(
          label: 'Doações',
          icon: Icons.volunteer_activism_outlined,
          selected: path.startsWith('/admin/doacoes'),
          badge: donations.pendingCount,
          onPressed: () => context.go('/admin/doacoes'),
        ),
        PaNavItem(
          label: 'Finanças',
          icon: Icons.account_balance_wallet_outlined,
          selected: path.startsWith('/admin/financas'),
          onPressed: () => context.go('/admin/financas'),
        ),
      ],
      child: child,
    );
  }
}
