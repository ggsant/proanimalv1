import 'package:flutter/material.dart';

import '../theme/pa_theme.dart';
import '../tokens/breakpoints.dart';
import '../tokens/spacing.dart';
import 'pa_responsive.dart';

/// Rodapé da área pública: nome da organização, descrição e linhas de
/// contato, recebidos por parâmetro (nada de texto da marca fixo aqui).
class PaPublicFooter extends StatelessWidget {
  const PaPublicFooter({
    super.key,
    required this.title,
    this.description,
    this.lines = const [],
  });

  final String title;
  final String? description;
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    return Semantics(
      container: true,
      label: 'Informações do grupo',
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: pa.colors.line)),
        ),
        child: PaContentContainer(
          maxWidth: PaBreakpoints.publicContentMaxWidth,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: pa.text.subtitle),
              if (description != null) ...[
                const SizedBox(height: PaSpace.xs),
                Text(description!, style: pa.text.body),
              ],
              for (final line in lines) ...[
                const SizedBox(height: PaSpace.xs),
                Text(
                  line,
                  style: pa.text.body.copyWith(color: pa.colors.muted),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
