import 'package:flutter/material.dart';

import '../../../design_system/design_system.dart';
import '../../../shared/formatters.dart';
import '../models/ledger_entry.dart';
import '../models/ledger_type.dart';

/// "+ R$ 80,00" (receita) ou "− R$ 640,00" (despesa): o sinal diz o tipo,
/// não só a cor.
String ledgerAmountText(LedgerEntry e) =>
    '${e.isIncome ? '+' : '−'} ${formatBrl(e.amountCents)}';

/// "Doações · Na prestação pública" ou "Veterinário · Não publicado".
String ledgerSubtitle(LedgerEntry e) =>
    '${e.category.label} · ${e.isPublic ? 'Na prestação pública' : 'Não publicado'}';

/// Selo "Receita" ou "Despesa" (texto e ícone, não só cor).
class LedgerTypeBadge extends StatelessWidget {
  const LedgerTypeBadge({super.key, required this.type});

  final LedgerType type;

  @override
  Widget build(BuildContext context) => PaStatusBadge(
    label: type.label,
    tone: type.isIncome ? PaBadgeTone.success : PaBadgeTone.error,
    icon: type.isIncome ? Icons.south_west : Icons.north_east,
  );
}

/// Valor do lançamento com cor de apoio (verde na receita, vermelho na
/// despesa); o sinal continua no texto.
class LedgerAmount extends StatelessWidget {
  const LedgerAmount({super.key, required this.entry, this.style});

  final LedgerEntry entry;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    return Text(
      ledgerAmountText(entry),
      style: (style ?? pa.text.label).copyWith(
        color: entry.isIncome ? PaColors.success : PaColors.danger,
      ),
    );
  }
}

/// Linha "rótulo: valor" do detalhe.
class LedgerDetailLine extends StatelessWidget {
  const LedgerDetailLine({
    super.key,
    required this.label,
    required this.value,
    this.trailing,
  });

  final String label;
  final String value;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    return Padding(
      padding: const EdgeInsets.only(bottom: PaSpace.sm),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              container: true,
              label: '$label: $value',
              child: ExcludeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: pa.text.caption),
                    SelectableText(value, style: pa.text.body),
                  ],
                ),
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
