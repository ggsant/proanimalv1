import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../design_system/design_system.dart';
import '../../../shared/load_state.dart';
import '../../home/public_page_scaffold.dart';
import '../models/animal.dart';
import '../state/published_animal_controller.dart';
import '../widgets/animal_detail_view.dart';

/// Página pública de um animal (`/animais/:id`). Inexistente, rascunho e
/// retirado mostram a mesma mensagem.
class AnimalDetailPage extends StatelessWidget {
  const AnimalDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<PublishedAnimalController>();
    return PublicPageScaffold(
      child: PaContentContainer(
        maxWidth: PaBreakpoints.publicContentMaxWidth,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: PaButton(
                label: 'Animais',
                icon: Icons.arrow_back,
                variant: PaButtonVariant.tertiary,
                onPressed: () => context.go('/'),
              ),
            ),
            const SizedBox(height: PaSpace.md),
            switch (controller.state) {
              LoadStateLoading<Animal?>() => Semantics(
                label: 'Carregando animal',
                liveRegion: true,
                child: const PaSkeleton(aspectRatio: 4 / 3, radius: PaRadii.lg),
              ),
              LoadStateError<Animal?>() => PaEmptyState(
                icon: Icons.cloud_off_outlined,
                title: 'Não foi possível carregar o animal',
                message: 'Verifique a conexão e tente de novo.',
                action: PaButton(
                  label: 'Tentar novamente',
                  icon: Icons.refresh,
                  onPressed: controller.start,
                ),
              ),
              LoadStateData<Animal?>(:final value) when value == null =>
                PaEmptyState(
                  icon: Icons.pets_outlined,
                  title: 'Animal não encontrado',
                  message:
                      'Este animal não está mais disponível no catálogo ou o '
                      'endereço está incorreto.',
                  action: PaButton(
                    label: 'Ver animais',
                    onPressed: () => context.go('/'),
                  ),
                ),
              LoadStateData<Animal?>(:final value) => AnimalDetailView(
                animal: value!,
              ),
            },
          ],
        ),
      ),
    );
  }
}
