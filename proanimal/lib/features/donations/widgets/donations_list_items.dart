import 'package:flutter/material.dart';

import '../../../design_system/design_system.dart';
import '../../../shared/formatters.dart';
import '../models/donation.dart';
import 'donation_helpers.dart';

/// Botões de ação de uma doação: "Detalhes" sempre e "Confirmar" só nas
/// pendentes.
class _Actions extends StatelessWidget {
  const _Actions({
    required this.donation,
    required this.working,
    required this.onOpen,
    required this.onConfirm,
    this.stretch = false,
  });

  final Donation donation;
  final bool working;
  final VoidCallback onOpen;
  final VoidCallback onConfirm;
  final bool stretch;

  @override
  Widget build(BuildContext context) {
    final details = PaButton(
      label: 'Detalhes',
      variant: PaButtonVariant.secondary,
      dense: true,
      expanded: stretch,
      onPressed: onOpen,
    );
    final confirm = donation.isPending
        ? PaButton(
            label: 'Confirmar',
            dense: true,
            expanded: stretch,
            isLoading: working,
            loadingLabel: 'Aguarde…',
            onPressed: onConfirm,
          )
        : null;
    if (stretch) {
      return Row(
        children: [
          Expanded(child: details),
          if (confirm != null) ...[
            const SizedBox(width: PaSpace.sm),
            Expanded(child: confirm),
          ],
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        details,
        if (confirm != null) ...[const SizedBox(height: PaSpace.xs), confirm],
      ],
    );
  }
}

/// Lista em tabela (largura expandida): doador, situação, valor ou item, data
/// e ações.
class DonationsTable extends StatelessWidget {
  const DonationsTable({
    super.key,
    required this.donations,
    required this.now,
    required this.isWorking,
    required this.onOpen,
    required this.onConfirm,
  });

  final List<Donation> donations;
  final DateTime now;
  final bool Function(String id) isWorking;
  final ValueChanged<Donation> onOpen;
  final ValueChanged<Donation> onConfirm;

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    final headerStyle = pa.text.caption.copyWith(
      fontWeight: FontWeight.w700,
      letterSpacing: 0.4,
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: pa.colors.surface,
        borderRadius: PaRadii.lgAll,
        border: Border.all(color: pa.colors.line),
      ),
      child: ClipRRect(
        borderRadius: PaRadii.lgAll,
        child: Column(
          children: [
            ColoredBox(
              color: pa.colors.subtle,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: PaSpace.lg + 2,
                  vertical: PaSpace.md,
                ),
                child: Row(
                  children: [
                    Expanded(
                      flex: 4,
                      child: Text('DOADOR', style: headerStyle),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text('SITUAÇÃO', style: headerStyle),
                    ),
                    Expanded(
                      flex: 3,
                      child: Text('VALOR OU ITEM', style: headerStyle),
                    ),
                    Expanded(flex: 2, child: Text('DATA', style: headerStyle)),
                    Expanded(
                      flex: 2,
                      child: Text(
                        'AÇÕES',
                        textAlign: TextAlign.end,
                        style: headerStyle,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            for (final donation in donations)
              _Row(
                donation: donation,
                now: now,
                working: isWorking(donation.id),
                onOpen: () => onOpen(donation),
                onConfirm: () => onConfirm(donation),
              ),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.donation,
    required this.now,
    required this.working,
    required this.onOpen,
    required this.onConfirm,
  });

  final Donation donation;
  final DateTime now;
  final bool working;
  final VoidCallback onOpen;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    final name = donationDonorName(donation);
    return Semantics(
      container: true,
      label: 'Doação de $name, ${donation.status.label}',
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: pa.colors.line)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: PaSpace.lg + 2,
            vertical: PaSpace.md,
          ),
          child: Row(
            children: [
              Expanded(
                flex: 4,
                child: Row(
                  children: [
                    PaAvatar(name: name),
                    const SizedBox(width: PaSpace.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            overflow: TextOverflow.ellipsis,
                            style: pa.text.subtitle,
                          ),
                          Text(
                            donationKindText(donation),
                            overflow: TextOverflow.ellipsis,
                            style: pa.text.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                flex: 2,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: DonationStatusBadge(status: donation.status),
                ),
              ),
              Expanded(
                flex: 3,
                child: Padding(
                  padding: const EdgeInsets.only(right: PaSpace.md),
                  child: Text(
                    donationValueText(donation),
                    style: pa.text.label,
                  ),
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  formatShortDate(donation.donatedAt, now: now),
                  style: pa.text.bodySmall,
                ),
              ),
              Expanded(
                flex: 2,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: _Actions(
                    donation: donation,
                    working: working,
                    onOpen: onOpen,
                    onConfirm: onConfirm,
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

/// Cartão da doação para as larguras compacta e média.
class DonationCard extends StatelessWidget {
  const DonationCard({
    super.key,
    required this.donation,
    required this.now,
    required this.working,
    required this.onOpen,
    required this.onConfirm,
  });

  final Donation donation;
  final DateTime now;
  final bool working;
  final VoidCallback onOpen;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    final name = donationDonorName(donation);
    return Semantics(
      container: true,
      label: 'Doação de $name, ${donation.status.label}',
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: pa.colors.surface,
          borderRadius: PaRadii.lgAll,
          border: Border.all(color: pa.colors.line),
        ),
        child: Padding(
          padding: const EdgeInsets.all(PaSpace.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  PaAvatar(name: name),
                  const SizedBox(width: PaSpace.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name, style: pa.text.subtitle),
                        Text(
                          donationKindText(donation),
                          style: pa.text.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: PaSpace.sm),
              Wrap(
                spacing: PaSpace.sm,
                runSpacing: PaSpace.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  DonationStatusBadge(status: donation.status),
                  Text(
                    formatShortDate(donation.donatedAt, now: now),
                    style: pa.text.caption,
                  ),
                ],
              ),
              const SizedBox(height: PaSpace.sm),
              Text(donationValueText(donation), style: pa.text.label),
              const SizedBox(height: PaSpace.md),
              _Actions(
                donation: donation,
                working: working,
                onOpen: onOpen,
                onConfirm: onConfirm,
                stretch: true,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
