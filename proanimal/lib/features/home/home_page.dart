import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../design_system/design_system.dart';
import '../../shared/load_state.dart';
import '../animals/models/animal.dart';
import '../animals/state/published_animals_controller.dart';
import '../animals/widgets/animal_list_items.dart';

/// Página inicial pública: apresentação e os animais publicados, em cards.
///
/// Os textos de apresentação são **provisórios** (copiados do protótipo) e
/// precisam de validação da ONG.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  static const String title = 'Animais que esperam por um lar';
  static const String intro =
      'O Grupo ProAnimal resgata e cuida de cães e gatos em São Carlos. '
      'Conheça quem está disponível para adoção.';

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    final compact = context.windowSize == PaWindowSize.compact;
    final controller = context.watch<PublishedAnimalsController>();
    return Scaffold(
      body: Column(
        children: [
          PaPublicHeader(
            onBrandPressed: () => context.go('/'),
            actions: [
              PaButton(
                label: 'Administração',
                variant: PaButtonVariant.secondary,
                dense: compact,
                onPressed: () => context.go('/admin'),
              ),
            ],
          ),
          Expanded(
            child: SingleChildScrollView(
              child: PaContentContainer(
                maxWidth: PaBreakpoints.publicContentMaxWidth,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 640),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Semantics(
                            header: true,
                            child: Text(
                              title,
                              style: compact
                                  ? pa.text.displaySmall
                                  : pa.text.displayLarge,
                            ),
                          ),
                          const SizedBox(height: PaSpace.sm),
                          Text(
                            intro,
                            style: pa.text.bodyLarge.copyWith(
                              color: pa.colors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: PaSpace.xl),
                    _Catalog(controller: controller),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Catalog extends StatelessWidget {
  const _Catalog({required this.controller});

  final PublishedAnimalsController controller;

  @override
  Widget build(BuildContext context) {
    return switch (controller.state) {
      LoadStateLoading<List<Animal>>() => Semantics(
        label: 'Carregando animais',
        liveRegion: true,
        child: PaCardGrid(
          children: [for (var i = 0; i < 4; i++) const _CardSkeleton()],
        ),
      ),
      LoadStateError<List<Animal>>() => PaEmptyState(
        icon: Icons.cloud_off_outlined,
        title: 'Não foi possível carregar os animais',
        message: 'Verifique a conexão e tente de novo.',
        action: PaButton(
          label: 'Tentar novamente',
          icon: Icons.refresh,
          onPressed: controller.start,
        ),
      ),
      LoadStateData<List<Animal>>(:final value) when value.isEmpty =>
        const PaEmptyState(
          icon: Icons.pets_outlined,
          title: 'Nenhum animal no catálogo agora',
          message:
              'Todos os animais encontraram um lar ou estão em atendimento. '
              'Volte em breve.',
        ),
      LoadStateData<List<Animal>>(:final value) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            liveRegion: true,
            child: Text(
              '${value.length} ${value.length == 1 ? 'animal' : 'animais'}',
              style: context.pa.text.bodySmall,
            ),
          ),
          const SizedBox(height: PaSpace.md),
          PaCardGrid(
            children: [
              for (final animal in value) AnimalCatalogCard(animal: animal),
            ],
          ),
        ],
      ),
    };
  }
}

class _CardSkeleton extends StatelessWidget {
  const _CardSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PaSkeleton(aspectRatio: 4 / 5, radius: PaRadii.lg),
        SizedBox(height: PaSpace.md),
        PaSkeleton(height: 18, radius: PaRadii.sm),
        SizedBox(height: PaSpace.sm),
        PaSkeleton(height: 14, radius: PaRadii.sm),
      ],
    );
  }
}
