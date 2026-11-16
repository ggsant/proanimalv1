import 'package:flutter/material.dart';

import '../../../design_system/design_system.dart';

/// Grade simples da página Sobre a ONG: até [maxColumns] colunas, cada uma
/// com pelo menos [minItemWidth]; no celular estreito vira uma coluna só.
class AboutGrid extends StatelessWidget {
  const AboutGrid({
    super.key,
    required this.children,
    required this.maxColumns,
    this.minItemWidth = 200,
  });

  final List<Widget> children;
  final int maxColumns;
  final double minItemWidth;

  @override
  Widget build(BuildContext context) {
    const gap = PaSpace.md;
    return LayoutBuilder(
      builder: (context, constraints) {
        final fit = ((constraints.maxWidth + gap) / (minItemWidth + gap))
            .floor();
        final columns = fit.clamp(1, maxColumns);
        final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final child in children) SizedBox(width: width, child: child),
          ],
        );
      },
    );
  }
}
