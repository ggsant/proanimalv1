import 'dart:convert';

import 'package:flutter/material.dart';

import '../design_system.dart';

class _CatalogSection extends StatelessWidget {
  const _CatalogSection({
    required this.title,
    required this.children,
    this.note,
  });

  final String title;
  final String? note;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    return Padding(
      padding: const EdgeInsets.only(bottom: PaSpace.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(header: true, child: Text(title, style: pa.text.headline)),
          if (note != null) ...[
            const SizedBox(height: PaSpace.xs),
            Text(note!, style: pa.text.bodySmall),
          ],
          const SizedBox(height: PaSpace.lg),
          ...children,
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: PaSpace.md),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: PaSpace.lg,
        runSpacing: PaSpace.xs,
        children: [
          SizedBox(
            width: 150,
            child: Text(label, style: context.pa.text.caption),
          ),
          child,
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- marca

class CatalogBrandSection extends StatelessWidget {
  const CatalogBrandSection({super.key});

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    return _CatalogSection(
      title: 'Marca',
      note:
          'PaBrandMark. Vem do BrandConfig; nenhum componente guarda a marca.',
      children: [
        _Row(label: 'Logo', child: const PaBrandMark()),
        _Row(label: 'Logo e nome', child: const PaBrandMark(showName: true)),
        _Row(
          label: 'Clicável',
          child: PaBrandMark(showName: true, onPressed: () {}),
        ),
        _Row(
          label: 'Sobre fundo escuro',
          child: ColoredBox(
            color: pa.colors.primary,
            child: const Padding(
              padding: EdgeInsets.all(PaSpace.md),
              child: PaBrandMark(onChip: true, height: PaSizes.sidebarLogo),
            ),
          ),
        ),
        _Row(
          label: 'Cabeçalho público',
          child: SizedBox(
            width: 420,
            child: PaPublicHeader(
              onBrandPressed: () {},
              actions: [
                PaButton(
                  label: 'Ação',
                  variant: PaButtonVariant.secondary,
                  onPressed: () {},
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------- cores

class CatalogColorsSection extends StatelessWidget {
  const CatalogColorsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.pa.colors;
    final items = <(String, Color)>[
      ('primary', c.primary),
      ('accent', c.accent),
      ('accentText', c.accentText),
      ('soft', c.soft),
      ('background', c.background),
      ('surface', c.surface),
      ('ink', c.ink),
      ('muted', c.muted),
      ('line', c.line),
      ('subtle', c.subtle),
      ('tint', c.tint),
      ('tintLine', c.tintLine),
      ('danger', PaColors.danger),
      ('dangerSoft', PaColors.dangerSoft),
      ('success', PaColors.success),
      ('successSoft', PaColors.successSoft),
      ('warning', PaColors.warning),
      ('warningSoft', PaColors.warningSoft),
      ('info', PaColors.info),
      ('infoSoft', PaColors.infoSoft),
    ];
    return _CatalogSection(
      title: 'Cores',
      note: 'Cores da marca (BrandPalette) e cores semânticas (PaColors).',
      children: [
        Wrap(
          spacing: PaSpace.md,
          runSpacing: PaSpace.md,
          children: [
            for (final (name, color) in items)
              Semantics(
                label: name,
                child: SizedBox(
                  width: 120,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 48,
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: PaRadii.smAll,
                          border: Border.all(color: c.line),
                        ),
                      ),
                      const SizedBox(height: PaSpace.xs),
                      Text(name, style: context.pa.text.caption),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------- tipografia

class CatalogTypographySection extends StatelessWidget {
  const CatalogTypographySection({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.pa.text;
    final styles = <(String, TextStyle)>[
      ('displayLarge', t.displayLarge),
      ('displaySmall', t.displaySmall),
      ('headline', t.headline),
      ('title', t.title),
      ('subtitle', t.subtitle),
      ('bodyLarge', t.bodyLarge),
      ('body', t.body),
      ('bodySmall', t.bodySmall),
      ('label', t.label),
      ('caption', t.caption),
    ];
    return _CatalogSection(
      title: 'Tipografia',
      note: 'Títulos em Bricolage Grotesque; textos em Figtree (arquivos locais).',
      children: [
        for (final (name, style) in styles)
          _Row(
            label: name,
            child: Text('Animais que esperam por um lar', style: style),
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------- botões

class _ForcedStateButton extends StatefulWidget {
  const _ForcedStateButton({
    required this.variant,
    this.states = const {},
    this.icon,
  });

  final PaButtonVariant variant;
  final Set<WidgetState> states;
  final IconData? icon;

  @override
  State<_ForcedStateButton> createState() => _ForcedStateButtonState();
}

class _ForcedStateButtonState extends State<_ForcedStateButton> {
  late final WidgetStatesController _controller = WidgetStatesController(
    widget.states,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PaButton(
      label: 'Salvar rascunho',
      variant: widget.variant,
      icon: widget.icon,
      statesController: _controller,
      onPressed: () {},
    );
  }
}

class CatalogButtonsSection extends StatelessWidget {
  const CatalogButtonsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return _CatalogSection(
      title: 'Botões',
      note: 'PaButton e PaIconButton. Alvo mínimo de 48 px de altura.',
      children: [
        for (final variant in PaButtonVariant.values) ...[
          Semantics(
            header: true,
            child: Padding(
              padding: const EdgeInsets.only(bottom: PaSpace.sm),
              child: Text(variant.name, style: context.pa.text.subtitle),
            ),
          ),
          Wrap(
            spacing: PaSpace.lg,
            runSpacing: PaSpace.md,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _Labeled(
                'normal',
                PaButton(
                  label: 'Salvar rascunho',
                  variant: variant,
                  onPressed: () {},
                ),
              ),
              _Labeled(
                'com ícone',
                _ForcedStateButton(variant: variant, icon: Icons.save_outlined),
              ),
              _Labeled(
                'hover (forçado)',
                _ForcedStateButton(
                  variant: variant,
                  states: {WidgetState.hovered},
                ),
              ),
              _Labeled(
                'foco (forçado)',
                _ForcedStateButton(
                  variant: variant,
                  states: {WidgetState.focused},
                ),
              ),
              _Labeled(
                'pressionado (forçado)',
                _ForcedStateButton(
                  variant: variant,
                  states: {WidgetState.pressed},
                ),
              ),
              _Labeled(
                'desabilitado',
                PaButton(
                  label: 'Salvar rascunho',
                  variant: variant,
                  disabledReason: 'Preencha o nome para salvar.',
                ),
              ),
              _Labeled(
                'processando',
                PaButton(
                  label: 'Salvar rascunho',
                  loadingLabel: 'Salvando…',
                  variant: variant,
                  isLoading: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: PaSpace.xl),
        ],
        Wrap(
          spacing: PaSpace.lg,
          runSpacing: PaSpace.md,
          children: [
            _Labeled(
              'ícone',
              PaIconButton(
                icon: Icons.close,
                tooltip: 'Remover foto',
                onPressed: () {},
              ),
            ),
            _Labeled(
              'ícone destrutivo',
              PaIconButton(
                icon: Icons.delete_outline,
                tooltip: 'Excluir',
                tone: PaIconButtonTone.danger,
                onPressed: () {},
              ),
            ),
            const _Labeled(
              'ícone desabilitado',
              PaIconButton(
                icon: Icons.close,
                tooltip: 'Remover (indisponível)',
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Labeled extends StatelessWidget {
  const _Labeled(this.label, this.child);

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: context.pa.text.caption),
        const SizedBox(height: PaSpace.xs),
        child,
      ],
    );
  }
}

// ---------------------------------------------------------------- campos

class CatalogFieldsSection extends StatefulWidget {
  const CatalogFieldsSection({super.key});

  @override
  State<CatalogFieldsSection> createState() => _CatalogFieldsSectionState();
}

class _CatalogFieldsSectionState extends State<CatalogFieldsSection> {
  String? _species = 'a';
  String? _size;

  @override
  Widget build(BuildContext context) {
    const options = [
      PaChoiceOption(value: 'a', label: 'Opção A'),
      PaChoiceOption(value: 'b', label: 'Opção B'),
      PaChoiceOption(value: 'c', label: 'Opção C'),
    ];
    return _CatalogSection(
      title: 'Campos',
      note: 'PaTextField e PaChoiceField: rótulo sempre visível, erro com ícone e texto.',
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const PaTextField(label: 'Normal', hint: 'Texto de exemplo'),
              const SizedBox(height: PaSpace.lg),
              const PaTextField(
                label: 'Obrigatório com apoio',
                isRequired: true,
                helper: 'Texto de apoio abaixo do campo.',
              ),
              const SizedBox(height: PaSpace.lg),
              const PaTextField(
                label: 'Com erro',
                initialValue: '',
                errorText: 'Informe um valor.',
              ),
              const SizedBox(height: PaSpace.lg),
              const PaTextField(
                label: 'Desabilitado',
                initialValue: 'Não editável',
                enabled: false,
              ),
              const SizedBox(height: PaSpace.lg),
              const PaTextField(
                label: 'Área de texto com contador',
                minLines: 3,
                maxLines: 5,
                counterText: '0 caracteres',
              ),
              const SizedBox(height: PaSpace.lg),
              PaChoiceField<String>(
                label: 'Escolha única',
                options: options,
                value: _species,
                onChanged: (v) => setState(() => _species = v),
              ),
              const SizedBox(height: PaSpace.lg),
              PaChoiceField<String>(
                label: 'Escolha com erro',
                options: options,
                value: _size,
                isRequired: true,
                errorText: 'Escolha uma opção.',
                onChanged: (v) => setState(() => _size = v),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------- selos e mensagens

class CatalogBadgesAndFeedbackSection extends StatelessWidget {
  const CatalogBadgesAndFeedbackSection({super.key});

  @override
  Widget build(BuildContext context) {
    return _CatalogSection(
      title: 'Selos e mensagens',
      note: 'PaStatusBadge, PaBanner e showPaSnackBar. O sentido vem do texto e do ícone.',
      children: [
        const Wrap(
          spacing: PaSpace.sm,
          runSpacing: PaSpace.sm,
          children: [
            PaStatusBadge(label: 'Rascunho'),
            PaStatusBadge(
              label: 'Público · aparece no site',
              tone: PaBadgeTone.brand,
            ),
            PaStatusBadge(
              label: 'Interno · não público',
              tone: PaBadgeTone.brandStrong,
            ),
            PaStatusBadge(label: 'Sucesso', tone: PaBadgeTone.success),
            PaStatusBadge(label: 'Alerta', tone: PaBadgeTone.warning),
            PaStatusBadge(label: 'Erro', tone: PaBadgeTone.error),
            PaStatusBadge(label: 'Informação', tone: PaBadgeTone.info),
          ],
        ),
        const SizedBox(height: PaSpace.lg),
        for (final tone in PaTone.values) ...[
          PaBanner(
            tone: tone,
            title: 'Banner ${tone.name}.',
            message: 'Mensagem de exemplo com ícone e texto.',
          ),
          const SizedBox(height: PaSpace.sm),
        ],
        const SizedBox(height: PaSpace.sm),
        Align(
          alignment: Alignment.centerLeft,
          child: PaButton(
            label: 'Mostrar mensagem temporária',
            variant: PaButtonVariant.secondary,
            onPressed: () => showPaSnackBar(
              context,
              'Rascunho salvo.',
              actionLabel: 'Desfazer',
              onAction: () {},
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------- seções e estado vazio

class CatalogSectionsAndEmptySection extends StatelessWidget {
  const CatalogSectionsAndEmptySection({super.key});

  @override
  Widget build(BuildContext context) {
    return _CatalogSection(
      title: 'Seções de formulário e estado vazio',
      children: [
        PaFormSection(
          title: 'Seção pública',
          badge: const PaStatusBadge(
            label: 'Público · aparece no site',
            tone: PaBadgeTone.brand,
          ),
          children: const [PaTextField(label: 'Campo', hint: 'Exemplo')],
        ),
        const SizedBox(height: PaSpace.lg),
        PaFormSection(
          title: 'Seção interna',
          tone: PaSectionTone.internal,
          description: 'Visível só para a equipe. Não entra no anúncio.',
          badge: const PaStatusBadge(
            label: 'Interno · nunca aparece no site',
            tone: PaBadgeTone.brandStrong,
          ),
          children: const [
            PaTextField(label: 'Observações', minLines: 3, maxLines: 4),
          ],
        ),
        const SizedBox(height: PaSpace.lg),
        PaEmptyState(
          title: 'Nada por aqui ainda',
          message: 'Explique o que falta e ofereça o próximo passo.',
          action: PaButton(label: 'Criar o primeiro', onPressed: () {}),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------- galeria

class CatalogImageGallerySection extends StatefulWidget {
  const CatalogImageGallerySection({super.key});

  @override
  State<CatalogImageGallerySection> createState() =>
      _CatalogImageGallerySectionState();
}

// PNGs de 1 pixel (coral, pêssego e amarelo) só para ilustrar a galeria.
const _swatches = [
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAIAAACQd1PeAAAADElEQVR4nGN4nFUIAAPyAb/J/d7nAAAAAElFTkSuQmCC',
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAIAAACQd1PeAAAADElEQVR4nGP4vX8dAAUhAmlMm7kNAAAAAElFTkSuQmCC',
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAIAAACQd1PeAAAADElEQVR4nGP4ebAcAAToAjKZBY7RAAAAAElFTkSuQmCC',
];

class _CatalogImageGallerySectionState
    extends State<CatalogImageGallerySection> {
  late List<PaImageItem> _items = [
    for (var i = 0; i < _swatches.length; i++)
      PaImageItem(
        id: 'amostra-$i',
        image: MemoryImage(base64Decode(_swatches[i])),
        label: 'amostra ${i + 1}',
      ),
  ];
  String? _mainId = 'amostra-0';
  var _added = 0;

  @override
  Widget build(BuildContext context) {
    return _CatalogSection(
      title: 'Galeria de imagens',
      note: 'PaImageGalleryField. O botão simula a escolha (limite de 5 fotos neste exemplo).',
      children: [
        PaImageGalleryField(
          label: 'Fotos',
          helper: 'JPG, PNG ou WebP.',
          items: _items,
          mainId: _mainId,
          maxItems: 5,
          messages: const ['"documento.pdf": formato não aceito.'],
          onAddPressed: () => setState(() {
            _added++;
            _items = [
              ..._items,
              PaImageItem(
                id: 'extra-$_added',
                image: MemoryImage(base64Decode(_swatches[_added % 3])),
                label: 'foto extra $_added',
              ),
            ];
            _mainId ??= _items.first.id;
          }),
          onRemove: (id) => setState(() {
            _items = _items.where((e) => e.id != id).toList();
            if (_mainId == id) {
              _mainId = _items.isEmpty ? null : _items.first.id;
            }
          }),
          onSetMain: (id) => setState(() => _mainId = id),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------- diálogo

class CatalogDialogSection extends StatelessWidget {
  const CatalogDialogSection({super.key});

  @override
  Widget build(BuildContext context) {
    return _CatalogSection(
      title: 'Diálogo de confirmação',
      note: 'showPaConfirmDialog. A primeira ação recebe o foco; Esc fecha sem escolher.',
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: PaButton(
            label: 'Abrir diálogo',
            variant: PaButtonVariant.secondary,
            onPressed: () => showPaConfirmDialog<String>(
              context,
              title: 'Sair sem salvar?',
              message: 'Você alterou o cadastro e ainda não salvou.',
              actions: const [
                PaDialogAction(
                  value: 'salvar',
                  label: 'Salvar rascunho e sair',
                  variant: PaButtonVariant.primary,
                ),
                PaDialogAction(value: 'continuar', label: 'Continuar editando'),
                PaDialogAction(
                  value: 'descartar',
                  label: 'Descartar alterações',
                  variant: PaButtonVariant.dangerText,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------- layout

class CatalogLayoutSection extends StatelessWidget {
  const CatalogLayoutSection({super.key});

  @override
  Widget build(BuildContext context) {
    return _CatalogSection(
      title: 'Layouts e pontos de quebra',
      note:
          'Compacto < ${PaBreakpoints.medium.round()} px; médio até '
          '${PaBreakpoints.expanded.round()} px; expandido a partir daí. '
          'PaAdminShell (menu lateral fixo no expandido, recolhível nos demais), '
          'PaPage e PaContentContainer ocupam a tela inteira e aparecem no app: '
          'redimensione esta janela para ver o efeito em PaContentContainer.',
      children: [
        Text(
          'Classe atual: ${context.windowSize.name}',
          style: context.pa.text.label,
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------- foto, senha, carregamento e grade

class CatalogPhotoPasswordGridSection extends StatefulWidget {
  const CatalogPhotoPasswordGridSection({super.key});

  @override
  State<CatalogPhotoPasswordGridSection> createState() =>
      _CatalogPhotoPasswordGridSectionState();
}

class _CatalogPhotoPasswordGridSectionState
    extends State<CatalogPhotoPasswordGridSection> {
  ImageProvider? _photo;
  String? _message;
  var _processing = false;

  @override
  Widget build(BuildContext context) {
    final c = context.pa.colors;
    return _CatalogSection(
      title: 'Foto única, senha, carregamento e grade',
      note:
          'PaPhotoField, PaPasswordField, PaSkeleton e PaCardGrid. O botão de '
          'foto só simula a escolha.',
      children: [
        PaPhotoField(
          label: 'Foto do animal',
          isRequired: true,
          helper: 'JPG, PNG ou WebP, até 5 MB.',
          image: _photo,
          imageLabel: 'Foto de exemplo',
          message: _message,
          isProcessing: _processing,
          onPick: () async {
            setState(() {
              _processing = true;
              _message = null;
            });
            await Future<void>.delayed(const Duration(milliseconds: 600));
            if (!mounted) return;
            setState(() {
              _processing = false;
              _photo = MemoryImage(base64Decode(_swatches[0]));
            });
          },
          onRemove: () => setState(() => _photo = null),
        ),
        const SizedBox(height: PaSpace.lg),
        Wrap(
          spacing: PaSpace.sm,
          children: [
            PaButton(
              label: 'Mostrar aviso de recusa',
              variant: PaButtonVariant.tertiary,
              onPressed: () => setState(
                () => _message =
                    '"ficha.pdf": formato não aceito. Use JPG, PNG ou WebP.',
              ),
            ),
          ],
        ),
        const SizedBox(height: PaSpace.lg),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: const PaPasswordField(label: 'Senha'),
        ),
        const SizedBox(height: PaSpace.xl),
        const Wrap(
          spacing: PaSpace.md,
          runSpacing: PaSpace.md,
          children: [
            PaStatusBadge(label: 'Novo', tone: PaBadgeTone.accent),
            SizedBox(width: 200, child: PaSkeleton(aspectRatio: 4 / 5)),
            SizedBox(width: 200, child: PaSkeleton(height: 18)),
          ],
        ),
        const SizedBox(height: PaSpace.xl),
        PaCardGrid(
          children: [
            for (var i = 1; i <= 5; i++)
              Container(
                height: 90,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: c.soft,
                  borderRadius: PaRadii.mdAll,
                ),
                child: Text('Item $i', style: context.pa.text.label),
              ),
          ],
        ),
      ],
    );
  }
}

// ------------------------------------- abas, busca, filtros, folha e rodapé

class CatalogNavigationSearchSection extends StatefulWidget {
  const CatalogNavigationSearchSection({super.key});

  @override
  State<CatalogNavigationSearchSection> createState() =>
      _CatalogNavigationSearchSectionState();
}

class _CatalogNavigationSearchSectionState
    extends State<CatalogNavigationSearchSection> {
  String _query = '';
  String? _species;

  @override
  Widget build(BuildContext context) {
    return _CatalogSection(
      title: 'Abas, busca, filtros, folha e rodapé',
      note:
          'PaPublicHeader com abas (a sem ação mostra o aviso e não é botão), '
          'PaSearchField, filtros com PaChoiceField, showPaSheet (painel de '
          'filtros do celular) e PaPublicFooter.',
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 860),
          child: PaPublicHeader(
            onBrandPressed: () {},
            tabs: [
              PaHeaderTab(label: 'Animais', selected: true, onPressed: () {}),
              const PaHeaderTab(label: 'Como ajudar', hint: 'Em breve'),
              const PaHeaderTab(label: 'Sobre a ONG', hint: 'Em breve'),
            ],
          ),
        ),
        const SizedBox(height: PaSpace.xl),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: PaSearchField(
            label: 'Buscar animal',
            hint: 'Buscar por nome, raça ou cidade',
            onChanged: (value) => setState(() => _query = value),
          ),
        ),
        const SizedBox(height: PaSpace.sm),
        Text(
          _query.isEmpty ? 'Nada digitado.' : 'Buscando por "$_query".',
          style: context.pa.text.bodySmall,
        ),
        const SizedBox(height: PaSpace.lg),
        PaChoiceField<String>(
          label: 'Espécie',
          options: const [
            PaChoiceOption(value: 'dog', label: 'Cão'),
            PaChoiceOption(value: 'cat', label: 'Gato'),
          ],
          value: _species,
          onChanged: (value) => setState(() => _species = value),
        ),
        const SizedBox(height: PaSpace.lg),
        PaButton(
          label: 'Abrir folha de filtros',
          icon: Icons.tune,
          variant: PaButtonVariant.secondary,
          onPressed: () => showPaSheet<void>(
            context,
            title: 'Filtros',
            builder: (_) =>
                const Text('O conteúdo da folha vem de quem a abre.'),
          ),
        ),
        const SizedBox(height: PaSpace.xl),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 860),
          child: const PaPublicFooter(
            title: 'Grupo ProAnimal de São Carlos',
            description: 'Proteção e adoção responsável de cães e gatos.',
            lines: ['contato@proanimal.example · (16) 90000-0000 (fictício)'],
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------- resumo e avatar

class CatalogSummaryAndAvatarSection extends StatelessWidget {
  const CatalogSummaryAndAvatarSection({super.key});

  @override
  Widget build(BuildContext context) {
    return _CatalogSection(
      title: 'Cartão-resumo, barra de proporção, campo de arquivo, avatar, caixa de marcação e contador do menu',
      note:
          'PaStatCard (rótulo e valor; lido como "rótulo: valor"), PaProportionBar '
          '(valor e porcentagem em texto; a barra só reforça), PaFileField '
          '(arquivo com nome, erro e "preparando"), PaCheckboxField, PaAvatar '
          '(iniciais; decorativo, o nome aparece ao lado) e o contador de '
          'PaNavItem.badge (aparece só acima de zero).',
      children: [
        _Row(
          label: 'PaStatCard',
          child: const Wrap(
            spacing: PaSpace.md,
            runSpacing: PaSpace.md,
            children: [
              SizedBox(
                width: 200,
                child: PaStatCard(label: 'A confirmar', value: '2'),
              ),
              SizedBox(
                width: 200,
                child: PaStatCard(
                  label: 'Recebido em dinheiro (30 dias)',
                  value: 'R\$ 380,00',
                ),
              ),
              SizedBox(
                width: 200,
                child: PaStatCard(
                  label: 'Recebido',
                  value: 'R\$ 1.630,00',
                  tone: PaStatTone.positive,
                ),
              ),
              SizedBox(
                width: 200,
                child: PaStatCard(
                  label: 'Gasto',
                  value: 'R\$ 1.530,00',
                  tone: PaStatTone.negative,
                ),
              ),
            ],
          ),
        ),
        _Row(
          label: 'PaProportionBar',
          child: const SizedBox(
            width: 360,
            child: Column(
              children: [
                PaProportionBar(
                  label: 'Eventos',
                  valueText: 'R\$ 1.250 · 77%',
                  fraction: 0.77,
                ),
                SizedBox(height: PaSpace.md),
                PaProportionBar(
                  label: 'Alimentação',
                  valueText: 'R\$ 890 · 58%',
                  fraction: 0.58,
                  tone: PaBarTone.negative,
                ),
              ],
            ),
          ),
        ),
        _Row(
          label: 'PaFileField',
          child: SizedBox(
            width: 360,
            child: Column(
              children: [
                PaFileField(
                  label: 'Comprovante (PDF ou imagem)',
                  isRequired: true,
                  helper: 'PDF de até 700 KB ou uma imagem.',
                  onPick: () {},
                ),
                const SizedBox(height: PaSpace.md),
                PaFileField(
                  label: 'Comprovante (PDF ou imagem)',
                  fileName: 'nota-fiscal.pdf',
                  onPick: () {},
                  onRemove: () {},
                ),
                const SizedBox(height: PaSpace.md),
                PaFileField(
                  label: 'Comprovante (PDF ou imagem)',
                  errorText: 'Anexe o comprovante (PDF ou imagem).',
                  onPick: () {},
                ),
                const SizedBox(height: PaSpace.md),
                PaFileField(
                  label: 'Comprovante (PDF ou imagem)',
                  isProcessing: true,
                  onPick: () {},
                ),
              ],
            ),
          ),
        ),
        _Row(
          label: 'PaCheckboxField',
          child: const SizedBox(
            width: 320,
            child: PaCheckboxField(
              label: 'Autorizo divulgar meu nome',
              value: true,
              onChanged: null,
            ),
          ),
        ),
        _Row(
          label: 'PaAvatar',
          child: const Wrap(
            spacing: PaSpace.sm,
            children: [
              PaAvatar(name: 'Ana Exemplo'),
              PaAvatar(name: 'Carlos Teste'),
              PaAvatar(name: 'Padaria Exemplo'),
              PaAvatar(name: 'Anônimo'),
            ],
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------- página inicial

class CatalogHomeSection extends StatelessWidget {
  const CatalogHomeSection({super.key});

  @override
  Widget build(BuildContext context) {
    return _CatalogSection(
      title: 'Página inicial: abertura, números, cartão numerado e rodapé com links',
      note:
          'PaHeroBand (fundo suave com formas circulares, ou patinhas com '
          'shapes: PaHeroShapes.paws; texto à esquerda e '
          'conteúdo de apoio à direita, empilhado abaixo de 1024 px), '
          'PaArchPhotoCard (foto em arco com o nome numa pílula; um só controle '
          'com onPressed), PaStatBand (faixa escura de números, lida como '
          '"rótulo: valor"), PaNumberedCard (link sem onPressed fica '
          'desabilitado) e PaPublicFooter com links (sem onPressed: texto com '
          '"Em breve").',
      children: [
        _Row(
          label: 'PaHeroBand com patinhas',
          child: SizedBox(
            width: 1100,
            child: PaHeroBand(
              shapes: PaHeroShapes.paws,
              leading: Builder(
                builder: (context) => Text(
                  'Animais que transformam lares, momentos e histórias',
                  style: context.pa.text.displaySmall,
                ),
              ),
            ),
          ),
        ),
        _Row(
          label: 'PaHeroBand + PaArchPhotoCard',
          child: SizedBox(
            width: 1100,
            child: PaHeroBand(
              leading: Builder(
                builder: (context) => Text(
                  'Resgatamos, acolhemos e damos um novo rumo à vida dos peludos',
                  style: context.pa.text.displaySmall,
                ),
              ),
              trailing: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: PaArchPhotoCard(label: 'Bolt', onPressed: () {}),
                  ),
                  const SizedBox(width: PaSpace.lg),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: PaSpace.xxxl),
                      child: PaArchPhotoCard(label: 'Thor', onPressed: () {}),
                    ),
                  ),
                  const SizedBox(width: PaSpace.lg),
                  const Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(top: PaSpace.xl),
                      child: PaArchPhotoCard(label: 'Mel'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        _Row(
          label: 'PaStatBand',
          child: const SizedBox(
            width: 1100,
            child: PaStatBand(
              items: [
                PaStatBandItem(value: '+ de 1592', label: 'animais resgatados'),
                PaStatBandItem(value: '+ de 37', label: 'gatos adotados'),
                PaStatBandItem(value: '+ de 1498', label: 'cães adotados'),
              ],
            ),
          ),
        ),
        _Row(
          label: 'PaNumberedCard',
          child: Wrap(
            spacing: PaSpace.lg,
            runSpacing: PaSpace.lg,
            children: [
              SizedBox(
                width: 320,
                child: PaNumberedCard(
                  number: '01',
                  title: 'Adote',
                  text: 'Dar um lar libera espaço para o próximo resgate.',
                  linkLabel: 'Ver animais',
                  onPressed: () {},
                ),
              ),
              const SizedBox(
                width: 320,
                child: PaNumberedCard(
                  number: '03',
                  title: 'Seja voluntário',
                  text: 'Link sem ação: desabilitado.',
                  linkLabel: 'Escolher uma área',
                ),
              ),
            ],
          ),
        ),
        _Row(
          label: 'PaPublicFooter com links',
          child: SizedBox(
            width: 1100,
            child: PaPublicFooter(
              title: 'Grupo ProAnimal de São Carlos',
              description: 'Proteção e adoção responsável de cães e gatos.',
              lines: const [
                'contato@proanimal.example · (16) 90000-0000 (fictício)',
              ],
              links: [
                PaFooterLink(label: 'Animais', onPressed: () {}),
                PaFooterLink(label: 'Sobre a ONG', onPressed: () {}),
                const PaFooterLink(label: 'Fale conosco'),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
