import 'package:flutter/material.dart';

import '../theme/pa_theme.dart';
import '../tokens/colors.dart';
import '../tokens/radii.dart';
import '../tokens/sizes.dart';

/// Miniatura quadrada de imagem. Sem imagem, mostra um espaço reservado.
class PaThumbnail extends StatelessWidget {
  const PaThumbnail({
    super.key,
    this.image,
    this.size = PaSizes.thumbSmall,
    this.semanticLabel,
    this.radius = PaRadii.md,
  });

  final ImageProvider? image;
  final double size;

  /// Descrição da imagem; quando nula, a miniatura é decorativa.
  final String? semanticLabel;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox.square(
        dimension: size,
        child: image == null
            ? ColoredBox(
                color: PaColors.placeholder,
                child: ExcludeSemantics(
                  child: Icon(
                    Icons.image_outlined,
                    size: size / 2.5,
                    color: pa.colors.muted,
                  ),
                ),
              )
            : Image(
                image: image!,
                fit: BoxFit.cover,
                semanticLabel: semanticLabel,
                excludeFromSemantics: semanticLabel == null,
                errorBuilder: (context, error, stackTrace) => ColoredBox(
                  color: PaColors.placeholder,
                  child: Icon(
                    Icons.broken_image_outlined,
                    size: size / 2.5,
                    color: pa.colors.muted,
                  ),
                ),
              ),
      ),
    );
  }
}
