import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../design_system/design_system.dart';
import '../../../shared/formatters.dart';
import '../../../shared/load_state.dart';
import '../../home/public_page_scaffold.dart';
import '../models/ledger_entry.dart';
import '../state/public_ledger_controller.dart';
import '../state/receipt_opener.dart';
import '../widgets/finance_helpers.dart';

/// Prestação de contas pública (`/prestacao-de-contas`): de onde vem o
/// dinheiro e para onde vai, só com lançamentos que a equipe marcou como
/// públicos. Sem login e em tempo real (demanda 005).
class PublicLedgerPage extends StatelessWidget {
  const PublicLedgerPage({super.key});

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    final controller = context.watch<PublicLedgerController>();
    final wide = context.windowSize == PaWindowSize.expanded;
    final state = controller.state;

    return PublicPageScaffold(
      current: PublicTab.accountability,
      child: PaContentContainer(
        maxWidth: PaBreakpoints.publicContentMaxWidth,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      'Prestação de contas',
                      style: pa.text.displaySmall,
                    ),
                  ),
                  const SizedBox(height: PaSpace.sm),
                  Text(
                    'Veja de onde vem o dinheiro do Grupo ProAnimal e como ele '
                    'é usado no cuidado dos animais. Comprovantes das despesas '
                    'estão disponíveis em cada lançamento. Doações aparecem '
                    'sem nome, exceto quando a pessoa autoriza.',
                    style: pa.text.bodyLarge,
                  ),
                ],
              ),
            ),
            const SizedBox(height: PaSpace.lg),
            Wrap(
              spacing: PaSpace.sm,
              runSpacing: PaSpace.sm,
              children: [
                for (final period in LedgerPeriod.values)
                  PaChoiceChip(
                    label: period.label,
                    selected: controller.period == period,
                    onPressed: () => controller.setPeriod(period),
                  ),
              ],
            ),
            const SizedBox(height: PaSpace.lg),
            switch (state) {
              LoadStateLoading<List<LedgerEntry>>() => Semantics(
                label: 'Carregando a prestação de contas',
                liveRegion: true,
                child: const Column(
                  children: [
                    PaSkeleton(height: 90, radius: PaRadii.md + 2),
                    SizedBox(height: PaSpace.md),
                    PaSkeleton(height: 160, radius: PaRadii.md + 2),
                  ],
                ),
              ),
              LoadStateError<List<LedgerEntry>>() => PaEmptyState(
                icon: Icons.cloud_off_outlined,
                title: 'Não foi possível carregar a prestação de contas',
                message: 'Verifique a conexão e tente de novo.',
                action: PaButton(
                  label: 'Tentar novamente',
                  icon: Icons.refresh,
                  onPressed: controller.start,
                ),
              ),
              LoadStateData<List<LedgerEntry>>() => _Content(
                controller: controller,
                wide: wide,
              ),
            },
            const SizedBox(height: PaSpace.xl),
            const _HelpCard(),
          ],
        ),
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.controller, required this.wide});

  final PublicLedgerController controller;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final entries = controller.entries;
    final cards = [
      PaStatCard(
        label: 'Recebido',
        value: formatBrl(controller.receivedCents),
        tone: PaStatTone.positive,
      ),
      PaStatCard(
        label: 'Gasto',
        value: formatBrl(controller.spentCents),
        tone: PaStatTone.negative,
      ),
      PaStatCard(
        label: 'Resultado do período',
        value: formatBrl(controller.resultCents),
      ),
    ];
    final from = _SharesPanel(
      title: 'De onde vem',
      shares: controller.incomeByCategory,
      tone: PaBarTone.positive,
    );
    final to = _SharesPanel(
      title: 'Para onde vai',
      shares: controller.expenseByCategory,
      tone: PaBarTone.negative,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (wide)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < cards.length; i++) ...[
                  if (i > 0) const SizedBox(width: PaSpace.md),
                  Expanded(child: cards[i]),
                ],
              ],
            ),
          )
        else
          for (var i = 0; i < cards.length; i++) ...[
            if (i > 0) const SizedBox(height: PaSpace.sm),
            cards[i],
          ],
        const SizedBox(height: PaSpace.lg),
        if (wide)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: from),
                const SizedBox(width: PaSpace.md),
                Expanded(child: to),
              ],
            ),
          )
        else ...[
          from,
          const SizedBox(height: PaSpace.md),
          to,
        ],
        const SizedBox(height: PaSpace.lg),
        _Movements(
          entries: entries,
          lastUpdate: controller.lastUpdate,
          onReceipt: (entry) async {
            final opener = context.read<ReceiptOpener>();
            final receipt = await controller.loadReceipt(entry.id);
            if (receipt != null) {
              await opener.open(receipt);
            } else if (context.mounted) {
              ScaffoldMessenger.of(context)
                ..clearSnackBars()
                ..showSnackBar(
                  const SnackBar(
                    content: Text('Não foi possível abrir o comprovante.'),
                  ),
                );
            }
          },
        ),
      ],
    );
  }
}

