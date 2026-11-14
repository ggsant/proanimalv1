import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../design_system/design_system.dart';
import '../models/donation_status.dart';
import '../../../shared/app_clock.dart';
import '../../../shared/formatters.dart';
import '../../../shared/load_state.dart';
import '../../finance/state/receipt_picker.dart';
import '../../finance/state/receipt_processor.dart';
import '../data/donation_repository.dart';
import '../models/donation.dart';
import '../models/donation_type.dart';
import '../state/donation_catalog_controller.dart';
import '../state/donation_form_controller.dart';
import '../widgets/donation_catalog_dialog.dart';
import '../widgets/donation_form_dialog.dart';
import '../state/donations_controller.dart';
import '../widgets/donation_dialog.dart';
import '../widgets/donations_list_items.dart';

/// Doações da gestão (`/admin/doacoes`): resumo, busca, filtros e a lista no
/// mesmo layout dos pedidos de adoção (tabela no computador, cartões nas
/// demais larguras).
class DonationsPage extends StatefulWidget {
  const DonationsPage({super.key});

  @override
  State<DonationsPage> createState() => _DonationsPageState();
}

class _DonationsPageState extends State<DonationsPage> {
  /// Muda a cada "Limpar": o campo de busca nasce de novo (ver [PaSearchField]).
  int _searchEpoch = 0;

  Future<void> _open(DonationsController controller, Donation donation) =>
      showDialog<void>(
        context: context,
        builder: (_) => DonationDialog(
          controller: controller,
          donationId: donation.id,
          now: context.read<AppClock>().now(),
        ),
      );

  Future<void> _register() async {
    final catalog = context.read<DonationCatalogController>();
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => DonationFormDialog(
        controller: DonationFormController(
          context.read<DonationRepository>(),
          receiptPicker: context.read<ReceiptPicker>(),
          receiptProcessor: context.read<ReceiptProcessor>(),
          origin: DonationOrigin.manual,
          type: DonationType.money,
          paymentMethods: catalog.paymentMethods,
          deliveryOptions: catalog.deliveryOptions,
          clock: context.read<AppClock>(),
        ),
        title: 'Registrar doação',
        description:
            'Registre uma doação recebida pela equipe (por exemplo, em mãos '
            'ou por Pix na conta da ONG).',
        submitLabel: 'Registrar doação',
      ),
    );
    if (saved == true && mounted) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(const SnackBar(content: Text('Doação registrada.')));
    }
  }

  Future<void> _editCatalog() => showDialog<void>(
    context: context,
    builder: (_) => DonationCatalogDialog(
      controller: context.read<DonationCatalogController>(),
    ),
  );

  Future<void> _confirm(
    DonationsController controller,
    Donation donation,
  ) async {
    await controller.confirm(donation);
    if (!mounted || controller.actionError != null) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(content: Text('Doação de ${donation.donorName} confirmada.')),
      );
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<DonationsController>();
    final clock = context.read<AppClock>();
    final size = context.windowSize;
    final now = clock.now();
    final state = controller.state;

    return PaPage(
      title: 'Doações',
      subtitle: 'Confirme o recebimento de doações financeiras e de materiais.',
      actions: [
        PaButton(
          label: 'Itens e formas',
          icon: Icons.tune,
          variant: PaButtonVariant.secondary,
          dense: size == PaWindowSize.compact,
          onPressed: _editCatalog,
        ),
        PaButton(
          label: 'Registrar doação',
          icon: Icons.add,
          dense: size == PaWindowSize.compact,
          onPressed: _register,
        ),
      ],
      child: switch (state) {
        LoadStateLoading<List<Donation>>() => Semantics(
          label: 'Carregando doações',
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
        LoadStateError<List<Donation>>() => PaEmptyState(
          icon: Icons.cloud_off_outlined,
          title: 'Não foi possível carregar as doações',
          message:
              'Verifique a conexão e tente de novo. Se o problema continuar, '
              'confira se sua conta está na lista de administradores.',
          action: PaButton(
            label: 'Tentar novamente',
            icon: Icons.refresh,
            onPressed: controller.start,
          ),
        ),
        LoadStateData<List<Donation>>() => Column(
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
            if (controller.donations.isEmpty)
              const PaEmptyState(
                icon: Icons.volunteer_activism_outlined,
                title: 'Nenhuma doação ainda',
                message:
                    'Quando alguém avisar uma doação na página "Como ajudar", '
                    'ela aparece aqui para você confirmar o recebimento.',
              )
            else ...[
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: PaSearchField(
                  key: ValueKey('busca-doacoes-$_searchEpoch'),
                  label: 'Buscar doações',
                  hint: 'Buscar por nome ou palavra-chave',
                  onChanged: controller.setQuery,
                ),
              ),
              const SizedBox(height: PaSpace.md),
              Wrap(
                spacing: PaSpace.sm,
                runSpacing: PaSpace.sm,
                children: [
                  for (final filter in DonationFilter.values)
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
                  title: 'Nenhuma doação encontrada',
                  message: 'Nenhuma doação combina com a busca e o filtro.',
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
                DonationsTable(
                  donations: controller.visible,
                  now: now,
                  isWorking: controller.isWorking,
                  onOpen: (d) => _open(controller, d),
                  onConfirm: (d) => _confirm(controller, d),
                )
              else
                Column(
                  children: [
                    for (final donation in controller.visible)
                      Padding(
                        padding: const EdgeInsets.only(bottom: PaSpace.md),
                        child: DonationCard(
                          donation: donation,
                          now: now,
                          working: controller.isWorking(donation.id),
                          onOpen: () => _open(controller, donation),
                          onConfirm: () => _confirm(controller, donation),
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

/// Três cartões-resumo: a confirmar, confirmadas e recebido em dinheiro.
class _Summary extends StatelessWidget {
  const _Summary({required this.controller, required this.wide});

  final DonationsController controller;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final cards = [
      PaStatCard(label: 'A confirmar', value: '${controller.pendingCount}'),
      PaStatCard(
        label: 'Confirmadas (30 dias)',
        value: '${controller.confirmedLast30Count}',
      ),
      PaStatCard(
        label: 'Recebido em dinheiro (30 dias)',
        value: formatBrl(controller.moneyLast30Cents),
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
