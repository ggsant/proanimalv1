import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../design_system/design_system.dart';
import '../../../shared/app_clock.dart';
import '../../../shared/formatters.dart';
import '../../../shared/load_state.dart';
import '../../about/about_content.dart';
import '../../about/state/external_link_opener.dart';
import '../../about/widgets/about_sections.dart';
import '../../home/public_info.dart';
import '../../animals/models/animal.dart';
import '../../animals/state/published_animals_controller.dart';
import '../../finance/state/receipt_picker.dart';
import '../../finance/state/receipt_processor.dart';
import '../../home/public_page_scaffold.dart';
import '../data/donation_repository.dart';
import '../models/donation_limits.dart';
import '../models/donation_need.dart';
import '../models/donation_status.dart';
import '../models/donation_type.dart';
import '../state/donation_catalog_controller.dart';
import '../state/donation_form_controller.dart';
import '../widgets/donation_form_dialog.dart';

/// Página pública "Como ajudar" (`/como-ajudar`): doar em dinheiro (avisar um
/// Pix feito fora do site), doar materiais e outras formas de ajudar. Sem
/// login. O site não processa pagamento (ver ADR 0011).
class HowToHelpPage extends StatefulWidget {
  const HowToHelpPage({
    super.key,
    this.volunteerAreas = AboutContent.volunteerAreas,
  });

  /// Áreas de voluntariado (os testes entregam áreas próprias).
  final List<VolunteerArea> volunteerAreas;

  @override
  State<HowToHelpPage> createState() => _HowToHelpPageState();
}

