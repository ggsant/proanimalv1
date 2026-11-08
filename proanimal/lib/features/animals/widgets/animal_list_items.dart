import 'package:flutter/material.dart';

import '../../../design_system/design_system.dart';
import '../models/animal.dart';
import '../models/animal_enums.dart';
import 'format.dart';

ImageProvider? _photoOf(Animal animal) =>
    animal.photo == null ? null : MemoryImage(animal.photo!.bytes);

String _summaryOrFallback(Animal animal) =>
    animal.summary.isEmpty ? 'Cadastro incompleto' : animal.summary;

/// Selo de situação (Rascunho ou Publicado), com texto e ícone.
class AnimalStatusBadge extends StatelessWidget {
  const AnimalStatusBadge({super.key, required this.animal});

  final Animal animal;

  @override
  Widget build(BuildContext context) => PaStatusBadge(
    label: animal.status.label,
    tone: animal.isPublished ? PaBadgeTone.success : PaBadgeTone.neutral,
    icon: animal.isPublished ? Icons.public : Icons.edit_note,
  );
}

/// Ações de uma linha da lista: editar e publicar/retirar a publicação.
class AnimalRowActions extends StatelessWidget {
  const AnimalRowActions({
    super.key,
    required this.animal,
    required this.working,
    required this.onEdit,
    required this.onPublish,
    required this.onUnpublish,
    this.expanded = false,
  });

  final Animal animal;
  final bool working;
  final VoidCallback onEdit;
  final VoidCallback onPublish;
  final VoidCallback onUnpublish;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final edit = PaButton(
      label: 'Editar',
      icon: Icons.edit_outlined,
      variant: PaButtonVariant.secondary,
      dense: !expanded,
      expanded: expanded,
      onPressed: onEdit,
    );
    final toggle = animal.isPublished
        ? PaButton(
            label: 'Retirar publicação',
            variant: PaButtonVariant.secondary,
            dense: !expanded,
            expanded: expanded,
            isLoading: working,
            loadingLabel: 'Retirando…',
            onPressed: onUnpublish,
          )
        : PaButton(
            label: 'Publicar',
            icon: Icons.public,
            dense: !expanded,
            expanded: expanded,
            isLoading: working,
            loadingLabel: 'Publicando…',
            onPressed: onPublish,
          );
    if (expanded) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(children: [Expanded(child: edit)]),
          const SizedBox(height: PaSpace.sm),
          toggle,
        ],
      );
    }
    return Wrap(
      spacing: PaSpace.sm,
      runSpacing: PaSpace.sm,
      alignment: WrapAlignment.end,
      children: [edit, toggle],
    );
  }
}

/// Lista em tabela (largura expandida).
class AnimalsTable extends StatelessWidget {
  const AnimalsTable({
    super.key,
    required this.animals,
    required this.isWorking,
    required this.onEdit,
    required this.onPublish,
    required this.onUnpublish,
  });

  final List<Animal> animals;
  final bool Function(String id) isWorking;
  final ValueChanged<Animal> onEdit;
  final ValueChanged<Animal> onPublish;
  final ValueChanged<Animal> onUnpublish;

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
                      child: Text('ANIMAL', style: headerStyle),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text('SITUAÇÃO', style: headerStyle),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text('ATUALIZADO', style: headerStyle),
                    ),
                    Expanded(
                      flex: 4,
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
            for (final animal in animals)
              _TableRow(
                animal: animal,
                working: isWorking(animal.id),
                onEdit: () => onEdit(animal),
                onPublish: () => onPublish(animal),
                onUnpublish: () => onUnpublish(animal),
              ),
          ],
        ),
      ),
    );
  }
}

class _TableRow extends StatelessWidget {
  const _TableRow({
    required this.animal,
    required this.working,
    required this.onEdit,
    required this.onPublish,
    required this.onUnpublish,
  });

