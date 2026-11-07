import 'package:flutter/material.dart';

import '../../../design_system/design_system.dart';
import '../models/animal.dart';
import 'format.dart';

ImageProvider? _mainImage(Animal animal) {
  final photo = animal.mainPhoto;
  return photo == null ? null : MemoryImage(photo.bytes);
}

String _summaryOrFallback(Animal animal) =>
    animal.summary.isEmpty ? 'Cadastro incompleto' : animal.summary;

/// Linha de animal para a lista em tabela (largura expandida).
class AnimalsTable extends StatelessWidget {
  const AnimalsTable({super.key, required this.animals, required this.onEdit});

  final List<Animal> animals;
  final ValueChanged<Animal> onEdit;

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
                      child: Text('ANIMAL', style: headerStyle),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text('SITUAÇÃO', style: headerStyle),
                    ),
                    Expanded(
                      flex: 3,
                      child: Text('ATUALIZADO', style: headerStyle),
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
            for (final animal in animals)
              _TableRow(animal: animal, onEdit: () => onEdit(animal)),
          ],
        ),
      ),
    );
  }
}

class _TableRow extends StatelessWidget {
  const _TableRow({required this.animal, required this.onEdit});

  final Animal animal;
  final VoidCallback onEdit;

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
                flex: 5,
                child: Row(
                  children: [
                    PaThumbnail(image: _mainImage(animal)),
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
              const Expanded(
                flex: 2,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: PaStatusBadge(label: 'Rascunho'),
                ),
              ),
              Expanded(
                flex: 3,
                child: Text(
                  formatDateTime(animal.updatedAt),
                  style: pa.text.bodySmall,
                ),
              ),
              Expanded(
                flex: 2,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: PaButton(
                    label: 'Editar',
                    icon: Icons.edit_outlined,
                    variant: PaButtonVariant.secondary,
                    onPressed: onEdit,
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

/// Cartão de animal para a lista nas larguras compacta e média.
class AnimalCard extends StatelessWidget {
  const AnimalCard({super.key, required this.animal, required this.onEdit});

  final Animal animal;
  final VoidCallback onEdit;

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
                    image: _mainImage(animal),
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
                            const PaStatusBadge(label: 'Rascunho'),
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
              PaButton(
                label: 'Editar',
                icon: Icons.edit_outlined,
                variant: PaButtonVariant.secondary,
                expanded: true,
                onPressed: onEdit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
