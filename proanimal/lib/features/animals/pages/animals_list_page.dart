import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../design_system/design_system.dart';
import '../../../shared/load_state.dart';
import '../models/animal.dart';
import '../state/animals_controller.dart';
import '../widgets/animal_list_items.dart';

enum _MissingChoice { edit, close }

/// Lista de animais da gestão, lida do Firestore em tempo real, com a situação
/// de cada um e as ações Editar, Publicar e Retirar publicação.
class AnimalsListPage extends StatelessWidget {
  const AnimalsListPage({super.key});

  Future<void> _publish(
    BuildContext context,
    AnimalsController c,
    Animal animal,
  ) async {
    final missing = animal.missingForPublish;
    if (missing.isNotEmpty) {
      final choice = await showPaConfirmDialog<_MissingChoice>(
        context,
        title: 'Faltam informações para publicar',
        message:
            'Para publicar ${animal.name}, preencha: '
            '${missing.map((f) => f.label).join(', ')}.',
        actions: const [
          PaDialogAction(
            value: _MissingChoice.edit,
            label: 'Editar animal',
            variant: PaButtonVariant.primary,
          ),
          PaDialogAction(value: _MissingChoice.close, label: 'Fechar'),
        ],
      );
      if (choice == _MissingChoice.edit && context.mounted) {
        context.go('/admin/animais/${animal.id}/editar');
      }
      return;
    }

    final confirmed = await showPaConfirmDialog<bool>(
      context,
      title: 'Publicar ${animal.name}?',
      message:
          'O animal passa a aparecer na home do site para qualquer visitante. '
          'As observações internas continuam privadas.',
      actions: const [
        PaDialogAction(
          value: true,
          label: 'Publicar',
          variant: PaButtonVariant.primary,
        ),
        PaDialogAction(value: false, label: 'Cancelar'),
      ],
    );
    if (confirmed != true || !context.mounted) return;
    await c.publish(animal);
    if (!context.mounted) return;
    if (c.actionError != null) {
      showPaSnackBar(context, c.actionError!, tone: PaTone.error);
    } else {
      showPaSnackBar(
        context,
        '${animal.name} foi publicado e já aparece na home.',
      );
    }
  }

  Future<void> _unpublish(
    BuildContext context,
    AnimalsController c,
    Animal animal,
  ) async {
    final confirmed = await showPaConfirmDialog<bool>(
      context,
      title: 'Retirar ${animal.name} da home?',
      message:
          'O animal volta a ser rascunho e deixa de aparecer na home. Os dados '
          'ficam guardados e você pode publicar de novo quando quiser.',
      actions: const [
        PaDialogAction(
          value: true,
          label: 'Retirar publicação',
          variant: PaButtonVariant.danger,
        ),
        PaDialogAction(value: false, label: 'Cancelar'),
      ],
    );
    if (confirmed != true || !context.mounted) return;
    await c.unpublish(animal);
    if (!context.mounted) return;
    if (c.actionError != null) {
      showPaSnackBar(context, c.actionError!, tone: PaTone.error);
    } else {
      showPaSnackBar(
        context,
        '${animal.name} saiu da home e voltou a rascunho.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AnimalsController>();
    final size = context.windowSize;

    void create() => context.go('/admin/animais/novo');
    void edit(Animal a) => context.go('/admin/animais/${a.id}/editar');

    final state = controller.state;
    final animals = switch (state) {
      LoadStateData<List<Animal>>(:final value) => value,
      _ => const <Animal>[],
    };

    return PaPage(
      title: 'Animais',
      subtitle:
          'Cadastre, edite e publique os animais. Quem está publicado aparece '
          'na home do site.',
      actions: [
        if (animals.isNotEmpty)
          PaButton(
            label: 'Cadastrar animal',
            icon: Icons.add,
            onPressed: create,
          ),
      ],
      child: switch (state) {
        LoadStateLoading<List<Animal>>() => const _LoadingList(),
        LoadStateError<List<Animal>>() => PaEmptyState(
          icon: Icons.cloud_off_outlined,
          title: 'Não foi possível carregar os animais',
          message:
              'Verifique a conexão e tente de novo. Se o problema continuar, '
              'confira se sua conta está na lista de administradores.',
          action: PaButton(
            label: 'Tentar novamente',
            icon: Icons.refresh,
            onPressed: controller.start,
          ),
        ),
        LoadStateData<List<Animal>>() when animals.isEmpty => PaEmptyState(
          icon: Icons.pets_outlined,
          title: 'Nenhum animal cadastrado',
          message:
              'Comece cadastrando o primeiro animal. Só o nome é obrigatório '
              'para salvar como rascunho; para publicar, preencha todos os campos.',
          action: PaButton(
            label: 'Cadastrar animal',
            icon: Icons.add,
            onPressed: create,
          ),
        ),
        LoadStateData<List<Animal>>() =>
          size == PaWindowSize.expanded
              ? AnimalsTable(
                  animals: animals,
                  isWorking: controller.isWorking,
                  onEdit: edit,
                  onPublish: (a) => _publish(context, controller, a),
                  onUnpublish: (a) => _unpublish(context, controller, a),
                )
              : Column(
                  children: [
                    for (final animal in animals)
                      Padding(
                        padding: const EdgeInsets.only(bottom: PaSpace.md),
                        child: AnimalCard(
                          animal: animal,
                          working: controller.isWorking(animal.id),
                          onEdit: () => edit(animal),
                          onPublish: () =>
                              _publish(context, controller, animal),
                          onUnpublish: () =>
                              _unpublish(context, controller, animal),
                        ),
                      ),
                  ],
                ),
      },
    );
  }
}

class _LoadingList extends StatelessWidget {
  const _LoadingList();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Carregando animais',
      liveRegion: true,
      child: Column(
        children: [
          for (var i = 0; i < 3; i++)
            const Padding(
              padding: EdgeInsets.only(bottom: PaSpace.md),
              child: PaSkeleton(height: 76, radius: PaRadii.md + 2),
            ),
        ],
      ),
    );
  }
}
