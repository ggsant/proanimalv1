import 'package:flutter/material.dart';

import '../theme/pa_theme.dart';
import '../tokens/breakpoints.dart';
import '../tokens/radii.dart';
import '../tokens/sizes.dart';
import '../tokens/spacing.dart';

enum PaSectionTone {
  /// Seção comum.
  standard,

  /// Seção com informações internas, em destaque diferente.
  internal,
}

/// Seção de formulário: cartão com título, selo opcional e campos.
class PaFormSection extends StatelessWidget {
  const PaFormSection({
    super.key,
    required this.title,
    required this.children,
    this.badge,
    this.description,
    this.tone = PaSectionTone.standard,
  });

  final String title;

  /// Normalmente um `PaStatusBadge` que diz se a seção é pública ou interna.
  final Widget? badge;
  final String? description;
  final PaSectionTone tone;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    final c = pa.colors;
    final compact = context.windowSize == PaWindowSize.compact;
    final internal = tone == PaSectionTone.internal;
    return Semantics(
      container: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: internal ? c.tint : c.surface,
          borderRadius: PaRadii.lgAll,
          border: Border.all(
            color: internal ? c.tintLine : c.line,
            width: internal ? PaSizes.borderStrong : PaSizes.borderThin,
          ),
        ),
        child: Padding(
          padding: EdgeInsets.all(compact ? PaSpace.lg + 2 : PaSpace.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: PaSpace.sm,
                runSpacing: PaSpace.sm,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      title,
                      style: internal
                          ? pa.text.title.copyWith(color: c.primary)
                          : pa.text.title,
                    ),
                  ),
                  ?badge,
                ],
              ),
              if (description != null) ...[
                const SizedBox(height: PaSpace.sm),
                Text(
                  description!,
                  style: pa.text.body.copyWith(
                    color: c.ink.withValues(alpha: 0.85),
                  ),
                ),
              ],
              for (final child in children) ...[
                const SizedBox(height: PaSpace.lg + 2),
                child,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
