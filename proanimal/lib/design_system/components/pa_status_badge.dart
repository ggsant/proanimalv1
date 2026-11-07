import 'package:flutter/material.dart';

import '../theme/pa_theme.dart';
import '../tokens/colors.dart';
import '../tokens/radii.dart';
import '../tokens/sizes.dart';
import '../tokens/spacing.dart';

enum PaBadgeTone {
  /// Neutro (ex.: "Rascunho").
  neutral,

  /// Cor suave da marca (ex.: "Público · aparece no site").
  brand,

  /// Marca sólida (ex.: "Interno · nunca aparece no site", "Principal").
  brandStrong,

  /// Destaque em coral com texto escuro (ex.: selo "Novo").
  accent,
  success,
  warning,
  error,
  info,
}

/// Indicador de situação em formato de pílula. O significado é sempre dado
/// pelo texto (e, quando houver, pelo ícone), nunca só pela cor.
class PaStatusBadge extends StatelessWidget {
  const PaStatusBadge({
    super.key,
    required this.label,
    this.tone = PaBadgeTone.neutral,
    this.icon,
  });

  final String label;
  final PaBadgeTone tone;

  /// Ícone opcional. Os tons de sucesso, alerta, erro e informação têm ícone
  /// padrão.
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    final c = pa.colors;
    final (Color bg, Color fg, IconData? defaultIcon) = switch (tone) {
      PaBadgeTone.neutral => (
        const Color(0xFFEEE8E4),
        PaColors.onDisabled,
        null,
      ),
      PaBadgeTone.brand => (c.soft, c.onSoft, null),
      PaBadgeTone.brandStrong => (c.primary, c.onPrimary, null),
      PaBadgeTone.accent => (c.accent, c.onAccent, null),
      PaBadgeTone.success => (
        PaColors.successSoft,
        PaColors.onSuccessSoft,
        Icons.check_circle_outline,
      ),
      PaBadgeTone.warning => (
        PaColors.warningSoft,
        PaColors.onWarningSoft,
        Icons.warning_amber_rounded,
      ),
      PaBadgeTone.error => (
        PaColors.dangerSoft,
        PaColors.onDangerSoft,
        Icons.error_outline,
      ),
      PaBadgeTone.info => (
        PaColors.infoSoft,
        PaColors.onInfoSoft,
        Icons.info_outline,
      ),
    };
    final shownIcon = icon ?? defaultIcon;
    return DecoratedBox(
      decoration: BoxDecoration(color: bg, borderRadius: PaRadii.pillAll),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: PaSpace.md,
          vertical: PaSpace.xs,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (shownIcon != null) ...[
              Icon(shownIcon, size: PaSizes.iconSm - 2, color: fg),
              const SizedBox(width: PaSpace.xs + 2),
            ],
            Flexible(
              child: Text(
                label,
                style: pa.text.caption.copyWith(
                  color: fg,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
