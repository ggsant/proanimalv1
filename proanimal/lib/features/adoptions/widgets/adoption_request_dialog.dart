import 'package:flutter/material.dart';

import '../../../design_system/design_system.dart';
import '../../animals/widgets/format.dart';
import '../models/adoption_request.dart';
import '../models/adoption_request_status.dart';
import '../state/adoption_requests_controller.dart';
import 'adoption_request_list_helpers.dart';
import 'adoption_requests_list_items.dart';

/// Resultado do diálogo de um pedido.
enum AdoptionDialogResult { openAnimal }

/// Detalhe de um pedido: dados de contato, resposta completa, andamento,
/// outros pedidos da mesma pessoa e exclusão. Acompanha o controlador em
/// tempo real (a mudança de andamento aparece na hora).
class AdoptionRequestDialog extends StatelessWidget {
  const AdoptionRequestDialog({
    super.key,
    required this.controller,
    required this.requestId,
    required this.animalName,
  });

  final AdoptionRequestsController controller;
  final String requestId;
  final String Function(String animalId) animalName;

  Future<void> _delete(BuildContext context, AdoptionRequest request) async {
    final confirmed = await showPaConfirmDialog<bool>(
      context,
      title: 'Apagar o pedido de ${request.name}?',
      message:
          'O pedido some da lista e não dá para desfazer. Apagar não libera '
          'novos pedidos desse e-mail além do limite de 3 animais.',
      actions: const [
        PaDialogAction(
          value: true,
          label: 'Apagar pedido',
          variant: PaButtonVariant.danger,
        ),
        PaDialogAction(value: false, label: 'Cancelar'),
      ],
    );
    if (confirmed != true) return;
    await controller.remove(request);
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
        constraints: const BoxConstraints(maxWidth: 560),
        child: ListenableBuilder(
          listenable: controller,
          builder: (context, _) {
            AdoptionRequest? request;
            for (final r in controller.requests) {
              if (r.id == requestId) request = r;
            }
            if (request == null) {
              return const Padding(
                padding: EdgeInsets.all(PaSpace.xl),
                child: Text('Este pedido não existe mais.'),
              );
            }
            final others = controller.othersFrom(request);
            final working = controller.isWorking(request.id);
            return SingleChildScrollView(
              padding: const EdgeInsets.all(PaSpace.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      'Pedido de ${request.name}',
                      style: pa.text.headline.copyWith(fontSize: 22),
                    ),
                  ),
                  const SizedBox(height: PaSpace.sm),
                  Wrap(
                    spacing: PaSpace.sm,
                    runSpacing: PaSpace.xs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      AdoptionStatusBadge(status: request.status),
                      if (others.isNotEmpty)
                        MultiRequestBadge(count: others.length + 1),
                      Text(
                        'Recebido ${formatDateTime(request.createdAt)}',
                        style: pa.text.caption,
                      ),
                    ],
                  ),
                  const SizedBox(height: PaSpace.lg),
                  DetailLine(
                    label: 'Animal',
                    value: animalName(request.animalId),
                  ),
                  DetailLine(label: 'Telefone', value: request.phone),
                  DetailLine(label: 'E-mail', value: request.email),
                  const SizedBox(height: PaSpace.sm),
                  Text(
                    'O que fez a pessoa querer adotar e como imagina a vida com o animal',
                    style: pa.text.labelSmall,
                  ),
                  const SizedBox(height: PaSpace.xs),
                  SelectableText(request.message, style: pa.text.bodyLarge),
                  const SizedBox(height: PaSpace.lg),
                  PaChoiceField<AdoptionRequestStatus>(
                    label: 'Andamento',
                    allowClear: false,
                    options: [
                      for (final s in AdoptionRequestStatus.values)
                        PaChoiceOption(value: s, label: s.label),
                    ],
                    value: request.status,
                    onChanged: (status) {
                      if (status != null && !working) {
                        controller.setStatus(request!, status);
                      }
                    },
                  ),
                  if (controller.actionError != null) ...[
                    const SizedBox(height: PaSpace.md),
                    PaBanner(
                      tone: PaTone.error,
                      message: controller.actionError!,
                    ),
                  ],
                  if (others.isNotEmpty) ...[
                    const SizedBox(height: PaSpace.lg),
                    Semantics(
                      header: true,
                      child: Text(
                        'Outros pedidos desta pessoa',
                        style: pa.text.subtitle,
                      ),
                    ),
                    const SizedBox(height: PaSpace.sm),
                    for (final other in others)
                      Padding(
                        padding: const EdgeInsets.only(bottom: PaSpace.xs),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${animalName(other.animalId)} · '
                                '${formatDateTime(other.createdAt)}',
                                style: pa.text.body,
                              ),
                            ),
                            AdoptionStatusBadge(status: other.status),
                          ],
                        ),
                      ),
                  ],
                  const SizedBox(height: PaSpace.xl),
                  PaButton(
                    label: 'Ver animal na gestão',
                    icon: Icons.pets_outlined,
                    variant: PaButtonVariant.secondary,
                    expanded: true,
                    onPressed: () =>
                        Navigator.of(context)
                            .pop(AdoptionDialogResult.openAnimal),
                  ),
                  const SizedBox(height: PaSpace.sm),
                  PaButton(
                    label: 'Apagar pedido',
                    variant: PaButtonVariant.dangerText,
                    expanded: true,
                    isLoading: working,
                    loadingLabel: 'Aguarde…',
                    onPressed: () => _delete(context, request!),
                  ),
                  const SizedBox(height: PaSpace.sm),
                  PaButton(
                    label: 'Fechar',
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
