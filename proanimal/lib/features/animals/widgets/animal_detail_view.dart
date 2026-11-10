import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../design_system/design_system.dart';
import '../../../shared/app_clock.dart';
import '../../adoptions/data/adoption_repository.dart';
import '../../adoptions/state/adoption_form_controller.dart';
import '../../adoptions/widgets/adoption_form.dart';
import '../models/animal.dart';
import '../models/animal_enums.dart';

/// Conteúdo da página de um animal publicado: foto, dados, situação, história,
/// cuidados e a chamada para adoção (só quando está Disponível). Nunca mostra
/// as observações internas.
class AnimalDetailView extends StatefulWidget {
  const AnimalDetailView({super.key, required this.animal});

  final Animal animal;

  @override
  State<AnimalDetailView> createState() => _AnimalDetailViewState();
}

class _AnimalDetailViewState extends State<AnimalDetailView> {
  AdoptionFormController? _form;

  @override
  void dispose() {
    _form?.dispose();
    super.dispose();
  }

  void _openForm() {
    setState(() {
      _form ??= AdoptionFormController(
        context.read<AdoptionRepository>(),
        animalId: widget.animal.id,
        clock: context.read<AppClock>(),
      );
    });
  }

  String? _ageText(Animal a) {
    final years = a.ageYears;
    final group = a.ageGroup?.label;
    final yearsText = years == null
        ? null
        : '$years ${years == 1 ? 'ano' : 'anos'}';
    if (group != null && yearsText != null) return '$group · $yearsText';
    return group ?? yearsText;
  }

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    final animal = widget.animal;
    final wide = context.windowSize != PaWindowSize.compact;
    final isNew = animal.isNewAt(context.read<AppClock>().now());

    final photo = AspectRatio(
      aspectRatio: 4 / 5,
      child: ClipRRect(
        borderRadius: PaRadii.lgAll,
        child: animal.photo == null
            ? const ColoredBox(color: PaColors.placeholder)
            : Semantics(
                image: true,
                label: 'Foto de ${animal.name}',
                child: Image.memory(
                  animal.photo!.bytes,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stack) =>
                      const ColoredBox(color: PaColors.placeholder),
                ),
              ),
      ),
    );

    final facts = <(String, String?)>[
      ('Espécie', animal.species?.label),
      ('Sexo', animal.sex?.label),
      ('Porte', animal.size?.label),
      ('Idade', _ageText(animal)),
      ('Raça', animal.breed.isEmpty ? null : animal.breed),
      (
        'Localização',
        animal.publicLocation.isEmpty ? null : animal.publicLocation,
      ),
    ].where((f) => f.$2 != null).toList();

    final info = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: PaSpace.sm,
          runSpacing: PaSpace.sm,
          children: [
            if (isNew)
              const PaStatusBadge(label: 'Novo', tone: PaBadgeTone.accent),
            if (animal.availability != null)
              PaStatusBadge(
                label: animal.availability!.label,
                tone: switch (animal.availability!) {
                  AnimalAvailability.available => PaBadgeTone.success,
                  AnimalAvailability.underEvaluation => PaBadgeTone.warning,
                  AnimalAvailability.reserved => PaBadgeTone.brand,
                },
              ),
          ],
        ),
        const SizedBox(height: PaSpace.md),
        Semantics(
          header: true,
          child: Text(animal.name, style: pa.text.displayLarge),
        ),
        const SizedBox(height: PaSpace.lg),
        Wrap(
          spacing: PaSpace.xl,
          runSpacing: PaSpace.md,
          children: [
            for (final (label, value) in facts)
              Semantics(
                container: true,
                label: '$label: $value',
                child: ExcludeSemantics(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label.toUpperCase(), style: pa.text.caption),
                      const SizedBox(height: 2),
                      Text(value!, style: pa.text.subtitle),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (wide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 4, child: photo),
              const SizedBox(width: PaSpace.xxl),
              Expanded(flex: 6, child: info),
            ],
          )
        else ...[
          photo,
          const SizedBox(height: PaSpace.lg),
          info,
        ],
        const SizedBox(height: PaSpace.xl),
        if (animal.description.isNotEmpty)
          _TextSection(
            title: 'A história de ${animal.name}',
            text: animal.description,
          ),
        if (animal.care.isNotEmpty)
          _TextSection(title: 'Cuidados', text: animal.care),
        const SizedBox(height: PaSpace.md),
        _AdoptionArea(animal: animal, form: _form, onOpenForm: _openForm),
      ],
    );
  }
}

class _TextSection extends StatelessWidget {
  const _TextSection({required this.title, required this.text});

  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    return Padding(
      padding: const EdgeInsets.only(bottom: PaSpace.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(header: true, child: Text(title, style: pa.text.headline)),
          const SizedBox(height: PaSpace.sm),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Text(text, style: pa.text.bodyLarge),
          ),
        ],
      ),
    );
  }
}

class _AdoptionArea extends StatelessWidget {
  const _AdoptionArea({
    required this.animal,
    required this.form,
    required this.onOpenForm,
  });

  final Animal animal;
  final AdoptionFormController? form;
  final VoidCallback onOpenForm;

  @override
  Widget build(BuildContext context) {
    switch (animal.availability) {
      case AnimalAvailability.available:
        final controller = form;
        if (controller != null) {
          return ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: AdoptionForm(
              controller: controller,
              animalName: animal.name,
            ),
          );
        }
        return Align(
          alignment: Alignment.centerLeft,
          child: PaButton(
            label: 'Quero adotar',
            icon: Icons.favorite_border,
            onPressed: onOpenForm,
          ),
        );
      case AnimalAvailability.underEvaluation:
        return PaBanner(
          tone: PaTone.warning,
          title: 'Pedidos em avaliação.',
          message:
              '${animal.name} está com pedidos de adoção em avaliação e, por '
              'enquanto, não estamos recebendo novos pedidos.',
        );
      case AnimalAvailability.reserved:
        return PaBanner(
          tone: PaTone.info,
          title: 'Animal reservado.',
          message:
              '${animal.name} está reservado para uma família. Veja outros '
              'animais que esperam por um lar.',
        );
      case null:
        return const SizedBox.shrink();
    }
  }
}
