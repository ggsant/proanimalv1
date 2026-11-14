import 'package:flutter/material.dart';

import '../components/pa_brand_mark.dart';
import '../components/pa_tappable.dart';
import '../theme/pa_theme.dart';
import '../tokens/colors.dart';
import '../tokens/breakpoints.dart';
import '../tokens/radii.dart';
import '../tokens/sizes.dart';
import '../tokens/spacing.dart';

/// Item de navegação da gestão.
class PaNavItem {
  const PaNavItem({
    required this.label,
    required this.onPressed,
    this.selected = false,
    this.icon,
    this.badge,
  });

  final String label;
  final VoidCallback onPressed;
  final bool selected;
  final IconData? icon;

  /// Contador ao lado do rótulo (ex.: doações pendentes). Some quando é nulo
  /// ou zero.
  final int? badge;
}

/// Casca da área administrativa.
///
/// - Largura expandida (≥ 1024 px): menu lateral fixo.
/// - Menor: barra superior com botão "Menu" que abre o menu recolhível.
class PaAdminShell extends StatelessWidget {
  const PaAdminShell({
    super.key,
    required this.child,
    required this.navItems,
    required this.onBrandPressed,
    required this.footerLabel,
    required this.onFooterPressed,
    this.sectionLabel = 'Gestão',
    this.notice,
    this.signOutLabel,
    this.onSignOut,
  });

  final Widget child;
  final List<PaNavItem> navItems;
  final VoidCallback onBrandPressed;

  /// Ação fixa no fim do menu (ex.: "Ver site público").
  final String footerLabel;
  final VoidCallback onFooterPressed;
  final String sectionLabel;

  /// Aviso discreto no topo do conteúdo.
  final String? notice;

  /// Ação de sair da sessão (ex.: "Sair"), abaixo de [footerLabel].
  final String? signOutLabel;
  final VoidCallback? onSignOut;

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    final size = context.windowSize;
    final expanded = size == PaWindowSize.expanded;

    final content = Column(
      children: [
        if (notice != null) _NoticeBar(text: notice!),
        Expanded(child: child),
      ],
    );

    if (expanded) {
      return Scaffold(
        body: Row(
          children: [
            SizedBox(
              width: PaSizes.sidebarWidth,
              child: ColoredBox(
                color: pa.colors.primary,
                child: _MenuContent(
                  sectionLabel: sectionLabel,
                  navItems: navItems,
                  footerLabel: footerLabel,
                  onFooterPressed: onFooterPressed,
                  onBrandPressed: onBrandPressed,
                  logoSize: PaSizes.sidebarLogo,
                  signOutLabel: signOutLabel,
                  onSignOut: onSignOut,
                ),
              ),
            ),
            Expanded(child: content),
          ],
        ),
      );
    }

    return Scaffold(
      drawer: Drawer(
        width: PaSizes.drawerWidth,
        child: SafeArea(
          child: Builder(
            builder: (drawerContext) => _MenuContent(
              sectionLabel: sectionLabel,
              navItems: [
                for (final item in navItems)
                  PaNavItem(
                    label: item.label,
                    icon: item.icon,
                    selected: item.selected,
                    badge: item.badge,
                    onPressed: () {
                      Navigator.of(drawerContext).pop();
                      item.onPressed();
                    },
                  ),
              ],
              footerLabel: footerLabel,
              onFooterPressed: () {
                Navigator.of(drawerContext).pop();
                onFooterPressed();
              },
              onBrandPressed: () {
                Navigator.of(drawerContext).pop();
                onBrandPressed();
              },
              logoSize: PaSizes.sidebarLogo,
              signOutLabel: signOutLabel,
              onSignOut: onSignOut == null
                  ? null
                  : () {
                      Navigator.of(drawerContext).pop();
                      onSignOut!();
                    },
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          _TopBar(sectionLabel: sectionLabel, onBrandPressed: onBrandPressed),
          Expanded(child: content),
        ],
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.sectionLabel, required this.onBrandPressed});

  final String sectionLabel;
  final VoidCallback onBrandPressed;

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    final c = pa.colors;
    return ColoredBox(
      color: c.primary,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: PaSpace.lg,
            vertical: PaSpace.sm,
          ),
          child: Row(
            children: [
              PaBrandMark(
                height: PaSizes.chipLogo,
                onChip: true,
                onPressed: onBrandPressed,
                semanticLabel: 'Ir para o site público',
              ),
              const SizedBox(width: PaSpace.md),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: c.onPrimary.withValues(alpha: 0.18),
                  borderRadius: PaRadii.pillAll,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: PaSpace.md - 2,
                    vertical: PaSpace.xs - 1,
                  ),
                  child: Text(
                    sectionLabel,
                    style: pa.text.caption.copyWith(color: c.onPrimary),
                  ),
                ),
              ),
              const Spacer(),
              Builder(
                builder: (context) => PaTappable(
                  onPressed: () => Scaffold.of(context).openDrawer(),
                  semanticLabel: 'Abrir menu da gestão',
                  borderRadius: PaRadii.pillAll,
                  hoverColor: c.onPrimary.withValues(alpha: 0.12),
                  focusRingColor: c.onPrimary,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: c.onPrimary.withValues(alpha: 0.18),
                      borderRadius: PaRadii.pillAll,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: PaSpace.lg,
                        vertical: PaSpace.md,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.menu,
                            size: PaSizes.iconMd - 4,
                            color: c.onPrimary,
                          ),
                          const SizedBox(width: PaSpace.sm),
                          Text(
                            'Menu',
                            style: pa.text.label.copyWith(
                              color: c.onPrimary,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuContent extends StatelessWidget {
  const _MenuContent({
    required this.sectionLabel,
    required this.navItems,
    required this.footerLabel,
    required this.onFooterPressed,
    required this.onBrandPressed,
    required this.logoSize,
    this.signOutLabel,
    this.onSignOut,
  });

  final String sectionLabel;
  final List<PaNavItem> navItems;
  final String footerLabel;
  final VoidCallback onFooterPressed;
  final VoidCallback onBrandPressed;
  final double logoSize;
  final String? signOutLabel;
  final VoidCallback? onSignOut;

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    final c = pa.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        PaSpace.lg,
        PaSpace.xl + 2,
        PaSpace.lg,
        PaSpace.lg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              PaBrandMark(
                height: logoSize,
                onChip: true,
                onPressed: onBrandPressed,
                semanticLabel: 'Ir para o site público',
              ),
              const SizedBox(width: PaSpace.md),
              Expanded(
                child: Text(
                  '$sectionLabel\n${pa.brand.name}',
                  style: pa.text.bodySmall.copyWith(color: c.onPrimary),
                ),
              ),
            ],
          ),
          const SizedBox(height: PaSpace.xl),
          Semantics(
            container: true,
            label: 'Navegação da gestão',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [for (final item in navItems) _NavTile(item: item)],
            ),
          ),
          const Spacer(),
          _MenuButton(
            label: footerLabel,
            icon: Icons.open_in_new,
            onPressed: onFooterPressed,
          ),
          if (signOutLabel != null && onSignOut != null) ...[
            const SizedBox(height: PaSpace.sm),
            _MenuButton(
              label: signOutLabel!,
              icon: Icons.logout,
              onPressed: onSignOut!,
            ),
          ],
        ],
      ),
    );
  }
}