class _HowToHelpPageState extends State<HowToHelpPage> {
  final _moneyKey = GlobalKey();
  int? _amountCents;
  bool _otherAmount = false;

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _goToMoney() {
    final target = _moneyKey.currentContext;
    if (target == null) return;
    Scrollable.ensureVisible(
      target,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  Future<void> _copyPixKey() async {
    await Clipboard.setData(
      const ClipboardData(text: DonationConstants.pixKey),
    );
    _snack('Chave copiada.');
  }

  Future<void> _noticePix() async {
    final sent = await showDialog<bool>(
      context: context,
      builder: (_) => DonationFormDialog(
        controller: DonationFormController(
          context.read<DonationRepository>(),
          receiptPicker: context.read<ReceiptPicker>(),
          receiptProcessor: context.read<ReceiptProcessor>(),
          origin: DonationOrigin.public,
          type: DonationType.money,
          initialAmountCents: _otherAmount ? null : _amountCents,
          clock: context.read<AppClock>(),
        ),
        title: 'Avisar a equipe do Pix',
        description:
            'Faça o Pix para a chave da página e informe o valor. A doação '
            'fica pendente até a equipe confirmar o recebimento.',
        submitLabel: 'Enviar aviso',
      ),
    );
    if (sent == true) _snack(DonationTexts.sent);
  }

  Future<void> _noticeMaterials({String? item}) async {
    final catalog = context.read<DonationCatalogController>();
    final sent = await showDialog<bool>(
      context: context,
      builder: (_) => DonationFormDialog(
        controller: DonationFormController(
          context.read<DonationRepository>(),
          receiptPicker: context.read<ReceiptPicker>(),
          receiptProcessor: context.read<ReceiptProcessor>(),
          origin: DonationOrigin.public,
          type: DonationType.materials,
          deliveryOptions: catalog.deliveryOptions,
          itemOptions: [for (final n in catalog.needs) n.name],
          initialItem: item,
          clock: context.read<AppClock>(),
        ),
        title: 'Doar materiais',
        description:
            'Diga o que você quer doar. A equipe entra em contato para '
            'combinar a entrega.',
        submitLabel: 'Enviar aviso',
      ),
    );
    if (sent == true) _snack(DonationTexts.sent);
  }

  @override
  Widget build(BuildContext context) {
    final size = context.windowSize;
    final wide = size == PaWindowSize.expanded;
    final catalog = context.watch<DonationCatalogController>();

    final money = KeyedSubtree(
      key: _moneyKey,
      child: _MoneyCard(
        amountCents: _amountCents,
        otherAmount: _otherAmount,
        onAmount: (cents) => setState(() {
          _amountCents = cents;
          _otherAmount = false;
        }),
        onOther: () => setState(() {
          _amountCents = null;
          _otherAmount = true;
        }),
        onCopy: _copyPixKey,
        onNotice: _noticePix,
      ),
    );
    final materials = _MaterialsCard(
      catalog: catalog,
      onDonate: (need) => _noticeMaterials(item: need.name),
      onOther: _noticeMaterials,
      fill: wide,
    );

    return PublicPageScaffold(
      current: PublicTab.howToHelp,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _HelpHero(
            animals: context.watch<PublishedAnimalsController>(),
            onDonate: _goToMoney,
          ),
          PaContentContainer(
            maxWidth: PaBreakpoints.publicContentMaxWidth,
            verticalPadding: PaSpace.xxl,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (wide)
                  // Os dois cartões ficam com a mesma altura.
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: money),
                        const SizedBox(width: PaSpace.lg),
                        Expanded(child: materials),
                      ],
                    ),
                  )
                else ...[
                  money,
                  const SizedBox(height: PaSpace.lg),
                  materials,
                ],
                const SizedBox(height: PaSpace.xl),
                _OtherWays(wide: wide),
                const SizedBox(height: PaSpace.xl),
                AboutVolunteer(areas: widget.volunteerAreas),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Abertura da página: faixa suave com o destaque da ONG, uma frase de
/// acolhimento e a foto de um animal Disponível (some se não houver nenhum).
class _HelpHero extends StatelessWidget {
  const _HelpHero({required this.animals, required this.onDonate});

  final PublishedAnimalsController animals;
  final VoidCallback onDonate;

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    final compact = context.windowSize == PaWindowSize.compact;
    final Animal? animal = animals.featured.firstOrNull;
    final Widget? photo = switch (animals.state) {
      LoadStateLoading<List<Animal>>() => const PaSkeleton(
        aspectRatio: 3 / 4,
        radius: PaRadii.xl,
      ),
      _ when animal != null => PaArchPhotoCard(
        label: animal.name,
        image: animal.photo == null ? null : MemoryImage(animal.photo!.bytes),
        onPressed: () => context.go('/animais/${animal.id}'),
      ),
      _ => null,
    };
    return PaHeroBand(
      shapes: PaHeroShapes.paws,
      leading: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: pa.colors.surface,
              borderRadius: PaRadii.pillAll,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: PaSpace.lg,
                vertical: PaSpace.sm,
              ),
              child: Semantics(
                header: true,
                child: Text('Como ajudar', style: pa.text.label),
              ),
            ),
          ),
          const SizedBox(height: PaSpace.xl),
          Text(
            'Animais que transformam lares, momentos e histórias',
            style: (compact ? pa.text.displaySmall : pa.text.displayLarge)
                .copyWith(color: pa.colors.onSoft),
          ),
          const SizedBox(height: PaSpace.lg),
          Text(
            'O Grupo ProAnimal vive de doações e trabalho voluntário. Escolha '
            'como contribuir: cada gesto ajuda um animal a recomeçar. Todo '
            'valor recebido aparece na prestação de contas.',
            style: pa.text.bodyLarge.copyWith(color: pa.colors.onSoft),
          ),
          const SizedBox(height: PaSpace.xl),
          Wrap(
            spacing: PaSpace.md,
            runSpacing: PaSpace.md,
            children: [
              PaButton(label: 'Quero doar agora', onPressed: onDonate),
              PaButton(
                label: 'Ver prestação de contas',
                variant: PaButtonVariant.secondary,
                onPressed: () => context.go('/prestacao-de-contas'),
              ),
            ],
          ),
        ],
      ),
      trailing: photo == null
          ? null
          : Align(
              alignment: Alignment.center,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: _heroPhotoMaxWidth),
                child: photo,
              ),
            ),
    );
  }
}

