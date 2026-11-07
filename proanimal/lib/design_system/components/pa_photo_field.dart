import 'package:flutter/material.dart';

import '../theme/pa_theme.dart';
import '../tokens/colors.dart';
import '../tokens/radii.dart';
import '../tokens/sizes.dart';
import '../tokens/spacing.dart';
import 'pa_banner.dart';
import 'pa_button.dart';

/// Campo de uma única foto: prévia, botão para escolher ou trocar, remover,
/// aviso quando o arquivo é recusado e estado "processando".
///
/// Não sabe de onde a imagem vem: [onPick] abre o seletor (quem usa o
/// componente implementa).
class PaPhotoField extends StatelessWidget {
  const PaPhotoField({
    super.key,
    required this.label,
    required this.onPick,
    this.onRemove,
    this.image,
    this.imageLabel,
    this.helper,
    this.message,
    this.errorText,
    this.isProcessing = false,
    this.isRequired = false,
    this.pickLabel = 'Escolher foto',
    this.replaceLabel = 'Trocar foto',
    this.removeLabel = 'Remover foto',
  });

  final String label;
  final VoidCallback onPick;
  final VoidCallback? onRemove;
  final ImageProvider? image;

  /// Descrição da foto para leitores de tela.
  final String? imageLabel;
  final String? helper;

  /// Aviso de arquivo recusado ou falha ao processar.
  final String? message;
  final String? errorText;
  final bool isProcessing;
  final bool isRequired;
  final String pickLabel;
  final String replaceLabel;
  final String removeLabel;

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    final hasError = errorText != null && errorText!.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: Text.rich(
            TextSpan(
              text: label,
              children: [
                if (isRequired)
                  TextSpan(
                    text: ' *',
                    style: TextStyle(color: pa.colors.accentText),
                  ),
              ],
            ),
            style: pa.text.labelSmall.copyWith(fontSize: 14),
          ),
        ),
        if (helper != null) ...[
          const SizedBox(height: PaSpace.xs),
          Text(helper!, style: pa.text.caption),
        ],
        const SizedBox(height: PaSpace.md),
        Wrap(
          spacing: PaSpace.lg,
          runSpacing: PaSpace.md,
          crossAxisAlignment: WrapCrossAlignment.end,
          children: [
            _Preview(image: image, label: imageLabel, hasError: hasError),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                PaButton(
                  label: image == null ? pickLabel : replaceLabel,
                  icon: Icons.add_photo_alternate_outlined,
                  variant: PaButtonVariant.secondary,
                  isLoading: isProcessing,
                  loadingLabel: 'Processando foto…',
                  onPressed: onPick,
                ),
                if (image != null && onRemove != null) ...[
                  const SizedBox(height: PaSpace.sm),
                  PaButton(
                    label: removeLabel,
                    icon: Icons.delete_outline,
                    variant: PaButtonVariant.dangerText,
                    onPressed: isProcessing ? null : onRemove,
                    disabledReason: isProcessing
                        ? 'Aguarde o processamento da foto.'
                        : null,
                  ),
                ],
              ],
            ),
          ],
        ),
        if (message != null) ...[
          const SizedBox(height: PaSpace.md),
          PaBanner(
            tone: PaTone.error,
            title: 'Foto não adicionada.',
            message: message!,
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
      ],
    );
  }
}

class _Preview extends StatelessWidget {
  const _Preview({
    required this.image,
    required this.label,
    required this.hasError,
  });

  final ImageProvider? image;
  final String? label;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    return Semantics(
      image: true,
      label: image == null
          ? 'Nenhuma foto escolhida'
          : (label ?? 'Foto do animal'),
      excludeSemantics: true,
      child: SizedBox(
        width: 160,
        child: AspectRatio(
          aspectRatio: 4 / 5,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: PaColors.placeholder,
              borderRadius: PaRadii.mdAll,
              border: Border.all(
                color: hasError ? PaColors.danger : pa.colors.line,
                width: hasError ? PaSizes.borderStrong : PaSizes.borderThin,
              ),
            ),
            child: ClipRRect(
              borderRadius: PaRadii.mdAll,
              child: image == null
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.image_outlined,
                            size: PaSizes.iconLg,
                            color: pa.colors.muted,
                          ),
                          const SizedBox(height: PaSpace.xs),
                          Text('Sem foto', style: pa.text.caption),
                        ],
                      ),
                    )
                  : Image(
                      image: image!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stack) => Center(
                        child: Icon(
                          Icons.broken_image_outlined,
                          color: pa.colors.muted,
                        ),
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
