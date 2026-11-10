import 'package:flutter/widgets.dart';

import '../tokens/breakpoints.dart';
import '../tokens/spacing.dart';

/// Grade de cartões: 2 colunas na largura compacta e, nas demais, quantas
/// colunas de pelo menos [minItemWidth] couberem (pelo menos 2).
class PaCardGrid extends StatelessWidget {
  const PaCardGrid({
    super.key,
    required this.children,
    this.minItemWidth = 250,
  });

  final List<Widget> children;
  final double minItemWidth;

  @override
  Widget build(BuildContext context) {
    final compact =
        PaBreakpoints.of(MediaQuery.sizeOf(context).width) ==
        PaWindowSize.compact;
    final gap = compact ? PaSpace.md : PaSpace.xl - 2;
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = compact
            ? 2
            : (constraints.maxWidth / (minItemWidth + gap)).floor().clamp(2, 8);
        final itemWidth =
            (constraints.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final child in children)
              SizedBox(width: itemWidth, child: child),
          ],
        );
      },
    );
  }
}