/// Largura máxima da foto do animal na abertura.
const double _heroPhotoMaxWidth = 300;

/// Cartão branco com título (base dos dois blocos de doação).
class _Panel extends StatelessWidget {
  const _Panel({
    required this.title,
    required this.children,
    this.highlighted = false,
  });

  /// Destaque (usado em "Doe em dinheiro"): borda de acento mais grossa.
  final bool highlighted;
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: pa.colors.surface,
        borderRadius: PaRadii.lgAll,
        border: Border.all(
          color: highlighted ? pa.colors.accent : pa.colors.line,
          width: highlighted ? 2 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(PaSpace.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(title, style: pa.text.headline),
            ),
            const SizedBox(height: PaSpace.sm),
            ...children,
          ],
        ),
      ),
    );
  }
}

/// Lado do QR Code do Pix (sobre a superfície clara).
const double _pixQrSize = 200;

class _MoneyCard extends StatelessWidget {
  const _MoneyCard({
    required this.amountCents,
    required this.otherAmount,
    required this.onAmount,
    required this.onOther,
    required this.onCopy,
    required this.onNotice,
  });

  final int? amountCents;
  final bool otherAmount;
  final ValueChanged<int> onAmount;
  final VoidCallback onOther;
  final VoidCallback onCopy;
  final VoidCallback onNotice;

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    return _Panel(
      title: 'Doe em dinheiro',
      highlighted: true,
      children: [
        Text(
          'Qualquer valor faz diferença! Sua doação ajuda a cuidar, tratar e '
          'dar um novo lar aos animais resgatados.',
          style: pa.text.bodyLarge,
        ),
        const SizedBox(height: PaSpace.sm),
        Text(
          'É simples: escolha um valor, faça o Pix e avise a equipe. Assim '
          'confirmamos o recebimento e registramos na prestação de contas.',
          style: pa.text.body.copyWith(color: pa.colors.muted),
        ),
        const SizedBox(height: PaSpace.lg),
        Text('Escolha um valor para ajudar', style: pa.text.subtitle),
        const SizedBox(height: PaSpace.sm),
        Wrap(
          spacing: PaSpace.sm,
          runSpacing: PaSpace.sm,
          children: [
            for (final cents in DonationConstants.suggestedAmountsCents)
              PaChoiceChip(
                label: formatBrl(cents).replaceAll(',00', ''),
                selected: !otherAmount && amountCents == cents,
                onPressed: () => onAmount(cents),
              ),
            PaChoiceChip(
              label: 'Outro valor',
              selected: otherAmount,
              onPressed: onOther,
            ),
          ],
        ),
        const SizedBox(height: PaSpace.lg),
        DecoratedBox(
          decoration: BoxDecoration(
            color: pa.colors.tint,
            borderRadius: PaRadii.mdAll,
            border: Border.all(color: pa.colors.tintLine),
          ),
          child: Padding(
            padding: const EdgeInsets.all(PaSpace.md),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: PaSpace.sm,
              runSpacing: PaSpace.sm,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Chave Pix (e-mail)', style: pa.text.caption),
                    SelectableText(
                      DonationConstants.pixKey,
                      style: pa.text.label,
                    ),
                  ],
                ),
                PaButton(
                  label: 'Copiar chave',
                  variant: PaButtonVariant.secondary,
                  dense: true,
                  onPressed: onCopy,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: PaSpace.lg),
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Abra o aplicativo do seu banco e escaneie o QR code para '
                'ajudar na causa animal',
                style: pa.text.label,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: PaSpace.xs),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: pa.colors.surface,
                  borderRadius: PaRadii.mdAll,
                  border: Border.all(color: pa.colors.tintLine),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(PaSpace.sm),
                  child: Image.asset(
                    DonationConstants.pixQrAsset,
                    width: _pixQrSize,
                    height: _pixQrSize,
                    semanticLabel: 'QR Code do Pix do Grupo ProAnimal',
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: PaSpace.lg),
        PaButton(
          label: 'Já fiz o Pix, avisar a equipe',
          expanded: true,
          onPressed: onNotice,
        ),
        const SizedBox(height: PaSpace.md),
        Align(
          alignment: Alignment.centerLeft,
          child: PaButton(
            label: 'Ver como o dinheiro é usado',
            variant: PaButtonVariant.tertiary,
            dense: true,
            onPressed: () => context.go('/prestacao-de-contas'),
          ),
        ),
      ],
    );
  }
}

