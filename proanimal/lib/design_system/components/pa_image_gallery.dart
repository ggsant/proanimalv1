import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../theme/pa_theme.dart';
import '../tokens/colors.dart';
import '../tokens/radii.dart';
import '../tokens/sizes.dart';
import '../tokens/spacing.dart';
import 'pa_banner.dart';
import 'pa_button.dart';
import 'pa_icon_button.dart';
import 'pa_status_badge.dart';

part 'pa_image_gallery.freezed.dart';

/// Imagem exibida na galeria.
@freezed
abstract class PaImageItem with _$PaImageItem {
  const factory PaImageItem({
    required String id,
    required ImageProvider image,

    /// Nome para identificar a foto em dicas e leitura de tela.
    required String label,
  }) = _PaImageItem;
}

/// Seleção e prévia de imagens: botão para escolher, avisos de erro, grade de
/// prévias com imagem principal e remoção.
///
/// Não sabe de onde as imagens vêm: [onAddPressed] abre o seletor do
/// dispositivo (implementado por quem usa o componente).
class PaImageGalleryField extends StatelessWidget {
  const PaImageGalleryField({
    super.key,
    required this.label,
    required this.items,
    required this.mainId,
    required this.onAddPressed,
    required this.onRemove,
    required this.onSetMain,
    this.helper,
    this.messages = const [],
    this.errorText,
    this.maxItems,
    this.addLabel = 'Escolher fotos',
    this.mainLabel = 'Principal',
  });

  final String label;
  final String? helper;
  final List<PaImageItem> items;
  final String? mainId;
  final VoidCallback onAddPressed;
  final ValueChanged<String> onRemove;
  final ValueChanged<String> onSetMain;

  /// Avisos de arquivos recusados (um por linha).
  final List<String> messages;
  final String? errorText;
  final int? maxItems;
  final String addLabel;
  final String mainLabel;

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    final full = maxItems != null && items.length >= maxItems!;
    final hasError = errorText != null && errorText!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: pa.text.labelSmall.copyWith(fontSize: 14)),
        if (helper != null) ...[
          const SizedBox(height: PaSpace.xs),
          Text(helper!, style: pa.text.caption),
        ],
        const SizedBox(height: PaSpace.md),
        Align(
          alignment: Alignment.centerLeft,
          child: PaButton(
            label: addLabel,
            icon: Icons.add_photo_alternate_outlined,
            variant: PaButtonVariant.secondary,
            onPressed: full ? null : onAddPressed,
            disabledReason: full ? 'Limite de $maxItems fotos atingido.' : null,
          ),
        ),
        if (full)
          Padding(
            padding: const EdgeInsets.only(top: PaSpace.sm),
            child: Text(
              'Limite de $maxItems fotos atingido. Remova uma foto para adicionar outra.',
              style: pa.text.caption,
            ),
          ),
        if (messages.isNotEmpty) ...[
          const SizedBox(height: PaSpace.md),
          PaBanner(
            tone: PaTone.error,
            title: messages.length == 1
                ? 'Foto não adicionada.'
                : 'Algumas fotos não foram adicionadas.',
            message: messages.join(' '),
          ),
        ],
        if (hasError)
          Padding(
            padding: const EdgeInsets.only(top: PaSpace.sm),
            child: Semantics(
              liveRegion: true,
              child: Row(
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: PaSizes.iconSm,
                    color: PaColors.danger,
                  ),
                  const SizedBox(width: PaSpace.xs + 2),
                  Expanded(
                    child: Text(
                      errorText!,
                      style: pa.text.labelSmall.copyWith(
                        color: PaColors.danger,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        if (items.isNotEmpty) ...[
          const SizedBox(height: PaSpace.lg),
          Text(
            'A imagem principal é a que representa o animal nas listas.',
            style: pa.text.caption,
          ),
          const SizedBox(height: PaSpace.md),
          LayoutBuilder(
            builder: (context, constraints) {
              const gap = PaSpace.md;
              final columns =
                  (constraints.maxWidth / (PaSizes.photoTileMinWidth + gap))
                      .floor()
                      .clamp(2, 6);
              final tileWidth =
                  (constraints.maxWidth - gap * (columns - 1)) / columns;
              return Wrap(
                spacing: gap,
                runSpacing: PaSpace.lg,
                children: [
                  for (var i = 0; i < items.length; i++)
                    SizedBox(
                      width: tileWidth,
                      child: _Tile(
                        index: i,
                        total: items.length,
                        item: items[i],
                        isMain: items[i].id == mainId,
                        mainLabel: mainLabel,
                        onRemove: () => onRemove(items[i].id),
                        onSetMain: () => onSetMain(items[i].id),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.index,
    required this.total,
    required this.item,
    required this.isMain,
    required this.mainLabel,
    required this.onRemove,
    required this.onSetMain,
  });

  final int index;
  final int total;
  final PaImageItem item;
  final bool isMain;
  final String mainLabel;
  final VoidCallback onRemove;
  final VoidCallback onSetMain;

  @override
  Widget build(BuildContext context) {
    final c = context.pa.colors;
    final position = 'Foto ${index + 1} de $total';
    return Semantics(
      container: true,
      label: isMain ? '$position, imagem principal' : position,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                borderRadius: PaRadii.mdAll,
                border: Border.all(
                  color: isMain ? c.primary : Colors.transparent,
                  width: PaSizes.focusRing,
                ),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: PaRadii.mdAll,
                    child: Image(
                      image: item.image,
                      fit: BoxFit.cover,
                      excludeFromSemantics: true,
                      errorBuilder: (context, error, stackTrace) => ColoredBox(
                        color: PaColors.placeholder,
                        child: Icon(
                          Icons.broken_image_outlined,
                          color: c.muted,
                        ),
                      ),
                    ),
                  ),
                  if (isMain)
                    Positioned(
                      left: PaSpace.sm - 2,
                      top: PaSpace.sm - 2,
                      child: PaStatusBadge(
                        label: mainLabel,
                        tone: PaBadgeTone.brandStrong,
                        icon: Icons.star_rounded,
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: PaSpace.sm - 2),
          Row(
            children: [
              Expanded(
                child: isMain
                    ? Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: PaSpace.sm,
                        ),
                        child: Text(
                          'Imagem principal',
                          style: context.pa.text.caption.copyWith(
                            color: c.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      )
                    : PaButton(
                        label: 'Tornar principal',
                        variant: PaButtonVariant.secondary,
                        onPressed: onSetMain,
                      ),
              ),
              const SizedBox(width: PaSpace.xs),
              PaIconButton(
                icon: Icons.close,
                tooltip: 'Remover ${item.label}',
                tone: PaIconButtonTone.danger,
                onPressed: onRemove,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
