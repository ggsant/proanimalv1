import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../theme/pa_theme.dart';
import '../tokens/radii.dart';
import '../tokens/sizes.dart';
import '../tokens/spacing.dart';

/// Estado vazio: título, explicação e uma ação (ex.: "Cadastrar animal").
class PaEmptyState extends StatelessWidget {
  const PaEmptyState({
    super.key,
    required this.title,
    required this.message,
    this.action,
    this.icon,
  });

  final String title;
  final String message;
  final Widget? action;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    return CustomPaint(
      painter: _DashedBorderPainter(
        color: pa.colors.tintLine,
        radius: PaRadii.lg,
        strokeWidth: PaSizes.borderStrong,
      ),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: PaSpace.xl,
          vertical: PaSpace.xxxl + PaSpace.sm,
        ),
        decoration: BoxDecoration(
          color: pa.colors.surface,
          borderRadius: PaRadii.lgAll,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: PaSizes.iconLg + 8, color: pa.colors.primary),
              const SizedBox(height: PaSpace.md),
            ],
            Semantics(
              header: true,
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: pa.text.headline,
              ),
            ),
            const SizedBox(height: PaSpace.sm),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Text(
                message,
                textAlign: TextAlign.center,
                style: pa.text.bodySmall.copyWith(fontSize: 15),
              ),
            ),
            if (action != null) ...[
              const SizedBox(height: PaSpace.lg),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({
    required this.color,
    required this.radius,
    required this.strokeWidth,
  });

  final Color color;
  final double radius;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)),
      );
    for (final ui.PathMetric metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        canvas.drawPath(metric.extractPath(distance, distance + 8), paint);
        distance += 14;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter old) =>
      old.color != color ||
      old.radius != radius ||
      old.strokeWidth != strokeWidth;
}