PaBadgeTone _needTone(NeedStatus status) => switch (status) {
  NeedStatus.urgent => PaBadgeTone.error,
  NeedStatus.low => PaBadgeTone.warning,
  NeedStatus.needed => PaBadgeTone.accent,
  NeedStatus.inStock => PaBadgeTone.success,
};

class _MaterialsCard extends StatelessWidget {
  const _MaterialsCard({
    required this.catalog,
    required this.onDonate,
    required this.onOther,
    required this.fill,
  });

  /// No layout largo, onde o cartão tem a altura do vizinho: a lista de
  /// itens ocupa o espaço que sobra e o botão fica na base.
  final bool fill;
  final DonationCatalogController catalog;
  final ValueChanged<DonationNeed> onDonate;
  final VoidCallback onOther;

  Widget _needRow(List<DonationNeed> featured, int i) => _NeedRow(
    need: featured[i],
    first: i == 0,
    onDonate: () => onDonate(featured[i]),
  );

  /// Lista de itens. Com [fill], preenche a altura do cartão (os itens
  /// dividem o espaço por igual); nos demais estados, empurra o botão para a
  /// base.
  List<Widget> _section(PaTheme pa, List<DonationNeed> featured) {
    final content = switch (catalog.needsState) {
      LoadStateLoading<List<DonationNeed>>() => Semantics(
        label: 'Carregando itens',
        liveRegion: true,
        child: const PaSkeleton(height: 120, radius: PaRadii.md),
      ),
      LoadStateError<List<DonationNeed>>() => PaBanner(
        tone: PaTone.error,
        message: 'Não foi possível carregar a lista de itens.',
        action: PaButton(
          label: 'Tentar novamente',
          variant: PaButtonVariant.secondary,
          onPressed: catalog.start,
        ),
      ),
      LoadStateData<List<DonationNeed>>() when catalog.needs.isEmpty =>
        const PaBanner(
          tone: PaTone.info,
          message:
              'A ONG ainda não informou os materiais de que precisa. '
              'Volte em breve.',
        ),
      LoadStateData<List<DonationNeed>>() => DecoratedBox(
        decoration: BoxDecoration(
          border: Border.all(color: pa.colors.line),
          borderRadius: PaRadii.mdAll,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < featured.length; i++)
              fill
                  ? Expanded(child: _needRow(featured, i))
                  : _needRow(featured, i),
          ],
        ),
      ),
    };
    if (!fill) return [content];
    final hasList =
        catalog.needsState is LoadStateData<List<DonationNeed>> &&
        catalog.needs.isNotEmpty;
    return [
      hasList ? Expanded(child: content) : content,
      if (!hasList) const Spacer(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    final featured = catalog.featuredNeeds;
    return _Panel(
      title: 'Doe materiais',
      children: [
        Text(
          'Estes itens fazem falta agora. Escolha um para combinar a entrega '
          'com a equipe.',
          style: pa.text.body,
        ),
        const SizedBox(height: PaSpace.lg),
        ..._section(pa, featured),
        const SizedBox(height: PaSpace.lg),
        PaButton(
          label: 'Doar outro material',
          expanded: true,
          onPressed: catalog.needs.isEmpty ? null : onOther,
          disabledReason: 'Ainda não há itens cadastrados.',
        ),
      ],
    );
  }
}

