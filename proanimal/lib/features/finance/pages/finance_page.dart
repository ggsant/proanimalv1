import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../design_system/design_system.dart';
import '../../../shared/app_clock.dart';
import '../../../shared/formatters.dart';
import '../../../shared/load_state.dart';
import '../data/finance_repository.dart';
import '../models/ledger_entry.dart';
import '../state/finance_controller.dart';
import '../state/ledger_form_controller.dart';
import '../state/receipt_picker.dart';
import '../state/receipt_processor.dart';
import '../widgets/finance_dialog.dart';
import '../widgets/finance_list_items.dart';
import '../widgets/ledger_form_dialog.dart';

/// Finanças da gestão (`/admin/financas`): resumo, busca, filtros e a lista no
/// mesmo layout de pedidos e doações (tabela no computador, cartões nas demais
/// larguras).
class FinancePage extends StatefulWidget {
  const FinancePage({super.key});

  @override
  State<FinancePage> createState() => _FinancePageState();
}

class _FinancePageState extends State<FinancePage> {
  /// Muda a cada "Limpar": o campo de busca nasce de novo (ver [PaSearchField]).
  int _searchEpoch = 0;

  Future<void> _openForm({LedgerEntry? editing}) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => LedgerFormDialog(
        controller: LedgerFormController(
          context.read<FinanceRepository>(),
          receiptPicker: context.read<ReceiptPicker>(),
          receiptProcessor: context.read<ReceiptProcessor>(),
          editing: editing,
          clock: context.read<AppClock>(),
        ),
      ),
    );
    if (saved == true && mounted) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            content: Text(
              editing == null ? 'Lançamento salvo.' : 'Lançamento atualizado.',
            ),
          ),
        );
    }
  }

  Future<void> _open(FinanceController controller, LedgerEntry entry) =>
      showDialog<void>(
        context: context,
        builder: (_) => LedgerDialog(
          controller: controller,
          entryId: entry.id,
          onEdit: (e) => _openForm(editing: e),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<FinanceController>();
    final size = context.windowSize;
    final now = context.read<AppClock>().now();
    final state = controller.state;

    return PaPage(
      title: 'Finanças',
      subtitle:
          'Receitas e despesas do grupo. Lançamentos públicos alimentam a '
          'prestação de contas.',
      actions: [
        PaButton(
          label: 'Novo lançamento',
          icon: Icons.add,
          dense: size == PaWindowSize.compact,
          onPressed: _openForm,
        ),
      ],
      child: switch (state) {
        LoadStateLoading<List<LedgerEntry>>() => Semantics(
          label: 'Carregando lançamentos',
          liveRegion: true,
          child: Column(
            children: [
              for (var i = 0; i < 3; i++)
                const Padding(
                  padding: EdgeInsets.only(bottom: PaSpace.md),
                  child: PaSkeleton(height: 76, radius: PaRadii.md + 2),
                ),
            ],
          ),
        ),
        LoadStateError<List<LedgerEntry>>() => PaEmptyState(
          icon: Icons.cloud_off_outlined,
          title: 'Não foi possível carregar os lançamentos',
          message:
              'Verifique a conexão e tente de novo. Se o problema continuar, '
              'confira se sua conta está na lista de administradores.',
          action: PaButton(
            label: 'Tentar novamente',
            icon: Icons.refresh,
            onPressed: controller.start,
          ),
        ),
        LoadStateData<List<LedgerEntry>>() => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Summary(
              controller: controller,
              wide: size != PaWindowSize.compact,
            ),
            const SizedBox(height: PaSpace.lg),
            if (controller.actionError != null) ...[
              PaBanner(tone: PaTone.error, message: controller.actionError!),
              const SizedBox(height: PaSpace.md),
            ],
            if (controller.entries.isEmpty)
              PaEmptyState(
                icon: Icons.account_balance_wallet_outlined,
                title: 'Nenhum lançamento ainda',
                message:
                    'Registre a primeira receita ou despesa do grupo. As '
                    'doações confirmadas aparecem aqui sozinhas, como receita.',
                action: PaButton(
                  label: 'Novo lançamento',
                  icon: Icons.add,
                  onPressed: _openForm,
                ),
              )
            else ...[
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: PaSearchField(
                  key: ValueKey('busca-financas-$_searchEpoch'),
                  label: 'Buscar lançamentos',
                  hint: 'Buscar por nome ou palavra-chave',
                  onChanged: controller.setQuery,
                ),
              ),
              const SizedBox(height: PaSpace.md),
              Wrap(
                spacing: PaSpace.sm,
                runSpacing: PaSpace.sm,
                children: [
                  for (final filter in FinanceFilter.values)
                    PaChoiceChip(
                      label: '${filter.label} ${controller.countFor(filter)}',
                      selected: controller.filter == filter,
                      onPressed: () => controller.setFilter(filter),
                    ),
                ],
              ),
              const SizedBox(height: PaSpace.lg),
              if (controller.visible.isEmpty)
                PaEmptyState(
                  icon: Icons.search_off,
                  title: 'Nenhum lançamento encontrado',
                  message: 'Nenhum lançamento combina com a busca e o filtro.',
                  action: PaButton(
                    label: 'Limpar busca e filtros',
                    variant: PaButtonVariant.secondary,
                    onPressed: () {
                      controller.clearSearchAndFilter();
                      setState(() => _searchEpoch++);
                    },
                  ),
                )
              else if (size == PaWindowSize.expanded)
                LedgerTable(
                  entries: controller.visible,
                  now: now,
                  onOpen: (e) => _open(controller, e),
                )
              else
                Column(
                  children: [
                    for (final entry in controller.visible)
                      Padding(
                        padding: const EdgeInsets.only(bottom: PaSpace.md),
                        child: LedgerCard(
                          entry: entry,
                          now: now,
                          onOpen: () => _open(controller, entry),
                        ),
                      ),
                  ],
                ),
            ],
          ],
        ),
      },
    );
  }
}

/// Três cartões-resumo: saldo, receitas e despesas dos últimos 30 dias.
class _Summary extends StatelessWidget {
  const _Summary({required this.controller, required this.wide});

  final FinanceController controller;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final cards = [
      PaStatCard(label: 'Saldo', value: formatBrl(controller.balanceCents)),
      PaStatCard(
        label: 'Receitas (30 dias)',
        value: formatBrl(controller.incomeLast30Cents),
      ),
      PaStatCard(
        label: 'Despesas (30 dias)',
        value: formatBrl(controller.expenseLast30Cents),
      ),
    ];
    if (!wide) {
      return Column(
        children: [
          for (var i = 0; i < cards.length; i++) ...[
            if (i > 0) const SizedBox(height: PaSpace.sm),
            SizedBox(width: double.infinity, child: cards[i]),
          ],
        ],
      );
    }
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < cards.length; i++) ...[
            if (i > 0) const SizedBox(width: PaSpace.md),
            Expanded(child: cards[i]),
          ],
        ],
      ),
    );
  }
}
