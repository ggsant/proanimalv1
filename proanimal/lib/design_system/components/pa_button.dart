import 'package:flutter/material.dart';

import '../theme/pa_theme.dart';
import '../tokens/colors.dart';
import '../tokens/durations.dart';
import '../tokens/sizes.dart';
import '../tokens/spacing.dart';
import 'pa_tappable.dart' show paFocusRingVisible;

enum PaButtonVariant {
  /// Ação principal da tela: marrom com texto branco.
  primary,

  /// Ação secundária: contorno.
  secondary,

  /// Ação discreta (como "voltar").
  tertiary,

  /// Ação destrutiva com destaque.
  danger,

  /// Ação destrutiva discreta (ex.: "Descartar alterações").
  dangerText,
}

/// Botão do design system.
///
/// Estados: normal, hover, foco (anel visível), pressionado, desabilitado e
/// processando ([isLoading]). Altura mínima de 48 px (alvo ≥ 44 px).
/// Um botão desabilitado deve explicar o motivo em [disabledReason].
class PaButton extends StatelessWidget {
  const PaButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = PaButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.loadingLabel,
    this.expanded = false,
    this.dense = false,
    this.disabledReason,
    this.statesController,
    this.autofocus = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final PaButtonVariant variant;
  final IconData? icon;

  /// Mostra um indicador de progresso e ignora novos toques.
  final bool isLoading;

  /// Texto exibido enquanto processa (ex.: "Salvando…").
  final String? loadingLabel;

  /// Ocupa toda a largura disponível.
  final bool expanded;

  /// Margens laterais menores, para espaços estreitos (ex.: cabeçalho no
  /// celular). A altura continua com alvo de 48 px.
  final bool dense;

  /// Motivo mostrado (dica e leitura de tela) quando [onPressed] é nulo.
  final String? disabledReason;

  /// Permite forçar estados visuais (usado no catálogo).
  final WidgetStatesController? statesController;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    // O contorno (secundário) é mais fino e delicado: texto menor, borda de
    // 1 px e menos altura visual. A área de toque continua com 48 px
    // (`tapTargetSize: padded`).
    final thin = variant == PaButtonVariant.secondary;
    final style = _style(
      pa.colors,
      pa.text.label.copyWith(
        fontSize: thin ? 14 : 15,
        fontWeight: thin ? FontWeight.w500 : null,
      ),
    );
    final effectiveOnPressed = isLoading ? () {} : onPressed;

    final content = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isLoading)
          const _Spinner()
        else if (icon != null)
          Icon(icon, size: PaSizes.iconSm + 2),
        if (isLoading || icon != null) const SizedBox(width: PaSpace.sm),
        Flexible(
          child: Text(
            isLoading ? (loadingLabel ?? label) : label,
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );

    Widget button = switch (variant) {
      PaButtonVariant.primary || PaButtonVariant.danger => FilledButton(
        onPressed: effectiveOnPressed,
        style: style,
        statesController: statesController,
        autofocus: autofocus,
        child: content,
      ),
      PaButtonVariant.secondary => OutlinedButton(
        onPressed: effectiveOnPressed,
        style: style,
        statesController: statesController,
        autofocus: autofocus,
        child: content,
      ),
      PaButtonVariant.tertiary || PaButtonVariant.dangerText => TextButton(
        onPressed: effectiveOnPressed,
        style: style,
        statesController: statesController,
        autofocus: autofocus,
        child: content,
      ),
    };

    button = Semantics(liveRegion: isLoading, child: button);

    if (onPressed == null && !isLoading && disabledReason != null) {
      button = Tooltip(
        message: disabledReason!,
        child: Semantics(hint: disabledReason, child: button),
      );
    }
    return expanded ? SizedBox(width: double.infinity, child: button) : button;
  }

  ButtonStyle _style(PaColors c, TextStyle textStyle) {
    final (Color bg, Color fg, Color? border) = switch (variant) {
      PaButtonVariant.primary => (c.primary, c.onPrimary, null),
      PaButtonVariant.secondary => (c.surface, c.primary, c.primary),
      PaButtonVariant.tertiary => (Colors.transparent, c.primary, null),
      PaButtonVariant.danger => (PaColors.danger, PaColors.onDanger, null),
      PaButtonVariant.dangerText => (Colors.transparent, PaColors.danger, null),
    };
    final filled =
        variant == PaButtonVariant.primary || variant == PaButtonVariant.danger;
    final ringColor = filled ? c.accent : (border ?? fg);

    return ButtonStyle(
      minimumSize: WidgetStatePropertyAll(
        Size(64, variant == PaButtonVariant.secondary ? 38 : PaSizes.control),
      ),
      padding: WidgetStatePropertyAll(
        EdgeInsets.symmetric(
          horizontal: dense ? PaSpace.md : PaSpace.xl,
          vertical: variant == PaButtonVariant.secondary
              ? PaSpace.xs
              : PaSpace.sm,
        ),
      ),
      elevation: const WidgetStatePropertyAll(0),
      shape: const WidgetStatePropertyAll(StadiumBorder()),
      tapTargetSize: MaterialTapTargetSize.padded,
      animationDuration: PaDurations.fast,
      textStyle: WidgetStatePropertyAll(textStyle),
      backgroundColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.disabled) && !filled && border == null
            ? Colors.transparent
            : s.contains(WidgetState.disabled)
            ? PaColors.disabled
            : bg,
      ),
      foregroundColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.disabled) ? PaColors.onDisabled : fg,
      ),
      iconColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.disabled) ? PaColors.onDisabled : fg,
      ),
      overlayColor: WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.pressed)) return fg.withValues(alpha: 0.2);
        if (s.contains(WidgetState.hovered)) return fg.withValues(alpha: 0.1);
        if (s.contains(WidgetState.focused)) return fg.withValues(alpha: 0.08);
        return null;
      }),
      side: WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.disabled)) {
          return border == null
              ? BorderSide.none
              : BorderSide(
                  color: PaColors.disabled,
                  width: variant == PaButtonVariant.secondary
                      ? PaSizes.borderThin
                      : PaSizes.borderStrong,
                );
        }
        if (s.contains(WidgetState.focused) && paFocusRingVisible) {
          return BorderSide(color: ringColor, width: PaSizes.focusRing);
        }
        return border == null
            ? BorderSide.none
            : BorderSide(
                color: border,
                width: variant == PaButtonVariant.secondary
                    ? PaSizes.borderThin
                    : PaSizes.borderStrong,
              );
      }),
    );
  }
}

class _Spinner extends StatelessWidget {
  const _Spinner();

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: PaSizes.iconSm,
      child: CircularProgressIndicator(
        strokeWidth: 2.5,
        color: IconTheme.of(context).color,
      ),
    );
  }
}