class _NeedRow extends StatelessWidget {
  const _NeedRow({
    required this.need,
    required this.first,
    required this.onDonate,
  });

  final DonationNeed need;
  final bool first;
  final VoidCallback onDonate;

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: first ? null : Border(top: BorderSide(color: pa.colors.line)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: PaSpace.md,
          vertical: PaSpace.sm,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(need.name, style: pa.text.label),
                  const SizedBox(height: PaSpace.xs),
                  PaStatusBadge(
                    label: need.status.label,
                    tone: _needTone(need.status),
                  ),
                ],
              ),
            ),
            const SizedBox(width: PaSpace.sm),
            PaButton(
              label: 'Quero doar',
              variant: PaButtonVariant.secondary,
              dense: true,
              onPressed: onDonate,
            ),
          ],
        ),
      ),
    );
  }
}

class _OtherWays extends StatelessWidget {
  const _OtherWays({required this.wide});

  final bool wide;

  @override
  Widget build(BuildContext context) {
    final cards = [
      _InfoCard(
        title: 'Sobre a ONG',
        icon: Icons.info_outline,
        text:
            'Conheça a nossa história, os números e como o seu apoio muda a '
            'vida dos animais.',
        action: PaButton(
          label: 'Conhecer a ONG',
          dense: true,
          onPressed: () => context.go('/sobre'),
        ),
      ),
      _InfoCard(
        title: 'Adote',
        icon: Icons.pets,
        text:
            'Dar um lar libera espaço para o próximo resgate. Veja quem está '
            'esperando.',
        action: PaButton(
          label: 'Ver animais',
          dense: true,
          onPressed: () => context.go('/'),
        ),
      ),
      _InfoCard(
        title: 'Divulgue',
        icon: Icons.campaign_outlined,
        text:
            'Compartilhe os animais e esta página com amigos e na vizinhança. '
            'Siga o Grupo ProAnimal nas redes sociais.',
        action: Wrap(
          spacing: PaSpace.sm,
          runSpacing: PaSpace.sm,
          children: [
            PaButton(
              label: 'Instagram',
              dense: true,
              onPressed: () => context.read<ExternalLinkOpener>().open(
                PublicInfo.instagramUrl,
              ),
            ),
            PaButton(
              label: 'Facebook',
              dense: true,
              onPressed: () => context.read<ExternalLinkOpener>().open(
                PublicInfo.facebookUrl,
              ),
            ),
          ],
        ),
      ),
    ];
    if (wide) {
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < cards.length; i++) ...[
              if (i > 0) const SizedBox(width: PaSpace.lg),
              Expanded(child: cards[i]),
            ],
          ],
        ),
      );
    }
    return Column(
      children: [
        for (var i = 0; i < cards.length; i++) ...[
          if (i > 0) const SizedBox(height: PaSpace.md),
          SizedBox(width: double.infinity, child: cards[i]),
        ],
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.title,
    required this.icon,
    required this.text,
    required this.action,
  });

  final String title;
  final IconData icon;
  final String text;
  final Widget action;

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: pa.colors.soft,
        borderRadius: PaRadii.lgAll,
      ),
      child: Padding(
        padding: const EdgeInsets.all(PaSpace.lg),
        // Título e texto no alto; a ação sempre na base do cartão.
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    ExcludeSemantics(
                      child: Icon(icon, color: pa.colors.onSoft),
                    ),
                    const SizedBox(width: PaSpace.sm),
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(
                          title,
                          style: pa.text.title.copyWith(
                            color: pa.colors.onSoft,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: PaSpace.sm),
                Text(
                  text,
                  style: pa.text.body.copyWith(color: pa.colors.onSoft),
                ),
              ],
            ),
            const SizedBox(height: PaSpace.md),
            action,
          ],
        ),
      ),
    );
  }
}
