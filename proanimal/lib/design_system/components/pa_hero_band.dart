import 'package:flutter/material.dart';

import '../layout/pa_responsive.dart';
import '../theme/pa_theme.dart';
import '../tokens/breakpoints.dart';
import '../tokens/spacing.dart';

/// Faixa de abertura da página inicial: fundo da cor suave da marca com
/// formas circulares, texto à esquerda ([leading]) e um conteúdo de apoio à
/// direita ([trailing], opcional). Abaixo de 768 px o conteúdo empilha.
///
/// Enfeite de fundo da [PaHeroBand].
enum PaHeroShapes {
  /// Dois círculos grandes e suaves (padrão, usado na página inicial).
  circles,

  /// Patinhas espalhadas e levemente inclinadas.
  paws,
}

/// Genérico: não conhece animais nem rotas, só recebe os widgets.
class PaHeroBand extends StatelessWidget {
  const PaHeroBand({
    super.key,
    required this.leading,
    this.trailing,
    this.shapes = PaHeroShapes.circles,
  });

  final Widget leading;
  final Widget? trailing;

  /// Enfeite do fundo; decorativo (fora da leitura de tela).
  final PaHeroShapes shapes;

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
            if (shapes == PaHeroShapes.circles) ...[
              Positioned(
                right: -120,
                top: -160,
                child: ExcludeSemantics(
                  child: _Circle(size: 420, color: shape),
                ),
              ),
              Positioned(
                left: -140,
                bottom: -200,
                child: ExcludeSemantics(
                  child: _Circle(size: 340, color: shapeDeep),
                ),
              ),
            ] else
              Positioned.fill(
                child: ExcludeSemantics(
                  child: CustomPaint(painter: _PawsPainter(color: shapeDeep)),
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

/// Patinhas decorativas: posição relativa à faixa (0 a 1), tamanho e ângulo.
class _PawsPainter extends CustomPainter {
  const _PawsPainter({required this.color});

  final Color color;

  static const _paws = [
    (x: 0.04, y: 0.12, size: 64.0, angle: -0.35),
    (x: 0.30, y: 0.78, size: 44.0, angle: 0.30),
    (x: 0.47, y: 0.10, size: 36.0, angle: 0.20),
    (x: 0.60, y: 0.86, size: 72.0, angle: -0.25),
    (x: 0.93, y: 0.18, size: 80.0, angle: 0.40),
    (x: 0.82, y: 0.70, size: 40.0, angle: -0.30),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    for (final paw in _paws) {
      canvas
        ..save()
        ..translate(paw.x * size.width, paw.y * size.height)
        ..rotate(paw.angle);
      _drawPaw(canvas, paint, paw.size);
      canvas.restore();
    }
  }

  /// Uma patinha centrada na origem: almofada grande e quatro dedos.
  void _drawPaw(Canvas canvas, Paint paint, double s) {
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(0, s * 0.18),
        width: s * 0.78,
        height: s * 0.62,
      ),
      paint,
    );
    const toes = [
      (dx: -0.36, dy: -0.12, w: 0.2, h: 0.28),
      (dx: -0.13, dy: -0.34, w: 0.2, h: 0.3),
      (dx: 0.13, dy: -0.34, w: 0.2, h: 0.3),
      (dx: 0.36, dy: -0.12, w: 0.2, h: 0.28),
    ];
    for (final t in toes) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(t.dx * s, t.dy * s),
          width: t.w * s,
          height: t.h * s,
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_PawsPainter old) => old.color != color;
}
