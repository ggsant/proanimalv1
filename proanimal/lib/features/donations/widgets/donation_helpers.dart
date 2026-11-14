import 'package:flutter/material.dart';

import '../../../design_system/design_system.dart';
import '../../../shared/formatters.dart';
import '../models/donation.dart';
import '../models/donation_status.dart';

/// "R$ 150,00" (financeira) ou "Ração para filhotes · 10 kg" (materiais).
String donationValueText(Donation d) => d.isMoney
    ? formatBrl(d.amountCents ?? 0)
    : [d.itemName, d.quantity].whereType<String>().join(' · ');

/// "Financeira · Pix", "Materiais · Entrega no abrigo".
String donationKindText(Donation d) => '${d.type.label} · ${d.method}';

/// Nome do doador como a gestão o mostra: sempre o nome real (o nome só é
/// ocultado na exibição pública, que esta demanda não tem).
String donationDonorName(Donation d) =>
    d.donorName.isEmpty ? 'Sem nome' : d.donorName;

/// Selo da situação da doação (texto e ícone, não só cor).
class DonationStatusBadge extends StatelessWidget {
  const DonationStatusBadge({super.key, required this.status});

  final DonationStatus status;

  @override
  Widget build(BuildContext context) => PaStatusBadge(
    label: status.label,
    tone: switch (status) {
      DonationStatus.pending => PaBadgeTone.warning,
      DonationStatus.confirmed => PaBadgeTone.success,
      DonationStatus.notReceived => PaBadgeTone.error,
    },
    icon: switch (status) {
      DonationStatus.pending => Icons.schedule,
      DonationStatus.confirmed => Icons.check_circle_outline,
      DonationStatus.notReceived => Icons.cancel_outlined,
    },
  );
}

/// Linha "rótulo: valor" do detalhe.
class DonationDetailLine extends StatelessWidget {
  const DonationDetailLine({
    super.key,
    required this.label,
    required this.value,
    this.trailing,
  });

  final String label;
  final String value;

  /// Ação ao lado do valor (ex.: "Abrir" o comprovante).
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

/// Telefone brasileiro formatado para leitura (só dígitos viram máscara).
String phoneForDisplay(String digits) {
  if (digits.length == 11) {
    return '(${digits.substring(0, 2)}) ${digits.substring(2, 7)}-${digits.substring(7)}';
  }
  if (digits.length == 10) {
    return '(${digits.substring(0, 2)}) ${digits.substring(2, 6)}-${digits.substring(6)}';
  }
  return digits;
}
