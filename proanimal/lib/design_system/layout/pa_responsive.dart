import 'package:flutter/widgets.dart';

import '../tokens/breakpoints.dart';
import '../tokens/spacing.dart';

/// Centraliza o conteúdo com largura máxima e margens que variam com a janela.
class PaContentContainer extends StatelessWidget {
  const PaContentContainer({
    super.key,
    required this.child,
    this.maxWidth = PaBreakpoints.adminContentMaxWidth,
    this.verticalPadding = PaSpace.xxl,
  });

  final Widget child;
  final double maxWidth;
  final double verticalPadding;

  /// Margem lateral para cada classe de largura.
  static double horizontalPaddingFor(PaWindowSize size) => switch (size) {
    PaWindowSize.compact => PaSpace.lg,
    PaWindowSize.medium => PaSpace.xl,
    PaWindowSize.expanded => PaSpace.xxl + PaSpace.sm,
  };

  @override
  Widget build(BuildContext context) {
    final size = PaBreakpoints.of(MediaQuery.sizeOf(context).width);
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        // Ocupa toda a largura disponível (até o máximo), para o conteúdo
        // ficar alinhado à esquerda em vez de centralizado quando for estreito.
        child: SizedBox(
          width: double.infinity,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: horizontalPaddingFor(size),
              vertical: size == PaWindowSize.compact
                  ? verticalPadding - PaSpace.sm
                  : verticalPadding,
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
