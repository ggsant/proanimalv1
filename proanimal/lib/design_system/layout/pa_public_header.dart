import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../components/pa_brand_mark.dart';
import '../components/pa_tappable.dart';
import '../theme/pa_theme.dart';
import '../tokens/breakpoints.dart';
import '../tokens/radii.dart';
import '../tokens/sizes.dart';
import '../tokens/spacing.dart';

part 'pa_public_header.freezed.dart';

/// Aba do cabeçalho público. Com [onPressed] é um link de navegação; sem ele
/// é só um texto (item que ainda não existe), que mostra [hint] ao lado.
@freezed
abstract class PaHeaderTab with _$PaHeaderTab {
  const factory PaHeaderTab({
    required String label,

    /// A aba da página atual (sublinhada e lida como "selecionada").
    @Default(false) bool selected,
    VoidCallback? onPressed,

    /// Aviso curto ao lado de uma aba sem ação (ex.: "Em breve").
    String? hint,
  }) = _PaHeaderTab;
}

/// Cabeçalho da área pública: marca (logo + nome) que leva à página inicial,
/// abas de navegação ao lado da marca e ações à direita. Abaixo de 1024 px as
/// abas descem para uma segunda linha.
class PaPublicHeader extends StatelessWidget {
  const PaPublicHeader({
    super.key,
    required this.onBrandPressed,
    this.tabs = const [],
    this.actions = const [],
  });

  final VoidCallback onBrandPressed;
  final List<PaHeaderTab> tabs;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final c = context.pa.colors;
    final compact = context.windowSize == PaWindowSize.compact;
    // Abaixo de 1024 px não sobra largura para as abas ao lado da logo: elas
    // descem para uma segunda linha.
    final stacked = context.windowSize != PaWindowSize.expanded;
    final brand = PaBrandMark(
      height: compact ? PaSizes.chipLogo + 8 : PaSizes.headerLogo,
      showName: true,
      onPressed: onBrandPressed,
    );
    final tabRow = _TabRow(tabs: tabs);
    return Semantics(
      container: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: c.surface,
          border: Border(bottom: BorderSide(color: c.line)),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? PaSpace.lg : PaSpace.xxl,
            vertical: compact ? PaSpace.sm : PaSpace.md,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  if (stacked || tabs.isEmpty)
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: brand,
                      ),
                    )
                  else ...[
                    brand,
                    const SizedBox(width: PaSpace.xl),
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: tabRow,
                      ),
                    ),
                  ],
                  const SizedBox(width: PaSpace.md),
                  ...actions,
                ],
              ),
              if (stacked && tabs.isNotEmpty) ...[
                const SizedBox(height: PaSpace.xs),
                tabRow,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _TabRow extends StatelessWidget {
  const _TabRow({required this.tabs});

  final List<PaHeaderTab> tabs;

  @override
  Widget build(BuildContext context) {
    if (tabs.isEmpty) return const SizedBox.shrink();
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: 'Navegação principal',
      child: Wrap(
        spacing: PaSpace.xs,
        runSpacing: PaSpace.xs,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [for (final tab in tabs) _Tab(tab: tab)],
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({required this.tab});

  final PaHeaderTab tab;

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    final c = pa.colors;
    final enabled = tab.onPressed != null;
    final style = pa.text.labelSmall.copyWith(
      fontSize: 15,
      color: enabled ? (tab.selected ? c.primary : c.ink) : c.muted,
    );
    final hint = tab.hint;
    final content = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: PaSizes.minTouch),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: tab.selected ? c.primary : Colors.transparent,
              width: 3,
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: PaSpace.md),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Flexible: com fonte grande o texto quebra em vez de estourar.
              Flexible(child: Text(tab.label, style: style)),
              if (hint != null) ...[
                const SizedBox(width: PaSpace.xs + 2),
                Flexible(child: Text('· $hint', style: pa.text.caption)),
              ],
            ],
          ),
        ),
      ),
    );
    if (!enabled) {
      // Sem ação: não é botão nem foca; o leitor de tela lê o aviso junto.
      return Semantics(
        label: hint == null ? tab.label : '${tab.label}, $hint',
        excludeSemantics: true,
        child: content,
      );
    }
    return PaTappable(
      onPressed: tab.onPressed,
      selected: tab.selected,
      semanticLabel: tab.label,
      borderRadius: PaRadii.smAll,
      child: content,
    );
  }
}
