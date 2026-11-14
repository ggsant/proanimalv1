import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../design_system/design_system.dart';
import '../../../shared/formatters.dart';
import '../../finance/state/receipt_opener.dart';
import '../models/donation.dart';
import '../models/donation_status.dart';
import '../state/donations_controller.dart';
import 'donation_helpers.dart';

/// Detalhes de uma doação: dados do doador e da doação, aviso sobre Finanças e
/// as ações de situação (confirmar, não recebida, voltar para pendente) e de
/// exclusão. Acompanha o controlador em tempo real.
class DonationDialog extends StatelessWidget {
  const DonationDialog({
    super.key,
    required this.controller,
    required this.donationId,
    required this.now,
  });

  final DonationsController controller;
  final String donationId;
  final DateTime now;

  Future<void> _openReceipt(BuildContext context, Donation donation) async {
    final opener = context.read<ReceiptOpener>();
    final receipt = await controller.loadReceipt(donation.id);
    if (receipt != null) await opener.open(receipt);
  }

  Future<void> _delete(BuildContext context, Donation donation) async {
    final revenueNote =
        donation.isMoney && donation.status == DonationStatus.confirmed
        ? ' A receita lançada em Finanças também é removida.'
        : '';
    final confirmed = await showPaConfirmDialog<bool>(
      context,
      title: 'Excluir a doação de ${donationDonorName(donation)}?',
      message:
          'A doação some da lista e dos cartões-resumo, e não dá para '
          'desfazer. Use para avisos falsos ou registros errados.$revenueNote',
      actions: const [
        PaDialogAction(
          value: true,
          label: 'Excluir doação',
          variant: PaButtonVariant.danger,
        ),
        PaDialogAction(value: false, label: 'Cancelar'),
      ],
    );
    if (confirmed != true) return;
    await controller.remove(donation);
    if (context.mounted && controller.actionError == null) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    return Dialog(
      backgroundColor: pa.colors.surface,
      insetPadding: const EdgeInsets.all(PaSpace.lg),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(PaRadii.xl),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: PaSizes.dialogMaxWidth),
        child: ListenableBuilder(
          listenable: controller,
          builder: (context, _) {
            final donation = controller.byId(donationId);
            if (donation == null) {
              return const Padding(
                padding: EdgeInsets.all(PaSpace.xl),
                child: Text('Esta doação não existe mais.'),
              );
            }
            final working = controller.isWorking(donation.id);
            final status = donation.status;
            return SingleChildScrollView(
              padding: const EdgeInsets.all(PaSpace.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: DonationStatusBadge(status: status),
                  ),
                  const SizedBox(height: PaSpace.sm),
                  Semantics(
                    header: true,
                    child: Text(
                      'Doação · ${donationDonorName(donation)}',
                      style: pa.text.headline.copyWith(fontSize: 22),
                    ),
                  ),
                  const SizedBox(height: PaSpace.sm),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: PaStatusBadge(
                      label: 'Dados pessoais · só quem tem acesso a Doações vê',
                      tone: PaBadgeTone.brandStrong,
                      icon: Icons.lock_outline,
                    ),
                  ),
                  const SizedBox(height: PaSpace.lg),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border.all(color: pa.colors.line),
                      borderRadius: PaRadii.mdAll,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        PaSpace.lg,
                        PaSpace.md,
                        PaSpace.lg,
                        PaSpace.xs,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          DonationDetailLine(
                            label: 'Doador',
                            value: donationDonorName(donation),
                          ),
                          if (!donation.showName)
                            const DonationDetailLine(
                              label: 'Divulgação do nome',
                              value: 'Não divulgar o nome',
                            ),
                          DonationDetailLine(
                            label: 'Contato',
                            value: donation.phone.isEmpty
                                ? 'Não informado'
                                : phoneForDisplay(donation.phone),
                          ),
                          DonationDetailLine(
                            label: 'Tipo',
                            value: donation.type.label,
                          ),
                          DonationDetailLine(
                            label: donation.isMoney ? 'Forma' : 'Como entregar',
                            value: donation.method,
                          ),
                          if (donation.isMoney)
                            DonationDetailLine(
                              label: 'Valor',
                              value: formatBrl(donation.amountCents ?? 0),
                            )
                          else ...[
                            DonationDetailLine(
                              label: 'Item',
                              value: donation.itemName ?? '',
                            ),
                            DonationDetailLine(
                              label: 'Quantidade',
                              value: donation.quantity ?? '',
                            ),
                          ],
                          DonationDetailLine(
                            label: 'Data',
                            value: formatFullDate(donation.donatedAt),
                          ),
                          if (donation.isMoney)
                            DonationDetailLine(
                              label: 'Comprovante do doador',
                              value: donation.receiptName ?? 'Sem comprovante',
                              trailing: donation.receiptName == null
                                  ? null
                                  : PaButton(
                                      label: 'Abrir',
                                      icon: Icons.open_in_new,
                                      variant: PaButtonVariant.secondary,
                                      dense: true,
                                      onPressed: () =>
                                          _openReceipt(context, donation),
                                    ),
                            ),
                          if (donation.message != null &&
                              donation.message!.isNotEmpty)
                            DonationDetailLine(
                              label: 'Mensagem',
                              value: donation.message!,
                            ),
                        ],
                      ),
                    ),
                  ),
                  if (donation.isMoney) ...[
                    const SizedBox(height: PaSpace.md),
                    PaBanner(
                      tone: PaTone.warning,
                      message: status == DonationStatus.confirmed
                          ? 'Esta doação gerou uma receita em Finanças. Voltar '
                                'a Pendente, marcar Não recebida ou excluir a '
                                'doação remove essa receita.'
                          : 'Confirmar o recebimento lança uma receita em '
                                'Finanças. Desfazer a confirmação remove essa '
                                'receita.',
                    ),
                  ],
                  if (controller.actionError != null) ...[
                    const SizedBox(height: PaSpace.md),
                    PaBanner(
                      tone: PaTone.error,
                      message: controller.actionError!,
                    ),
                  ],
                  const SizedBox(height: PaSpace.xl),
                  if (status != DonationStatus.confirmed)
                    PaButton(
                      label: 'Confirmar recebimento',
                      expanded: true,
                      isLoading: working,
                      loadingLabel: 'Aguarde…',
                      onPressed: () => controller.confirm(donation),
                    ),
                  if (status != DonationStatus.notReceived) ...[
                    const SizedBox(height: PaSpace.sm),
                    PaButton(
                      label: 'Não recebida',
                      variant: PaButtonVariant.danger,
                      expanded: true,
                      onPressed: working
                          ? null
                          : () => controller.markNotReceived(donation),
                    ),
                  ],
                  if (status != DonationStatus.pending) ...[
                    const SizedBox(height: PaSpace.sm),
                    PaButton(
                      label: 'Voltar para pendente',
                      variant: PaButtonVariant.secondary,
                      expanded: true,
                      onPressed: working
                          ? null
                          : () => controller.setStatus(
                              donation,
                              DonationStatus.pending,
                            ),
                    ),
                  ],
                  const SizedBox(height: PaSpace.sm),
                  PaButton(
                    label: 'Excluir doação',
                    variant: PaButtonVariant.dangerText,
                    expanded: true,
                    onPressed: working
                        ? null
                        : () => _delete(context, donation),
                  ),
                  const SizedBox(height: PaSpace.sm),
                  PaButton(
                    label: 'Fechar',
                    variant: PaButtonVariant.tertiary,
                    expanded: true,
                    autofocus: true,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
