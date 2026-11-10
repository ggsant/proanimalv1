import 'package:flutter/material.dart';

import '../theme/pa_theme.dart';
import '../tokens/colors.dart';
import '../tokens/sizes.dart';
import 'pa_tappable.dart' show paFocusRingVisible;

enum PaIconButtonTone { neutral, danger }

/// Botão só com ícone. O [tooltip] é obrigatório: serve de dica visual e de
/// rótulo para leitores de tela. Alvo de 44 × 44 px.
class PaIconButton extends StatelessWidget {
  const PaIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    this.onPressed,
    this.tone = PaIconButtonTone.neutral,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final PaIconButtonTone tone;

  @override
  Widget build(BuildContext context) {
    final c = context.pa.colors;
    final color = tone == PaIconButtonTone.danger ? PaColors.danger : c.ink;
    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      icon: Icon(icon, size: PaSizes.iconMd),
      constraints: const BoxConstraints(
        minWidth: PaSizes.minTouch,
        minHeight: PaSizes.minTouch,
      ),
      style: ButtonStyle(
        shape: const WidgetStatePropertyAll(CircleBorder()),
        foregroundColor: WidgetStatePropertyAll(color),
        side: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.focused) && paFocusRingVisible
              ? BorderSide(color: c.primary, width: PaSizes.focusRing)
              : BorderSide(color: c.line, width: PaSizes.borderStrong),
        ),
        backgroundColor: WidgetStatePropertyAll(c.surface),
        overlayColor: WidgetStateProperty.resolveWith((s) {
          if (s.contains(WidgetState.pressed)) {
            return color.withValues(alpha: 0.2);
          }
          if (s.contains(WidgetState.hovered)) {
            return color.withValues(alpha: 0.1);
          }
          return null;
        }),
      ),
    );
  }
}
