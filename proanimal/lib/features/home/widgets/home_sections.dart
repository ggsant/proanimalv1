import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../design_system/design_system.dart';
import '../../../shared/load_state.dart';
import '../../about/about_content.dart';
import '../../animals/models/animal.dart';
import '../../animals/state/published_animals_controller.dart';
import '../../animals/widgets/animal_list_items.dart';
import '../home_content.dart';

const int _heroSlots = 3;
const int _adoptSlots = 4;

ImageProvider? _photoOf(Animal animal) =>
    animal.photo == null ? null : MemoryImage(animal.photo!.bytes);

/// Abertura: selo, título, texto, botões e (havendo animais Disponível) os
/// três primeiros em arco.
class HomeHero extends StatelessWidget {
  const HomeHero({super.key, required this.controller});

  final PublishedAnimalsController controller;

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    final compact = context.windowSize == PaWindowSize.compact;
    final animals = controller.featured.take(_heroSlots).toList();
    final Widget? arches = switch (controller.state) {
      LoadStateLoading<List<Animal>>() => const _HeroSlots(
        children: [
          PaSkeleton(aspectRatio: 3 / 4, radius: PaRadii.xl),
          PaSkeleton(aspectRatio: 3 / 4, radius: PaRadii.xl),
          PaSkeleton(aspectRatio: 3 / 4, radius: PaRadii.xl),
        ],
      ),
      LoadStateData<List<Animal>>() when animals.isNotEmpty => _HeroSlots(
        children: [
          for (final animal in animals)
            PaArchPhotoCard(
              label: animal.name,
              image: _photoOf(animal),
              onPressed: () => context.go('/animais/${animal.id}'),
            ),
        ],
      ),
      _ => null,
    };
    return PaHeroBand(
      leading: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: pa.colors.surface,
              borderRadius: PaRadii.pillAll,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: PaSpace.lg,
                vertical: PaSpace.sm,
              ),
              child: Text(HomeContent.heroBadge, style: pa.text.label),
            ),
          ),
          const SizedBox(height: PaSpace.xl),
          Semantics(
            header: true,
            child: Text(
              HomeContent.heroTitle,
              style: (compact ? pa.text.displaySmall : pa.text.displayLarge)
                  .copyWith(color: pa.colors.onSoft),
            ),
          ),
          const SizedBox(height: PaSpace.lg),
          Text(
            HomeContent.heroText,
            style: pa.text.bodyLarge.copyWith(color: pa.colors.onSoft),
          ),
          const SizedBox(height: PaSpace.xl),
          Wrap(
            spacing: PaSpace.md,
            runSpacing: PaSpace.md,
            children: [
              PaButton(
                label: 'Conhecer os animais',
                onPressed: () => context.go('/animais'),
              ),
              PaButton(
                label: 'Como ajudar',
                variant: PaButtonVariant.secondary,
                onPressed: () => context.go('/como-ajudar'),
              ),
            ],
          ),
        ],
      ),
      trailing: arches,
    );
  }
}

/// Três posições em alturas escalonadas; as que não têm animal ficam vazias.
class _HeroSlots extends StatelessWidget {
  const _HeroSlots({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    const offsets = [0.0, PaSpace.xxxl, PaSpace.xl];
    final compact = context.windowSize == PaWindowSize.compact;
    final gap = compact ? PaSpace.sm : PaSpace.lg;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < _heroSlots; i++) ...[
          if (i > 0) SizedBox(width: gap),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                top: compact ? offsets[i] / 2 : offsets[i],
              ),
              child: i < children.length ? children[i] : const SizedBox(),
            ),
          ),
        ],
      ],
    );
  }
}

/// Faixa de números, lidos de [AboutContent.impactNumbers].
class HomeStats extends StatelessWidget {
  const HomeStats({super.key});

  @override
  Widget build(BuildContext context) => PaStatBand(
    items: [
      for (final n in AboutContent.impactNumbers)
        PaStatBandItem(value: n.value, label: n.label.toLowerCase()),
    ],
  );
}

/// "Não compre, adote!": até quatro animais Disponível. Sem nenhum, some.
class HomeAdopt extends StatelessWidget {
  const HomeAdopt({super.key, required this.controller});

  final PublishedAnimalsController controller;

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    final animals = controller.featured.take(_adoptSlots).toList();
    final Widget cards = switch (controller.state) {
      LoadStateLoading<List<Animal>>() => Semantics(
        label: 'Carregando animais',
        liveRegion: true,
        child: PaCardGrid(
          children: [for (var i = 0; i < _adoptSlots; i++) const _Skeleton()],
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
      LoadStateData<List<Animal>>() => PaCardGrid(
        children: [
          for (final animal in animals)
            AnimalCatalogCard(
              animal: animal,
              onPressed: () => context.go('/animais/${animal.id}'),
            ),
        ],
      ),
    };
    if (controller.state is LoadStateData<List<Animal>> && animals.isEmpty) {
      return const SizedBox.shrink();
    }
    final compact = context.windowSize == PaWindowSize.compact;
    final heading = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(HomeContent.adoptTitle, style: pa.text.displaySmall),
        ),
        const SizedBox(height: PaSpace.xs),
        Text(
          HomeContent.adoptSubtitle,
          style: pa.text.bodyLarge.copyWith(color: pa.colors.muted),
        ),
      ],
    );
    final seeAll = PaButton(
      label: 'Ver todos os animais',
      variant: PaButtonVariant.secondary,
      onPressed: () => context.go('/animais'),
    );
    return PaContentContainer(
      maxWidth: PaBreakpoints.publicContentMaxWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (compact) ...[
            heading,
            const SizedBox(height: PaSpace.md),
            seeAll,
          ] else
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(child: heading),
                seeAll,
              ],
            ),
          const SizedBox(height: PaSpace.xl),
          cards,
        ],
      ),
    );
  }
}

