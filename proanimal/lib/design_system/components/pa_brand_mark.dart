import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/pa_theme.dart';
import '../tokens/radii.dart';
import '../tokens/sizes.dart';
import '../tokens/spacing.dart';
import 'pa_tappable.dart';

/// Marca da organização: logo (e, opcionalmente, o nome).
///
/// - Com [onPressed], vira um único controle com rótulo acessível; o logo e o
///   nome não são lidos separadamente (sem leitura redundante).
/// - [onChip] coloca o logo sobre um chip branco, para uso em fundos escuros.
class PaBrandMark extends StatelessWidget {
  const PaBrandMark({
    super.key,
    this.height = PaSizes.headerLogo,
    this.showName = false,
    this.onChip = false,
    this.onPressed,
    this.semanticLabel,
  });

  final double height;
  final bool showName;
  final bool onChip;
  final VoidCallback? onPressed;

  /// Rótulo do controle clicável. Padrão: nome da marca + ", página inicial".
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    final brand = pa.brand;

    Widget logo = SvgPicture.asset(
      brand.logoAsset,
      height: height,
      width: height,
      excludeFromSemantics: true,
    );
    if (onChip) {
      logo = DecoratedBox(
        decoration: BoxDecoration(
          color: pa.colors.surface,
          borderRadius: BorderRadius.circular(
            height >= PaSizes.sidebarLogo ? PaRadii.lg : PaRadii.md,
          ),
        ),
        child: Padding(padding: const EdgeInsets.all(PaSpace.xs), child: logo),
      );
    }

    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        logo,
        if (showName) ...[
          const SizedBox(width: PaSpace.md),
          Flexible(
            child: Text(
              brand.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: height >= PaSizes.headerLogo
                  ? pa.text.headline
                  : pa.text.title.copyWith(color: pa.colors.primary),
            ),
          ),
        ],
      ],
    );

    if (onPressed == null) {
      return Semantics(
        label: showName ? null : brand.logoSemanticLabel,
        image: !showName,
        child: content,
      );
    }
    return PaTappable(
      onPressed: onPressed,
      semanticLabel: semanticLabel ?? '${brand.name}, página inicial',
      borderRadius: PaRadii.mdAll,
      // Sobre o chip branco (fundo escuro) o anel precisa ter outra cor.
      focusRingColor: onChip ? pa.colors.accent : null,
      child: content,
    );
  }
}
