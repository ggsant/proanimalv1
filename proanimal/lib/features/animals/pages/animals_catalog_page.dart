import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../design_system/design_system.dart';
import '../../../shared/load_state.dart';
import '../../home/public_page_scaffold.dart';
import '../models/animal.dart';
import '../models/animal_enums.dart';
import '../state/published_animals_controller.dart';
import '../widgets/animal_list_items.dart';

/// Catálogo público (`/animais`): apresentação, busca, filtros e os animais
/// publicados, em cards que abrem a página do animal.
///
/// Os textos de apresentação são **provisórios** (copiados do protótipo) e
/// precisam de validação da ONG.
class AnimalsCatalogPage extends StatefulWidget {
  const AnimalsCatalogPage({super.key});

  static const String title = 'Animais que esperam por um lar';
  static const String intro =
      'O Grupo ProAnimal resgata e cuida de cães e gatos em São Carlos. '
      'Conheça quem está disponível para adoção.';

  @override
  State<AnimalsCatalogPage> createState() => _AnimalsCatalogPageState();
}

class _AnimalsCatalogPageState extends State<AnimalsCatalogPage> {
  /// Muda ao limpar tudo: recria o campo de busca (ver `PaSearchField`).
  int _searchEpoch = 0;

  void _clearAll(PublishedAnimalsController controller) {
    setState(() => _searchEpoch++);
    controller.clearFilters();
  }

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    final compact = context.windowSize == PaWindowSize.compact;
    final controller = context.watch<PublishedAnimalsController>();
    final hasAnimals = switch (controller.state) {
      LoadStateData<List<Animal>>(:final value) => value.isNotEmpty,
      _ => false,
    };
    return PublicPageScaffold(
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
                      AnimalsCatalogPage.title,
                      style: compact
                          ? pa.text.displaySmall
                          : pa.text.displayLarge,
                    ),
                  ),
                  const SizedBox(height: PaSpace.sm),
                  Text(
                    AnimalsCatalogPage.intro,
                    style: pa.text.bodyLarge.copyWith(color: pa.colors.muted),
                  ),
                ],
              ),
            ),
            if (hasAnimals) ...[
              const SizedBox(height: PaSpace.xl),
              _SearchAndFilters(
                controller: controller,
                searchEpoch: _searchEpoch,
                onClear: () => _clearAll(controller),
              ),
            ],
            const SizedBox(height: PaSpace.xl),
            _Catalog(
              controller: controller,
              onClear: () => _clearAll(controller),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchAndFilters extends StatelessWidget {
  const _SearchAndFilters({
    required this.controller,
    required this.searchEpoch,
    required this.onClear,
  });

  final PublishedAnimalsController controller;
  final int searchEpoch;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final compact = context.windowSize == PaWindowSize.compact;
    final filters = controller.filters;
    final searchField = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 560),
      child: PaSearchField(
        key: ValueKey(searchEpoch),
        label: 'Buscar animal',
        hint: 'Nome, raça ou cidade',
        onChanged: controller.setQuery,
      ),
    );
    if (compact) {
      final count = filters.activeFilterCount;
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: searchField),
          const SizedBox(width: PaSpace.sm),
          PaButton(
            label: count == 0 ? 'Filtros' : 'Filtros ($count)',
            icon: Icons.tune,
            variant: PaButtonVariant.secondary,
            onPressed: () => showPaSheet<void>(
              context,
              title: 'Filtros',
              builder: (sheetContext) => ListenableBuilder(
                listenable: controller,
                builder: (context, _) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AnimalFilterFields(controller: controller),
                    if (!controller.filters.isEmpty) ...[
                      const SizedBox(height: PaSpace.md),
                      PaButton(
                        label: 'Limpar filtros',
                        variant: PaButtonVariant.tertiary,
                        onPressed: onClear,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        searchField,
        const SizedBox(height: PaSpace.lg),
        AnimalFilterFields(controller: controller),
        if (!filters.isEmpty) ...[
          const SizedBox(height: PaSpace.sm),
          PaButton(
            label: 'Limpar filtros',
            variant: PaButtonVariant.tertiary,
            onPressed: onClear,
          ),
        ],
      ],
    );
  }
}

/// Os quatro grupos de filtro (espécie, porte, sexo e idade).
class AnimalFilterFields extends StatelessWidget {
  const AnimalFilterFields({super.key, required this.controller});

  final PublishedAnimalsController controller;

  @override
  Widget build(BuildContext context) {
    final f = controller.filters;
    return Wrap(
      spacing: PaSpace.xl,
      runSpacing: PaSpace.lg,
      children: [
        PaChoiceField<AnimalSpecies>(
          label: 'Espécie',
          options: [
            for (final v in AnimalSpecies.values)
              PaChoiceOption(value: v, label: v.label),
          ],
          value: f.species,
          onChanged: controller.setSpecies,
        ),
        PaChoiceField<AnimalSize>(
          label: 'Porte',
          options: [
            for (final v in AnimalSize.values)
              PaChoiceOption(value: v, label: v.label),
          ],
          value: f.size,
          onChanged: controller.setSize,
        ),
        PaChoiceField<AnimalSex>(
          label: 'Sexo',
          options: [
            for (final v in AnimalSex.values)
              PaChoiceOption(value: v, label: v.label),
          ],
          value: f.sex,
          onChanged: controller.setSex,
        ),
        PaChoiceField<AnimalAgeGroup>(
          label: 'Idade',
          options: [
            for (final v in AnimalAgeGroup.values)
              PaChoiceOption(value: v, label: v.label),
          ],
          value: f.ageGroup,
          onChanged: controller.setAgeGroup,
        ),
      ],
    );
  }
}

class _Catalog extends StatelessWidget {
  const _Catalog({required this.controller, required this.onClear});

  final PublishedAnimalsController controller;
  final VoidCallback onClear;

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
      LoadStateData<List<Animal>>() when controller.visible.isEmpty =>
        PaEmptyState(
          icon: Icons.search_off,
          title: 'Nenhum animal encontrado',
          message: 'Tente outro nome, raça ou cidade, ou tire algum filtro.',
          action: PaButton(
            label: 'Limpar busca e filtros',
            variant: PaButtonVariant.secondary,
            onPressed: onClear,
          ),
        ),
      LoadStateData<List<Animal>>() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            liveRegion: true,
            child: Text(
              '${controller.visible.length} '
              '${controller.visible.length == 1 ? 'animal' : 'animais'}',
              style: context.pa.text.bodySmall,
            ),
          ),
          const SizedBox(height: PaSpace.md),
          PaCardGrid(
            children: [
              for (final animal in controller.visible)
                AnimalCatalogCard(
                  animal: animal,
                  onPressed: () => context.go('/animais/${animal.id}'),
                ),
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
