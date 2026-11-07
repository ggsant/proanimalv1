import 'package:flutter/material.dart';

import '../theme/pa_theme.dart';
import '../tokens/durations.dart';
import '../tokens/radii.dart';
import '../tokens/sizes.dart';

/// O anel de foco só aparece quando a pessoa navega pelo teclado (Tab, setas),
/// não depois de um clique ou toque com o ponteiro.
bool get paFocusRingVisible =>
    FocusManager.instance.highlightMode == FocusHighlightMode.traditional;

/// Área clicável com alvo mínimo de 44 × 44 px, estado de hover, ripple de
/// pressionado e anel de foco visível para navegação por teclado.
///
/// Serve de base para elementos clicáveis que não são botões padrão (marca,
/// itens de navegação, opções em chip, telas de imagem).
class PaTappable extends StatefulWidget {
  const PaTappable({
    super.key,
    required this.child,
    this.onPressed,
    this.borderRadius = PaRadii.mdAll,
    this.minSize = const Size(PaSizes.minTouch, PaSizes.minTouch),
    this.semanticLabel,
    this.selected,
    this.hoverColor,
    this.focusRingColor,
    this.autofocus = false,
  });

  final Widget child;
  final VoidCallback? onPressed;
  final BorderRadius borderRadius;
  final Size minSize;

  /// Quando informado, substitui o texto filho na leitura de tela.
  final String? semanticLabel;
  final bool? selected;
  final Color? hoverColor;
  final Color? focusRingColor;
  final bool autofocus;

  @override
  State<PaTappable> createState() => _PaTappableState();
}

class _PaTappableState extends State<PaTappable> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.pa.colors;
    final ring = widget.focusRingColor ?? colors.primary;
    return Semantics(
      button: true,
      enabled: widget.onPressed != null,
      selected: widget.selected,
      label: widget.semanticLabel,
      excludeSemantics: widget.semanticLabel != null,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: widget.minSize.width,
          minHeight: widget.minSize.height,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: widget.onPressed,
            autofocus: widget.autofocus,
            borderRadius: widget.borderRadius,
            hoverColor: widget.hoverColor ?? colors.subtle,
            focusColor: Colors.transparent,
            onFocusChange: (value) =>
                setState(() => _focused = value && paFocusRingVisible),
            child: AnimatedContainer(
              duration: PaDurations.fast,
              foregroundDecoration: BoxDecoration(
                borderRadius: widget.borderRadius,
                border: Border.all(
                  color: _focused ? ring : Colors.transparent,
                  width: PaSizes.focusRing,
                ),
              ),
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}
