import 'package:flutter/material.dart';

import '../../../design_system/design_system.dart';
import '../../../shared/formatters.dart';
import '../models/ledger_entry.dart';
import 'finance_helpers.dart';

/// Lista em tabela (largura expandida): lançamento, tipo, valor, data e ações.
class LedgerTable extends StatelessWidget {
  const LedgerTable({
    super.key,
    required this.entries,
    required this.now,
    required this.onOpen,
  });

  final List<LedgerEntry> entries;
  final DateTime now;
  final ValueChanged<LedgerEntry> onOpen;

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
                      flex: 5,
                      child: Text('LANÇAMENTO', style: headerStyle),
                    ),
                    Expanded(flex: 2, child: Text('TIPO', style: headerStyle)),
                    Expanded(flex: 2, child: Text('VALOR', style: headerStyle)),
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
            for (final entry in entries)
              _Row(entry: entry, now: now, onOpen: () => onOpen(entry)),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.entry, required this.now, required this.onOpen});

  final LedgerEntry entry;
  final DateTime now;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    return Semantics(
      container: true,
      label:
          '${entry.type.label}: ${entry.description}, ${ledgerAmountText(entry)}',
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
                flex: 5,
                child: Row(
                  children: [
                    PaAvatar(name: entry.description),
                    const SizedBox(width: PaSpace.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            entry.description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: pa.text.subtitle,
                          ),
                          Text(
                            ledgerSubtitle(entry),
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
                  child: LedgerTypeBadge(type: entry.type),
                ),
              ),
              Expanded(flex: 2, child: LedgerAmount(entry: entry)),
              Expanded(
                flex: 2,
                child: Text(
                  formatShortDate(entry.date, now: now),
                  style: pa.text.bodySmall,
                ),
              ),
              Expanded(
                flex: 2,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: PaButton(
                    label: 'Detalhes',
                    variant: PaButtonVariant.secondary,
                    dense: true,
                    onPressed: onOpen,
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

/// Cartão do lançamento para as larguras compacta e média.
class LedgerCard extends StatelessWidget {
  const LedgerCard({
    super.key,
    required this.entry,
    required this.now,
    required this.onOpen,
  });

  final LedgerEntry entry;
  final DateTime now;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    return Semantics(
      container: true,
      label:
          '${entry.type.label}: ${entry.description}, ${ledgerAmountText(entry)}',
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
                  PaAvatar(name: entry.description),
                  const SizedBox(width: PaSpace.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(entry.description, style: pa.text.subtitle),
                        Text(ledgerSubtitle(entry), style: pa.text.bodySmall),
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
                  LedgerTypeBadge(type: entry.type),
                  Text(
                    formatShortDate(entry.date, now: now),
                    style: pa.text.caption,
                  ),
                ],
              ),
              const SizedBox(height: PaSpace.sm),
              LedgerAmount(entry: entry),
              const SizedBox(height: PaSpace.md),
              PaButton(
                label: 'Detalhes',
                variant: PaButtonVariant.secondary,
                dense: true,
                expanded: true,
                onPressed: onOpen,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
