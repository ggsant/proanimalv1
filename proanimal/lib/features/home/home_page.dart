import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../animals/state/published_animals_controller.dart';
import 'public_page_scaffold.dart';
import 'widgets/home_sections.dart';

/// Página inicial pública (`/`): apresentação da ONG, números, animais
/// Disponível, formas de ajudar, história e transparência.
///
/// Os textos são **fixos** no código (`HomeContent`) e vieram do layout da
/// responsável; dependem de validação da ONG.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<PublishedAnimalsController>();
    return PublicPageScaffold(
      current: PublicTab.home,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HomeHero(controller: controller),
          const HomeStats(),
          HomeAdopt(controller: controller),
          const HomeHelp(),
          const HomeStory(),
        ],
      ),
    );
  }
}
