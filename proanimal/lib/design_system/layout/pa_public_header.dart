import 'package:flutter/material.dart';

import '../components/pa_brand_mark.dart';
import '../theme/pa_theme.dart';
import '../tokens/breakpoints.dart';
import '../tokens/sizes.dart';
import '../tokens/spacing.dart';

/// Cabeçalho da área pública: marca (logo + nome) que leva à página inicial e
/// ações à direita.
class PaPublicHeader extends StatelessWidget {
  const PaPublicHeader({
    super.key,
    required this.onBrandPressed,
    this.actions = const [],
  });

  final VoidCallback onBrandPressed;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final c = context.pa.colors;
    final compact = context.windowSize == PaWindowSize.compact;
    return Semantics(
      container: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: c.surface,
          border: Border(bottom: BorderSide(color: c.line)),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? PaSpace.lg : PaSpace.xxl,
            vertical: compact ? PaSpace.sm : PaSpace.md,
          ),
          child: Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: PaBrandMark(
                    height: compact ? PaSizes.chipLogo + 8 : PaSizes.headerLogo,
                    showName: true,
                    onPressed: onBrandPressed,
                  ),
                ),
              ),
              const SizedBox(width: PaSpace.md),
              ...actions,
            ],
          ),
        ),
      ),
    );
  }
}
