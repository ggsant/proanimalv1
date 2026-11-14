import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../design_system/design_system.dart';
import '../../../shared/formatters.dart';
import '../models/ledger_entry.dart';
import '../state/finance_controller.dart';
import '../state/receipt_opener.dart';
import 'finance_helpers.dart';

/// Detalhes de um lançamento: valor, categoria, data, comprovante, situação
/// na prestação de contas e as ações (ocultar/exibir, nome público, editar,
/// excluir). Acompanha o controlador em tempo real.
class LedgerDialog extends StatelessWidget {
  const LedgerDialog({
    super.key,
    required this.controller,
    required this.entryId,
    required this.onEdit,
  });

  final FinanceController controller;
  final String entryId;

  /// Abre o formulário de edição do lançamento.
  final ValueChanged<LedgerEntry> onEdit;

  Future<void> _openReceipt(BuildContext context, LedgerEntry entry) async {
    final opener = context.read<ReceiptOpener>();
    final receipt = await controller.loadReceipt(entry.id);
    if (receipt != null) await opener.open(receipt);
  }

  Future<void> _delete(BuildContext context, LedgerEntry entry) async {
    final confirmed = await showPaConfirmDialog<bool>(
      context,
      title: 'Excluir "${entry.description}"?',
      message: entry.fromDonation
          ? 'Esta receita veio de uma doação confirmada. Excluí-la desfaz a '
                'confirmação: a doação volta a Pendente. Não dá para desfazer.'
          : 'O lançamento some da lista, dos cartões e da prestação de '
                'contas, e não dá para desfazer.',
      actions: const [
        PaDialogAction(
          value: true,
          label: 'Excluir lançamento',
          variant: PaButtonVariant.danger,
        ),
        PaDialogAction(value: false, label: 'Cancelar'),
      ],
    );
    if (confirmed != true) return;
    await controller.remove(entry);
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
            final entry = controller.byId(entryId);
            if (entry == null) {
              return const Padding(
                padding: EdgeInsets.all(PaSpace.xl),
                child: Text('Este lançamento não existe mais.'),
              );
            }
            final working = controller.isWorking(entry.id);
            final showNameButton =
                entry.fromDonation && entry.donorName != null;
            final disclosed = entry.donorShowName == true;
            return SingleChildScrollView(
              padding: const EdgeInsets.all(PaSpace.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: LedgerTypeBadge(type: entry.type),
                  ),
                  const SizedBox(height: PaSpace.sm),
                  Semantics(
                    header: true,
                    child: Text(
                      entry.description,
                      style: pa.text.headline.copyWith(fontSize: 22),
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
                          LedgerDetailLine(
                            label: 'Valor',
                            value: ledgerAmountText(entry),
                          ),
                          LedgerDetailLine(
                            label: 'Categoria',
                            value: entry.category.label,
                          ),
                          LedgerDetailLine(
                            label: 'Data',
                            value: formatFullDate(entry.date),
                          ),
                          LedgerDetailLine(
                            label: 'Comprovante',
                            value: entry.receiptName,
                            trailing: PaButton(
                              label: 'Abrir',
                              icon: Icons.open_in_new,
                              variant: PaButtonVariant.secondary,
                              dense: true,
                              onPressed: () => _openReceipt(context, entry),
                            ),
                          ),
                          LedgerDetailLine(
                            label: 'Prestação de contas',
                            value: entry.isPublic
                                ? 'Aparece na página pública'
                                : 'Não aparece na página pública',
                          ),
                          if (entry.fromDonation &&
                              entry.donorName != null) ...[
                            LedgerDetailLine(
                              label: 'Doador (só equipe)',
                              value: entry.donorName!,
                            ),
                            LedgerDetailLine(
                              label: 'Nome na página pública',
                              value: disclosed
                                  ? 'Divulgado: ${entry.donorName}'
                                  : 'Anônimo',
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: PaSpace.md),
                  const PaBanner(
                    tone: PaTone.warning,
                    message:
                        'Lançamentos públicos aparecem na página Prestação de '
                        'contas do site.',
                  ),
                  if (controller.actionError != null) ...[
                    const SizedBox(height: PaSpace.md),
                    PaBanner(
                      tone: PaTone.error,
                      message: controller.actionError!,
                    ),
                  ],
                  const SizedBox(height: PaSpace.xl),
                  PaButton(
                    label: entry.isPublic
                        ? 'Ocultar da prestação pública'
                        : 'Exibir na prestação pública',
                    variant: PaButtonVariant.secondary,
                    expanded: true,
                    isLoading: working,
                    loadingLabel: 'Aguarde…',
                    onPressed: () =>
                        controller.setPublic(entry, !entry.isPublic),
                  ),
                  if (showNameButton &&
                      (disclosed || entry.donorAuthorized == true)) ...[
                    const SizedBox(height: PaSpace.sm),
                    PaButton(
                      label: disclosed
                          ? 'Voltar a exibir como anônima'
                          : 'Divulgar o nome do doador',
                      variant: PaButtonVariant.secondary,
                      expanded: true,
                      onPressed: working
                          ? null
                          : () =>
                                controller.setNameDisclosed(entry, !disclosed),
                    ),
                  ],
                  const SizedBox(height: PaSpace.sm),
                  PaButton(
                    label: 'Editar lançamento',
                    variant: PaButtonVariant.secondary,
                    expanded: true,
                    onPressed: working ? null : () => onEdit(entry),
                  ),
                  const SizedBox(height: PaSpace.sm),
                  PaButton(
                    label: 'Ver página pública',
                    variant: PaButtonVariant.secondary,
                    expanded: true,
                    onPressed: () {
                      Navigator.of(context).pop();
                      context.go('/prestacao-de-contas');
                    },
                  ),
                  const SizedBox(height: PaSpace.sm),
                  PaButton(
                    label: 'Excluir lançamento',
                    variant: PaButtonVariant.dangerText,
                    expanded: true,
                    onPressed: working ? null : () => _delete(context, entry),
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
