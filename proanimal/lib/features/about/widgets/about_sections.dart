import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../design_system/design_system.dart';
import '../about_content.dart';
import '../state/external_link_opener.dart';
import 'about_grid.dart';

/// Texto de leitura: largura limitada para linhas confortáveis.
class _Reading extends StatelessWidget {
  const _Reading({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 760),
      child: child,
    ),
  );
}

/// História da ONG e frase de destaque.
class AboutHistory extends StatelessWidget {
  const AboutHistory({super.key});

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(AboutContent.historyTitle, style: pa.text.displaySmall),
        ),
        const SizedBox(height: PaSpace.sm),
        Text(
          AboutContent.historySubtitle,
          style: pa.text.bodyLarge.copyWith(color: pa.colors.muted),
        ),
        const SizedBox(height: PaSpace.lg),
        _Reading(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final paragraph in AboutContent.historyParagraphs) ...[
                Text(paragraph, style: pa.text.bodyLarge),
                const SizedBox(height: PaSpace.md),
              ],
            ],
          ),
        ),
        const SizedBox(height: PaSpace.sm),
        SizedBox(
          width: double.infinity,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: pa.colors.soft,
              borderRadius: PaRadii.lgAll,
            ),
            child: Padding(
              padding: const EdgeInsets.all(PaSpace.xl),
              child: Text(
                AboutContent.highlight,
                style: pa.text.headline.copyWith(color: pa.colors.onSoft),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// "Não compre, adote!": os três números e o cartão de ajuda.
class AboutImpact extends StatelessWidget {
  const AboutImpact({super.key});

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    final size = context.windowSize;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(AboutContent.impactTitle, style: pa.text.headline),
        ),
        const SizedBox(height: PaSpace.xs),
        Text(
          AboutContent.impactSubtitle,
          style: pa.text.body.copyWith(color: pa.colors.muted),
        ),
        const SizedBox(height: PaSpace.md),
        AboutGrid(
          maxColumns: 3,
          minItemWidth: 220,
          children: [
            for (final n in AboutContent.impactNumbers)
              PaStatCard(label: n.label, value: n.value),
          ],
        ),
        const SizedBox(height: PaSpace.lg),
        DecoratedBox(
          decoration: BoxDecoration(
            color: pa.colors.surface,
            borderRadius: PaRadii.lgAll,
            border: Border.all(color: pa.colors.line),
          ),
          child: Padding(
            padding: EdgeInsets.all(
              size == PaWindowSize.compact ? PaSpace.lg : PaSpace.xl,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(AboutContent.helpTitle, style: pa.text.title),
                ),
                const SizedBox(height: PaSpace.md),
                _Reading(
                  child: Text(AboutContent.helpText, style: pa.text.body),
                ),
                const SizedBox(height: PaSpace.lg),
                AboutGrid(
                  maxColumns: 4,
                  minItemWidth: 200,
                  children: [
                    for (final e in AboutContent.expenses)
                      _ExpenseTile(title: e.title, text: e.text),
                  ],
                ),
                const SizedBox(height: PaSpace.lg),
                Wrap(
                  spacing: PaSpace.md,
                  runSpacing: PaSpace.sm,
                  children: [
                    PaButton(
                      label: 'Como ajudar',
                      onPressed: () => context.go('/como-ajudar'),
                    ),
                    PaButton(
                      label: 'Ver prestação de contas',
                      variant: PaButtonVariant.secondary,
                      onPressed: () => context.go('/prestacao-de-contas'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ExpenseTile extends StatelessWidget {
  const _ExpenseTile({required this.title, required this.text});

  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    return Semantics(
      container: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: pa.colors.surface,
          borderRadius: PaRadii.mdAll,
          border: Border.all(color: pa.colors.line),
        ),
        child: Padding(
          padding: const EdgeInsets.all(PaSpace.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: pa.text.label),
              const SizedBox(height: PaSpace.xxs),
              Text(
                text,
                style: pa.text.bodySmall.copyWith(color: pa.colors.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Voluntariado: texto de convite e uma linha por área, com o formulário
/// externo. Sem link, o botão fica desabilitado com "Em breve".
class AboutVolunteer extends StatelessWidget {
  const AboutVolunteer({super.key, required this.areas});

  final List<VolunteerArea> areas;

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    final size = context.windowSize;
    final onSoft = pa.colors.onSoft;
    final body = pa.text.body.copyWith(color: onSoft);
    return SizedBox(
      width: double.infinity,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: pa.colors.soft,
          borderRadius: PaRadii.lgAll,
        ),
        child: Padding(
          padding: EdgeInsets.all(
            size == PaWindowSize.compact ? PaSpace.lg : PaSpace.xl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(
                  AboutContent.volunteerTitle,
                  style: pa.text.title.copyWith(color: onSoft),
                ),
              ),
              const SizedBox(height: PaSpace.md),
              _Reading(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final p in AboutContent.volunteerIntro) ...[
                      Text(p, style: body),
                      const SizedBox(height: PaSpace.md),
                    ],
                  ],
                ),
              ),
              AboutGrid(
                maxColumns: 2,
                minItemWidth: 300,
                children: [for (final area in areas) _VolunteerRow(area: area)],
              ),
              const SizedBox(height: PaSpace.lg),
              for (final p in AboutContent.volunteerOutro) ...[
                Text(p, style: body),
                const SizedBox(height: PaSpace.sm),
              ],
              Text(
                AboutContent.volunteerClosingBold,
                style: pa.text.label.copyWith(color: onSoft),
              ),
              const SizedBox(height: PaSpace.sm),
              Text(AboutContent.volunteerClosing, style: body),
            ],
          ),
        ),
      ),
    );
  }
}

class _VolunteerRow extends StatelessWidget {
  const _VolunteerRow({required this.area});

  final VolunteerArea area;

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    final url = area.formUrl;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: pa.colors.surface,
        borderRadius: PaRadii.mdAll,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: PaSpace.md,
          vertical: PaSpace.sm,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${area.label}:', style: pa.text.label),
                  if (url == null)
                    Text(
                      'Em breve',
                      style: pa.text.caption.copyWith(color: pa.colors.muted),
                    ),
                ],
              ),
            ),
            const SizedBox(width: PaSpace.sm),
            Semantics(
              label: 'Formulário de voluntariado: ${area.label}',
              child: ExcludeSemantics(
                child: PaButton(
                  label: 'Clique aqui',
                  variant: PaButtonVariant.secondary,
                  dense: true,
                  onPressed: url == null
                      ? null
                      : () => context.read<ExternalLinkOpener>().open(url),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