  final Animal animal;
  final bool working;
  final VoidCallback onEdit;
  final VoidCallback onPublish;
  final VoidCallback onUnpublish;

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    return Semantics(
      container: true,
      label: 'Animal ${animal.name}',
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
                    PaThumbnail(image: _photoOf(animal)),
                    const SizedBox(width: PaSpace.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            animal.name,
                            overflow: TextOverflow.ellipsis,
                            style: pa.text.subtitle,
                          ),
                          Text(
                            _summaryOrFallback(animal),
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
                  child: AnimalStatusBadge(animal: animal),
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  formatDateTime(animal.updatedAt),
                  style: pa.text.bodySmall,
                ),
              ),
              Expanded(
                flex: 4,
                child: AnimalRowActions(
                  animal: animal,
                  working: working,
                  onEdit: onEdit,
                  onPublish: onPublish,
                  onUnpublish: onUnpublish,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Cartão de animal para a lista nas larguras compacta e média.
class AnimalCard extends StatelessWidget {
  const AnimalCard({
    super.key,
    required this.animal,
    required this.working,
    required this.onEdit,
    required this.onPublish,
    required this.onUnpublish,
  });

  final Animal animal;
  final bool working;
  final VoidCallback onEdit;
  final VoidCallback onPublish;
  final VoidCallback onUnpublish;

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    return Semantics(
      container: true,
      label: 'Animal ${animal.name}',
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
                  PaThumbnail(
                    image: _photoOf(animal),
                    size: PaSizes.thumbMedium,
                  ),
                  const SizedBox(width: PaSpace.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          animal.name,
                          style: pa.text.subtitle.copyWith(fontSize: 18),
                        ),
                        Text(
                          _summaryOrFallback(animal),
                          style: pa.text.bodySmall,
                        ),
                        const SizedBox(height: PaSpace.sm - 2),
                        Wrap(
                          spacing: PaSpace.sm,
                          runSpacing: PaSpace.xs,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            AnimalStatusBadge(animal: animal),
                            Text(
                              'Atualizado ${formatDateTime(animal.updatedAt)}',
                              style: pa.text.caption,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: PaSpace.md),
              AnimalRowActions(
                animal: animal,
                working: working,
                expanded: true,
                onEdit: onEdit,
                onPublish: onPublish,
                onUnpublish: onUnpublish,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Cartão de animal da home pública: foto 4:5, nome, resumo e disponibilidade;
/// selo "Novo" por 30 dias. Com [onPressed], o card inteiro é um único
/// controle (mouse, toque e teclado) que abre a página do animal.
class AnimalCatalogCard extends StatelessWidget {
  const AnimalCatalogCard({
    super.key,
    required this.animal,
    this.now,
    this.onPressed,
  });

  final Animal animal;

  /// Abre o animal. Sem ele, o card é só informativo.
  final VoidCallback? onPressed;

  /// Horário usado para decidir o selo "Novo" (padrão: agora).
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    final isNew = animal.isNewAt(now ?? DateTime.now());
    final availability = animal.availability;
    final tone = switch (availability) {
      AnimalAvailability.available => PaBadgeTone.success,
      AnimalAvailability.underEvaluation => PaBadgeTone.warning,
      AnimalAvailability.reserved => PaBadgeTone.brand,
      null => PaBadgeTone.neutral,
    };
    final label =
        '${animal.name}. ${animal.cardSummary}. ${availability?.label ?? ''}'
        '${isNew ? '. Novo' : ''}';
    final card = ExcludeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: pa.colors.surface,
          borderRadius: PaRadii.lgAll,
          border: Border.all(color: pa.colors.line),
        ),
        child: ClipRRect(
          borderRadius: PaRadii.lgAll,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AspectRatio(
                aspectRatio: 4 / 5,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (animal.photo == null)
                      const ColoredBox(color: PaColors.placeholder)
                    else
                      Image.memory(
                        animal.photo!.bytes,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stack) =>
                            const ColoredBox(color: PaColors.placeholder),
                      ),
                    if (isNew)
                      const Positioned(
                        left: PaSpace.md - 2,
                        top: PaSpace.md - 2,
                        child: PaStatusBadge(
                          label: 'Novo',
                          tone: PaBadgeTone.accent,
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(PaSpace.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      animal.name,
                      style: pa.text.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: PaSpace.xs),
                    Text(animal.cardSummary, style: pa.text.bodySmall),
                    if (availability != null) ...[
                      const SizedBox(height: PaSpace.sm),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: PaStatusBadge(
                          label: availability.label,
                          tone: tone,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (onPressed == null) {
      return Semantics(container: true, label: label, child: card);
    }
    return PaTappable(
      onPressed: onPressed,
      semanticLabel: label,
      borderRadius: PaRadii.lgAll,
      minSize: Size.zero,
      child: card,
    );
  }
}
