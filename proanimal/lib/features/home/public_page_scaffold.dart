import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../design_system/design_system.dart';
import '../about/state/external_link_opener.dart';
import 'public_info.dart';

/// Aba do cabeçalho público que a página atual representa.
enum PublicTab { home, animals, accountability, howToHelp, about }

/// Estrutura das páginas públicas: cabeçalho com abas, conteúdo rolável e
/// rodapé do grupo (colado ao fim da janela quando o conteúdo é curto).
class PublicPageScaffold extends StatelessWidget {
  const PublicPageScaffold({
    super.key,
    required this.child,
    this.current = PublicTab.animals,
  });

  final Widget child;

  /// Aba marcada como a da página atual.
  final PublicTab current;

  @override
  Widget build(BuildContext context) {
    final compact = context.windowSize == PaWindowSize.compact;
    // "Fale conosco" não é uma página: abre o WhatsApp numa nova aba.
    void contactUs() =>
        context.read<ExternalLinkOpener>().open(PublicInfo.whatsappUrl);
    return Scaffold(
      body: Column(
        children: [
          PaPublicHeader(
            onBrandPressed: () => context.go('/'),
            tabs: [
              PaHeaderTab(
                label: 'Início',
                selected: current == PublicTab.home,
                onPressed: () => context.go('/'),
              ),
              // "Animais" cobre a lista e o detalhe de um animal.
              PaHeaderTab(
                label: 'Animais',
                selected: current == PublicTab.animals,
                onPressed: () => context.go('/animais'),
              ),
              PaHeaderTab(
                label: 'Prestação de contas',
                selected: current == PublicTab.accountability,
                onPressed: () => context.go('/prestacao-de-contas'),
              ),
              PaHeaderTab(
                label: 'Como ajudar',
                selected: current == PublicTab.howToHelp,
                onPressed: () => context.go('/como-ajudar'),
              ),
              PaHeaderTab(
                label: 'Sobre a ONG',
                selected: current == PublicTab.about,
                onPressed: () => context.go('/sobre'),
              ),
              PaHeaderTab(label: 'Fale conosco', onPressed: contactUs),
            ],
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
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(child: child),
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: Padding(
                      padding: const EdgeInsets.only(top: PaSpace.xl),
                      child: PaPublicFooter(
                        title: PublicInfo.name,
                        description: PublicInfo.description,
                        lines: PublicInfo.contactLines,
                        links: [
                          PaFooterLink(
                            label: 'Animais',
                            onPressed: () => context.go('/animais'),
                          ),
                          PaFooterLink(
                            label: 'Prestação de contas',
                            onPressed: () => context.go('/prestacao-de-contas'),
                          ),
                          PaFooterLink(
                            label: 'Como ajudar',
                            onPressed: () => context.go('/como-ajudar'),
                          ),
                          PaFooterLink(
                            label: 'Sobre a ONG',
                            onPressed: () => context.go('/sobre'),
                          ),
                          PaFooterLink(
                            label: 'Fale conosco',
                            onPressed: contactUs,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