class _Skeleton extends StatelessWidget {
  const _Skeleton();

  @override
  Widget build(BuildContext context) => const Column(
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

/// Quebra os filhos em [columns] colunas iguais quando a largura passa de
/// [minWidth]; abaixo disso, um por linha.
class _Columns extends StatelessWidget {
  const _Columns({
    required this.children,
    required this.minWidth,
    this.flex = const [],
  });

  final List<Widget> children;
  final double minWidth;
  final List<int> flex;

  @override
  Widget build(BuildContext context) {
    const gap = PaSpace.xl;
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < minWidth) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) const SizedBox(height: PaSpace.lg),
                children[i],
              ],
            ],
          );
        }
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) const SizedBox(width: gap),
                Expanded(
                  flex: i < flex.length ? flex[i] : 1,
                  child: children[i],
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

/// "Como você pode ajudar": três cartões numerados.
class HomeHelp extends StatelessWidget {
  const HomeHelp({super.key});

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    return ColoredBox(
      color: pa.colors.tint,
      child: PaContentContainer(
        maxWidth: PaBreakpoints.publicContentMaxWidth,
        verticalPadding: PaSpace.xxxl,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text(HomeContent.helpTitle, style: pa.text.displaySmall),
            ),
            const SizedBox(height: PaSpace.xl),
            _Columns(
              minWidth: 720,
              children: [
                PaNumberedCard(
                  number: '01',
                  title: 'Adote',
                  text:
                      'Dar um lar libera espaço para o próximo resgate. Veja '
                      'quem está esperando.',
                  linkLabel: 'Ver animais',
                  onPressed: () => context.go('/animais'),
                ),
                PaNumberedCard(
                  number: '02',
                  title: 'Doe',
                  text:
                      'Em dinheiro, por Pix, ou com materiais que fazem falta '
                      'no abrigo.',
                  linkLabel: 'Como doar',
                  onPressed: () => context.go('/como-ajudar'),
                ),
                PaNumberedCard(
                  number: '03',
                  title: 'Seja voluntário',
                  text: 'Limpeza, passeio, mídias digitais, foto e filmagem.',
                  linkLabel: 'Escolher uma área',
                  onPressed: () => context.go('/sobre'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// "Nossa história" ao lado de "Transparência".
class HomeStory extends StatelessWidget {
  const HomeStory({super.key});

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    return PaContentContainer(
      maxWidth: PaBreakpoints.publicContentMaxWidth,
      verticalPadding: PaSpace.xxxl,
      child: _Columns(
        minWidth: 800,
        flex: const [3, 2],
        children: [
          _Panel(
            color: pa.colors.soft,
            title: HomeContent.storyTitle,
            titleStyle: pa.text.displaySmall.copyWith(color: pa.colors.onSoft),
            text: HomeContent.storyText,
            textColor: pa.colors.onSoft,
            button: PaButton(
              label: 'Conhecer a ONG',
              onPressed: () => context.go('/sobre'),
            ),
          ),
          _Panel(
            color: pa.colors.surface,
            border: pa.colors.line,
            title: HomeContent.transparencyTitle,
            titleStyle: pa.text.headline,
            text: HomeContent.transparencyText,
            textColor: pa.colors.ink,
            button: PaButton(
              label: 'Ver prestação de contas',
              variant: PaButtonVariant.secondary,
              onPressed: () => context.go('/prestacao-de-contas'),
            ),
          ),
        ],
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({
    required this.color,
    required this.title,
    required this.titleStyle,
    required this.text,
    required this.textColor,
    required this.button,
    this.border,
  });

  final Color color;
  final Color? border;
  final String title;
  final TextStyle titleStyle;
  final String text;
  final Color textColor;
  final Widget button;

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: PaRadii.xlAll,
        border: border == null ? null : Border.all(color: border!),
      ),
      child: Padding(
        padding: const EdgeInsets.all(PaSpace.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Semantics(header: true, child: Text(title, style: titleStyle)),
            const SizedBox(height: PaSpace.md),
            Text(text, style: pa.text.bodyLarge.copyWith(color: textColor)),
            const SizedBox(height: PaSpace.lg),
            Align(alignment: Alignment.centerLeft, child: button),
          ],
        ),
      ),
    );
  }
}
