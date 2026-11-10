import 'package:flutter/material.dart';

import '../theme/pa_theme.dart';
import '../tokens/colors.dart';
import '../tokens/radii.dart';

/// Bloco pulsante que ocupa o lugar do conteúdo enquanto ele carrega. É só
/// visual: quem usa deve avisar o estado de carregamento por texto ou
/// `Semantics`.
class PaSkeleton extends StatefulWidget {
  const PaSkeleton({
    super.key,
    this.width,
    this.height,
    this.aspectRatio,
    this.radius = PaRadii.sm,
  });

  final double? width;
  final double? height;

  /// Quando informado (e sem [height]), a altura segue a proporção largura/altura.
  final double? aspectRatio;
  final double radius;

  @override
  State<PaSkeleton> createState() => _PaSkeletonState();
}

class _PaSkeletonState extends State<PaSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tint = context.pa.colors.tint;
    Widget box = AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => Opacity(
        opacity: 0.45 + 0.55 * _controller.value,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Color.alphaBlend(PaColors.placeholder, tint),
            borderRadius: BorderRadius.circular(widget.radius),
          ),
          child: const SizedBox.expand(),
        ),
      ),
    );
    if (widget.aspectRatio != null && widget.height == null) {
      box = AspectRatio(aspectRatio: widget.aspectRatio!, child: box);
    }
    return ExcludeSemantics(
      child: SizedBox(width: widget.width, height: widget.height, child: box),
    );
  }
}
