import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../design_system/design_system.dart';
import '../state/animals_controller.dart';
import '../widgets/animal_list_items.dart';

/// Lista de animais da gestão (somente os da sessão atual).
class AnimalsListPage extends StatelessWidget {
  const AnimalsListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final animals = context.watch<AnimalsController>().animals;
    final size = context.windowSize;

    void create() => context.go('/admin/animais/novo');
    void edit(animal) => context.go('/admin/animais/${animal.id}/editar');

    return PaPage(
      title: 'Animais',
      subtitle:
          'Cadastre e edite os animais. Nesta etapa, os registros ficam só '
          'nesta sessão do navegador.',
      actions: [
        if (animals.isNotEmpty)
          PaButton(
            label: 'Cadastrar animal',
            icon: Icons.add,
            onPressed: create,
          ),
      ],
      child: animals.isEmpty
          ? PaEmptyState(
              icon: Icons.pets_outlined,
              title: 'Nenhum animal cadastrado',
              message:
                  'Comece cadastrando o primeiro animal. Só o nome é '
                  'obrigatório para salvar como rascunho; o resto pode ser '
                  'preenchido depois.',
              action: PaButton(
                label: 'Cadastrar animal',
                icon: Icons.add,
                onPressed: create,
              ),
            )
          : size == PaWindowSize.expanded
          ? AnimalsTable(animals: animals, onEdit: edit)
          : Column(
              children: [
                for (final animal in animals)
                  Padding(
                    padding: const EdgeInsets.only(bottom: PaSpace.md),
                    child: AnimalCard(
                      animal: animal,
                      onEdit: () => edit(animal),
                    ),
                  ),
              ],
            ),
    );
  }
}
