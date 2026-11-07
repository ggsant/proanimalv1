import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../design_system/design_system.dart';

/// Página inicial pública.
///
/// Os textos de apresentação são **provisórios** (copiados do protótipo) e
/// precisam de validação da ONG.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  static const String title = 'Animais que esperam por um lar';
  static const String intro =
      'O Grupo ProAnimal resgata e cuida de cães e gatos em São Carlos. '
      'Conheça quem está disponível para adoção.';

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    final compact = context.windowSize == PaWindowSize.compact;
    return Scaffold(
      body: Column(
        children: [
          PaPublicHeader(
            onBrandPressed: () => context.go('/'),
            actions: [
              PaButton(
                label: 'Administração',
                variant: PaButtonVariant.secondary,
                dense: compact,
                onPressed: () => context.go('/admin'),
              ),
            ],
          ),
          Expanded(
            child: SingleChildScrollView(
              child: PaContentContainer(
                maxWidth: PaBreakpoints.publicContentMaxWidth,
                child: ConstrainedBox(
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
                      const SizedBox(height: PaSpace.sm),
                      Text(
                        intro,
                        style: pa.text.bodyLarge.copyWith(
                          color: pa.colors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