/// Cartão branco com título.
class _Panel extends StatelessWidget {
  const _Panel({required this.title, required this.child, this.trailing});

  final String title;
  final Widget child;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: pa.colors.surface,
        borderRadius: PaRadii.lgAll,
        border: Border.all(color: pa.colors.line),
      ),
      child: Padding(
        padding: const EdgeInsets.all(PaSpace.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: PaSpace.md,
              children: [
                Semantics(
                  header: true,
                  child: Text(title, style: pa.text.title),
                ),
                if (trailing != null) Text(trailing!, style: pa.text.bodySmall),
              ],
            ),
            const SizedBox(height: PaSpace.md),
            child,
          ],
        ),
      ),
    );
  }
}

class _SharesPanel extends StatelessWidget {
  const _SharesPanel({
    required this.title,
    required this.shares,
    required this.tone,
  });

  final String title;
  final List<CategoryShare> shares;
  final PaBarTone tone;

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    return _Panel(
      title: title,
      child: shares.isEmpty
          ? Text('Sem lançamentos no período.', style: pa.text.bodySmall)
          : Column(
              children: [
                for (final share in shares) ...[
                  PaProportionBar(
                    label: share.category.label,
                    valueText: '${formatBrl(share.cents)} · ${share.percent}%',
                    fraction: share.percent / 100,
                    tone: tone,
                  ),
                  const SizedBox(height: PaSpace.md),
                ],
              ],
            ),
    );
  }
}

class _Movements extends StatelessWidget {
  const _Movements({
    required this.entries,
    required this.lastUpdate,
    required this.onReceipt,
  });

  final List<LedgerEntry> entries;
  final DateTime? lastUpdate;
  final ValueChanged<LedgerEntry> onReceipt;

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    return _Panel(
      title: 'Movimentações',
      trailing: lastUpdate == null
          ? null
          : 'Última atualização em ${formatLongDate(lastUpdate!)}',
      child: entries.isEmpty
          ? Text(
              'Nenhuma movimentação pública neste período.',
              style: pa.text.body,
            )
          : Column(
              children: [
                for (final entry in entries)
                  DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border(top: BorderSide(color: pa.colors.line)),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: PaSpace.md),
                      child: Semantics(
                        container: true,
                        label:
                            '${entry.type.label}: ${entry.description}, '
                            '${ledgerAmountText(entry)}',
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    entry.description,
                                    style: pa.text.subtitle,
                                  ),
                                  Text(
                                    '${formatLongDate(entry.date)} · '
                                    '${entry.category.label}',
                                    style: pa.text.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: PaSpace.md),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                LedgerAmount(entry: entry),
                                if (!entry.isIncome)
                                  PaButton(
                                    label: 'Ver comprovante',
                                    variant: PaButtonVariant.tertiary,
                                    dense: true,
                                    onPressed: () => onReceipt(entry),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}

/// Chamada final: leva a "Como ajudar".
class _HelpCard extends StatelessWidget {
  const _HelpCard();

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    final compact = context.windowSize == PaWindowSize.compact;
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            'Quero ajudar?',
            style: pa.text.title.copyWith(color: pa.colors.onAccent),
          ),
        ),
        const SizedBox(height: PaSpace.xs),
        Text(
          'Cada contribuição aparece aqui depois de confirmada pela '
          'equipe. Só entram lançamentos marcados como públicos.',
          style: pa.text.body.copyWith(color: pa.colors.onAccent),
        ),
      ],
    );
    final button = PaButton(
      label: 'Como ajudar',
      expanded: compact,
      onPressed: () => context.go('/como-ajudar'),
    );
    // Ocupa toda a largura da página, como os demais blocos.
    return SizedBox(
      width: double.infinity,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: pa.colors.accent,
          borderRadius: PaRadii.lgAll,
        ),
        child: Padding(
          padding: const EdgeInsets.all(PaSpace.lg),
          child: compact
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    text,
                    const SizedBox(height: PaSpace.md),
                    button,
                  ],
                )
              : Row(
                  children: [
                    Expanded(child: text),
                    const SizedBox(width: PaSpace.lg),
                    button,
                  ],
                ),
        ),
      ),
    );
  }
}
