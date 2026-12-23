import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../components/pa_tappable.dart';
import '../theme/pa_theme.dart';
import '../tokens/breakpoints.dart';
import '../tokens/radii.dart';
import '../tokens/spacing.dart';
import 'pa_responsive.dart';

part 'pa_public_footer.freezed.dart';

/// Link do rodapé. Sem [onPressed] (página que ainda não existe), aparece como
/// texto com o aviso "Em breve" e não é um botão.
@freezed
abstract class PaFooterLink with _$PaFooterLink {
  const factory PaFooterLink({
    required String label,
    VoidCallback? onPressed,
    String? hint,
  }) = _PaFooterLink;
}

/// Rodapé da área pública: faixa escura com nome da organização, descrição,
/// linhas de contato e links, recebidos por parâmetro (nada de texto da marca
/// fixo aqui). Os links ficam ao lado do texto na largura expandida e abaixo
/// dele nas demais.
/// Largura máxima da coluna de links no layout largo.
const double _linksMaxWidth = 420;

class PaPublicFooter extends StatelessWidget {
  const PaPublicFooter({
    super.key,
    required this.title,
    this.description,
    this.lines = const [],
    this.links = const [],
  });

  final String title;
  final String? description;
  final List<String> lines;
  final List<PaFooterLink> links;

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    final onDark = pa.colors.onPrimary;
    final info = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: pa.text.subtitle.copyWith(color: onDark)),
        if (description != null) ...[
          const SizedBox(height: PaSpace.xs),
          Text(description!, style: pa.text.body.copyWith(color: onDark)),
        ],
        for (final line in lines) ...[
          const SizedBox(height: PaSpace.xs),
          Text(line, style: pa.text.body.copyWith(color: onDark)),
        ],
      ],
    );
    final linkWrap = Wrap(
      spacing: PaSpace.xl,
      runSpacing: PaSpace.xs,
      children: [for (final link in links) _FooterLink(link: link)],
    );
    final wide = context.windowSize == PaWindowSize.expanded;
    return Semantics(
      container: true,
      label: 'Informações do grupo',
      child: ColoredBox(
        color: pa.colors.primary,
        child: PaContentContainer(
          maxWidth: PaBreakpoints.publicContentMaxWidth,
          child: wide && links.isNotEmpty
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: info),
                    const SizedBox(width: PaSpace.xl),
                    // Largura máxima fixa (sem flex): assim a altura que o
                    // Row informa antes do layout bate com a real, mesmo com
                    // várias linhas de contato.
                    ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: _linksMaxWidth,
                      ),
                      child: linkWrap,
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    info,
                    if (links.isNotEmpty) ...[
                      const SizedBox(height: PaSpace.lg),
                      linkWrap,
                    ],
                  ],
                ),
        ),
      ),
    );
  }
}

class _FooterLink extends StatelessWidget {
  const _FooterLink({required this.link});

  final PaFooterLink link;

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    final style = pa.text.label.copyWith(color: pa.colors.onPrimary);
    if (link.onPressed == null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: PaSpace.md),
        child: Text('${link.label} · ${link.hint ?? 'Em breve'}', style: style),
      );
    }
    return PaTappable(
      onPressed: link.onPressed,
      borderRadius: PaRadii.smAll,
      focusRingColor: pa.colors.onPrimary,
      hoverColor: pa.colors.onPrimary.withValues(alpha: 0.12),
      child: Text(
        link.label,
        style: style.copyWith(decoration: TextDecoration.underline),
      ),
    );
  }
}
