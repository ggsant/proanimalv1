import 'package:flutter/material.dart';

import '../components/pa_button.dart';
import '../theme/pa_theme.dart';
import '../tokens/breakpoints.dart';
import '../tokens/spacing.dart';
import 'pa_responsive.dart';

/// Estrutura de página: título, subtítulo, ações, conteúdo rolável e uma barra
/// opcional fixa na base (útil para ações no celular).
class PaPage extends StatelessWidget {
  const PaPage({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
    this.actions = const [],
    this.backLabel,
    this.onBack,
    this.bottomBar,
    this.sidePanel,
    this.sidePanelWidth = 300,
    this.maxWidth = PaBreakpoints.adminContentMaxWidth,
  });

  final String title;
  final String? subtitle;
  final List<Widget> actions;

  /// Texto do botão de voltar (ex.: "Animais"). Aparece só com [onBack].
  final String? backLabel;
  final VoidCallback? onBack;
  final Widget child;
  final Widget? bottomBar;

  /// Painel fixo à direita, que não rola junto com o conteúdo (ex.: ações do
  /// formulário na largura expandida).
  final Widget? sidePanel;
  final double sidePanelWidth;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    final compact = context.windowSize == PaWindowSize.compact;

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (onBack != null)
          Padding(
            padding: const EdgeInsets.only(bottom: PaSpace.xs),
            child: PaButton(
              label: backLabel ?? 'Voltar',
              icon: Icons.arrow_back,
              variant: PaButtonVariant.tertiary,
              onPressed: onBack,
            ),
          ),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: PaSpace.lg,
          runSpacing: PaSpace.md,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      title,
                      style: compact
                          ? pa.text.displaySmall
                          : pa.text.displayLarge,
                    ),
                  ),
                  if (subtitle != null)
                    Padding(
                      padding: const EdgeInsets.only(top: PaSpace.xs),
                      child: Text(subtitle!, style: pa.text.bodySmall),
                    ),
                ],
              ),
            ),
            ...actions,
          ],
        ),
        const SizedBox(height: PaSpace.xl),
        child,
      ],
    );

    final Widget body;
    if (sidePanel == null) {
      body = SingleChildScrollView(
        child: PaContentContainer(maxWidth: maxWidth, child: content),
      );
    } else {
      body = PaContentContainer(
        maxWidth: maxWidth,
        verticalPadding: 0,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: PaSpace.xxl),
                child: content,
              ),
            ),
            const SizedBox(width: PaSpace.xl),
            SizedBox(
              width: sidePanelWidth,
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: PaSpace.xxl),
                child: sidePanel,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        Expanded(child: body),
        ?bottomBar,
      ],
    );
  }
}