/// Botão de contorno claro do menu escuro.
class _MenuButton extends StatelessWidget {
  const _MenuButton({
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    final c = pa.colors;
    return PaTappable(
      onPressed: onPressed,
      borderRadius: PaRadii.mdAll,
      hoverColor: c.onPrimary.withValues(alpha: 0.1),
      focusRingColor: c.onPrimary,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: PaRadii.mdAll,
          border: Border.all(
            color: c.onPrimary.withValues(alpha: 0.6),
            width: PaSizes.borderStrong,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: PaSpace.md + 2,
            vertical: PaSpace.md,
          ),
          child: Row(
            children: [
              Icon(icon, size: PaSizes.iconSm, color: c.onPrimary),
              const SizedBox(width: PaSpace.sm),
              Expanded(
                child: Text(
                  label,
                  style: pa.text.label.copyWith(
                    color: c.onPrimary,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavTile extends StatelessWidget {
  const _NavTile({required this.item});

  final PaNavItem item;

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    final c = pa.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: PaSpace.xs),
      child: PaTappable(
        onPressed: item.onPressed,
        selected: item.selected,
        semanticLabel: item.badge != null && item.badge! > 0
            ? '${item.label}, ${item.badge} pendentes'
            : null,
        borderRadius: PaRadii.mdAll,
        hoverColor: c.onPrimary.withValues(alpha: 0.1),
        focusRingColor: c.onPrimary,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: item.selected
                ? c.onPrimary.withValues(alpha: 0.16)
                : Colors.transparent,
            borderRadius: PaRadii.mdAll,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: PaSpace.md + 2,
              vertical: PaSpace.md,
            ),
            child: Row(
              children: [
                if (item.icon != null) ...[
                  Icon(item.icon, size: PaSizes.iconMd - 4, color: c.onPrimary),
                  const SizedBox(width: PaSpace.md),
                ],
                Expanded(
                  child: Text(
                    item.label,
                    style: pa.text.label.copyWith(color: c.onPrimary),
                  ),
                ),
                if (item.badge != null && item.badge! > 0) ...[
                  DecoratedBox(
                    decoration: const BoxDecoration(
                      color: PaColors.danger,
                      borderRadius: PaRadii.pillAll,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: PaSpace.sm,
                        vertical: PaSpace.xxs,
                      ),
                      child: Text(
                        '${item.badge}',
                        style: pa.text.labelSmall.copyWith(
                          color: PaColors.onDanger,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: PaSpace.sm),
                ],
                if (item.selected)
                  Icon(
                    Icons.chevron_right,
                    size: PaSizes.iconSm,
                    color: c.onPrimary,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NoticeBar extends StatelessWidget {
  const _NoticeBar({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    return Semantics(
      container: true,
      child: SizedBox(
        width: double.infinity,
        child: ColoredBox(
          color: pa.colors.subtle,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: PaSpace.lg,
              vertical: PaSpace.sm,
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline,
                  size: PaSizes.iconSm,
                  color: pa.colors.muted,
                ),
                const SizedBox(width: PaSpace.sm),
                Expanded(child: Text(text, style: pa.text.caption)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
