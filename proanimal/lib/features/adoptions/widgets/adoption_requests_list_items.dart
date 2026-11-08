import 'package:flutter/material.dart';

import '../../../design_system/design_system.dart';
import '../../animals/widgets/format.dart';
import '../models/adoption_request.dart';
import '../models/adoption_request_status.dart';

/// Selo do andamento do pedido (texto e ícone, não só cor).
class AdoptionStatusBadge extends StatelessWidget {
  const AdoptionStatusBadge({super.key, required this.status});

  final AdoptionRequestStatus status;

  @override
  Widget build(BuildContext context) => PaStatusBadge(
    label: status.label,
    tone: switch (status) {
      AdoptionRequestStatus.newRequest => PaBadgeTone.accent,
      AdoptionRequestStatus.contacted => PaBadgeTone.info,
      AdoptionRequestStatus.closed => PaBadgeTone.neutral,
    },
    icon: switch (status) {
      AdoptionRequestStatus.newRequest => Icons.mark_email_unread_outlined,
      AdoptionRequestStatus.contacted => Icons.phone_in_talk_outlined,
      AdoptionRequestStatus.closed => Icons.check_circle_outline,
    },
  );
}

/// "Pediu por N animais", quando a mesma pessoa pediu mais de um.
class MultiRequestBadge extends StatelessWidget {
  const MultiRequestBadge({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) => PaStatusBadge(
    label: 'Pediu por $count animais',
    tone: PaBadgeTone.warning,
    icon: Icons.layers_outlined,
  );
}

String animalNameOrFallback(String? name) => name ?? 'Animal não encontrado';

/// Lista em tabela (largura expandida).
class AdoptionRequestsTable extends StatelessWidget {
  const AdoptionRequestsTable({
    super.key,
    required this.requests,
    required this.animalName,
    required this.animalsRequestedBy,
    required this.onOpen,
  });

  final List<AdoptionRequest> requests;
  final String Function(String animalId) animalName;
  final int Function(String email) animalsRequestedBy;
  final ValueChanged<AdoptionRequest> onOpen;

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
                      flex: 3,
                      child: Text('PESSOA', style: headerStyle),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text('ANIMAL', style: headerStyle),
                    ),
                    Expanded(
                      flex: 3,
                      child: Text('CONTATO', style: headerStyle),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text('RECEBIDO', style: headerStyle),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text('ANDAMENTO', style: headerStyle),
                    ),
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
            for (final request in requests)
              _Row(
                request: request,
                animalName: animalName(request.animalId),
                animalsRequested: animalsRequestedBy(request.email),
                onOpen: () => onOpen(request),
              ),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.request,
    required this.animalName,
    required this.animalsRequested,
    required this.onOpen,
  });

  final AdoptionRequest request;
  final String animalName;
  final int animalsRequested;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    return Semantics(
      container: true,
      label: 'Pedido de ${request.name} para $animalName',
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
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      request.name,
                      overflow: TextOverflow.ellipsis,
                      style: pa.text.subtitle,
                    ),
                    if (animalsRequested > 1) ...[
                      const SizedBox(height: PaSpace.xs),
                      MultiRequestBadge(count: animalsRequested),
                    ],
                  ],
                ),
              ),
              Expanded(flex: 2, child: Text(animalName, style: pa.text.body)),
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      request.phone,
                      overflow: TextOverflow.ellipsis,
                      style: pa.text.bodySmall,
                    ),
                    Text(
                      request.email,
                      overflow: TextOverflow.ellipsis,
                      style: pa.text.bodySmall,
                    ),
                  ],
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  formatDateTime(request.createdAt),
                  style: pa.text.bodySmall,
                ),
              ),
              Expanded(
                flex: 2,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: AdoptionStatusBadge(status: request.status),
                ),
              ),
              Expanded(
                flex: 2,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: PaButton(
                    label: 'Ver pedido',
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

/// Cartão do pedido para as larguras compacta e média.
class AdoptionRequestCard extends StatelessWidget {
  const AdoptionRequestCard({
    super.key,
    required this.request,
    required this.animalName,
    required this.animalsRequested,
    required this.onOpen,
  });

  final AdoptionRequest request;
  final String animalName;
  final int animalsRequested;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    return Semantics(
      container: true,
      label: 'Pedido de ${request.name} para $animalName',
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
              Text(
                request.name,
                style: pa.text.subtitle.copyWith(fontSize: 18),
              ),
              Text('Quer adotar $animalName', style: pa.text.bodySmall),
              const SizedBox(height: PaSpace.sm),
              Wrap(
                spacing: PaSpace.sm,
                runSpacing: PaSpace.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  AdoptionStatusBadge(status: request.status),
                  if (animalsRequested > 1)
                    MultiRequestBadge(count: animalsRequested),
                  Text(
                    'Recebido ${formatDateTime(request.createdAt)}',
                    style: pa.text.caption,
                  ),
                ],
              ),
              const SizedBox(height: PaSpace.sm),
              Text(request.phone, style: pa.text.bodySmall),
              Text(request.email, style: pa.text.bodySmall),
              const SizedBox(height: PaSpace.md),
              PaButton(
                label: 'Ver pedido',
                variant: PaButtonVariant.secondary,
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
