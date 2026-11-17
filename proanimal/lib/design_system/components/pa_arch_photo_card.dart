import 'package:flutter/material.dart';

import '../theme/pa_theme.dart';
import '../tokens/colors.dart';
import '../tokens/elevation.dart';
import '../tokens/radii.dart';
import '../tokens/spacing.dart';
import 'pa_tappable.dart';

/// Cartão com a foto em arco e o nome numa pílula na base. Com [onPressed], o
/// cartão inteiro é um único controle (mouse, toque e teclado). Sem [image],
/// mostra a cor de espaço reservado.
///
/// A largura vem do pai; a altura segue a proporção 3:4.
class PaArchPhotoCard extends StatelessWidget {
  const PaArchPhotoCard({
    super.key,
    required this.label,
    this.image,
    this.onPressed,
  });

  /// Nome mostrado na pílula (e lido por leitores de tela).
  final String label;
  final ImageProvider? image;
  final VoidCallback? onPressed;

  static const double _frame = PaSpace.sm;

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    return LayoutBuilder(
      builder: (context, constraints) {
        final outer = BorderRadius.vertical(
          top: Radius.circular(constraints.maxWidth / 2),
          bottom: const Radius.circular(PaRadii.sm),
        );
        final inner = BorderRadius.vertical(
          top: Radius.circular(constraints.maxWidth / 2 - _frame),
          bottom: const Radius.circular(PaRadii.sm / 2),
        );
        return PaTappable(
          onPressed: onPressed,
          semanticLabel: label,
          borderRadius: outer,
          minSize: Size.zero,
          child: AspectRatio(
            aspectRatio: 3 / 4,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: pa.colors.surface,
                borderRadius: outer,
                boxShadow: PaElevation.card,
              ),
              child: Padding(
                padding: const EdgeInsets.all(_frame),
                child: ClipRRect(
                  borderRadius: inner,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (image == null)
                        const ColoredBox(color: PaColors.placeholder)
                      else
                        Image(
                          image: image!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stack) =>
                              const ColoredBox(color: PaColors.placeholder),
                        ),
                      Positioned(
                        left: PaSpace.sm,
                        right: PaSpace.sm,
                        bottom: PaSpace.sm,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: pa.colors.surface,
                            borderRadius: PaRadii.pillAll,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: PaSpace.md,
                              horizontal: PaSpace.md,
                            ),
                            child: Text(
                              label,
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: pa.text.title,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
