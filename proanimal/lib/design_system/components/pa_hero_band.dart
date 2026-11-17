import 'package:flutter/material.dart';

import '../layout/pa_responsive.dart';
import '../theme/pa_theme.dart';
import '../tokens/breakpoints.dart';
import '../tokens/spacing.dart';

/// Faixa de abertura da página inicial: fundo da cor suave da marca com
/// formas circulares, texto à esquerda ([leading]) e um conteúdo de apoio à
/// direita ([trailing], opcional). Abaixo de 768 px o conteúdo empilha.
///
/// Genérico: não conhece animais nem rotas, só recebe os widgets.
class PaHeroBand extends StatelessWidget {
  const PaHeroBand({super.key, required this.leading, this.trailing});

  final Widget leading;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    final stacked = context.windowSize != PaWindowSize.expanded;
    final shape = Color.alphaBlend(
      pa.colors.surface.withValues(alpha: 0.28),
      pa.colors.soft,
    );
    final shapeDeep = Color.alphaBlend(
      pa.colors.accent.withValues(alpha: 0.12),
      pa.colors.soft,
    );
    final content = stacked || trailing == null
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              leading,
              if (trailing != null) ...[
                const SizedBox(height: PaSpace.xxl),
                trailing!,
              ],
            ],
          )
        : Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(flex: 11, child: leading),
              const SizedBox(width: PaSpace.xxl),
              Expanded(flex: 9, child: trailing!),
            ],
          );
    return ClipRect(
      child: ColoredBox(
        color: pa.colors.soft,
        child: Stack(
          children: [
            Positioned(
              right: -120,
              top: -160,
              child: ExcludeSemantics(child: _Circle(size: 420, color: shape)),
            ),
            Positioned(
              left: -140,
              bottom: -200,
              child: ExcludeSemantics(
                child: _Circle(size: 340, color: shapeDeep),
              ),
            ),
            PaContentContainer(
              maxWidth: PaBreakpoints.publicContentMaxWidth,
              verticalPadding: PaSpace.xxxl,
              child: content,
            ),
          ],
        ),
      ),
    );
  }
}

class _Circle extends StatelessWidget {
  const _Circle({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: DecoratedBox(
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    ),
  );
}
