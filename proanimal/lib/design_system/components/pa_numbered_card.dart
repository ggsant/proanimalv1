import 'package:flutter/material.dart';

import '../theme/pa_theme.dart';
import '../tokens/radii.dart';
import '../tokens/spacing.dart';
import 'pa_tappable.dart';

/// Cartão numerado ("01", título, texto e um link sublinhado). Sem
/// [onPressed], o link aparece desabilitado.
class PaNumberedCard extends StatelessWidget {
  const PaNumberedCard({
    super.key,
    required this.number,
    required this.title,
    required this.text,
    required this.linkLabel,
    this.onPressed,
  });

  final String number;
  final String title;
  final String text;
  final String linkLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: pa.colors.surface,
        borderRadius: PaRadii.lgAll,
        border: Border.all(color: pa.colors.line),
      ),
      child: Padding(
        padding: const EdgeInsets.all(PaSpace.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ExcludeSemantics(
              child: Text(
                number,
                style: pa.text.label.copyWith(color: pa.colors.accentText),
              ),
            ),
            const SizedBox(height: PaSpace.sm),
            Semantics(
              header: true,
              child: Text(title, style: pa.text.headline),
            ),
            const SizedBox(height: PaSpace.sm),
            Text(text, style: pa.text.body),
            const SizedBox(height: PaSpace.sm),
            PaTappable(
              onPressed: onPressed,
              borderRadius: PaRadii.smAll,
              child: Align(
                alignment: Alignment.centerLeft,
                widthFactor: 1,
                child: Text(
                  linkLabel,
                  style: pa.text.label.copyWith(
                    decoration: TextDecoration.underline,
                    color: onPressed == null ? pa.colors.muted : pa.colors.ink,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
