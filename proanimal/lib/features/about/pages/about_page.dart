import 'package:flutter/material.dart';

import '../../../design_system/design_system.dart';
import '../../home/public_page_scaffold.dart';
import '../about_content.dart';
import '../widgets/about_sections.dart';

/// Página pública "Sobre a ONG" (`/sobre`): história, números, como ajudar e
/// voluntariado por formulários externos. Conteúdo fixo, sem login e sem
/// dados do Firebase (demanda 006).
class AboutPage extends StatelessWidget {
  const AboutPage({
    super.key,
    this.volunteerAreas = AboutContent.volunteerAreas,
  });

  /// Áreas de voluntariado (os testes entregam áreas com link).
  final List<VolunteerArea> volunteerAreas;

  @override
  Widget build(BuildContext context) {
    return PublicPageScaffold(
      current: PublicTab.about,
      child: PaContentContainer(
        maxWidth: PaBreakpoints.publicContentMaxWidth,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AboutHistory(),
            const SizedBox(height: PaSpace.xl),
            const AboutImpact(),
            const SizedBox(height: PaSpace.xl),
            AboutVolunteer(areas: volunteerAreas),
          ],
        ),
      ),
    );
  }
}
