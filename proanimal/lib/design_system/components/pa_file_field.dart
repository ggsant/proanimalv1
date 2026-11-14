import 'package:flutter/material.dart';

import '../theme/pa_theme.dart';
import '../tokens/radii.dart';
import '../tokens/sizes.dart';
import '../tokens/spacing.dart';
import 'pa_button.dart';

/// Campo de um único arquivo (ex.: comprovante): mostra o nome do arquivo
/// escolhido, o botão para escolher ou trocar, remover, ajuda, erro em texto e
/// o estado "processando".
///
/// Não sabe de onde o arquivo vem: [onPick] abre o seletor (quem usa o
/// componente implementa).
class PaFileField extends StatelessWidget {
  const PaFileField({
    super.key,
    required this.label,
    required this.onPick,
    this.onRemove,
    this.fileName,
    this.helper,
    this.errorText,
    this.isProcessing = false,
    this.isRequired = false,
    this.pickLabel = 'Escolher arquivo',
    this.replaceLabel = 'Trocar arquivo',
    this.removeLabel = 'Remover',
    this.focusNode,
  });

  final String label;
  final VoidCallback? onPick;
  final VoidCallback? onRemove;
  final String? fileName;
  final String? helper;
  final String? errorText;
  final bool isProcessing;
  final bool isRequired;
  final String pickLabel;
  final String replaceLabel;
  final String removeLabel;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    final hasError = errorText != null && errorText!.isNotEmpty;
    final hasFile = fileName != null && fileName!.isNotEmpty;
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
                    style: TextStyle(color: pa.colors.ink),
                  ),
              ],
            ),
            style: pa.text.labelSmall.copyWith(fontSize: 14),
          ),
        ),
        const SizedBox(height: PaSpace.sm - 2),
        Focus(
          focusNode: focusNode,
          skipTraversal: true,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: pa.colors.surface,
              borderRadius: PaRadii.mdAll,
              border: Border.all(
                color: hasError ? pa.colors.ink : pa.colors.line,
                width: hasError ? PaSizes.borderThin * 2 : PaSizes.borderThin,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(PaSpace.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        hasFile
                            ? Icons.description_outlined
                            : Icons.attach_file_outlined,
                        size: 20,
                        color: pa.colors.muted,
                      ),
                      const SizedBox(width: PaSpace.sm),
                      Expanded(
                        child: Semantics(
                          liveRegion: true,
                          child: Text(
                            isProcessing
                                ? 'Preparando o arquivo…'
                                : (hasFile
                                      ? fileName!
                                      : 'Nenhum arquivo escolhido'),
                            overflow: TextOverflow.ellipsis,
                            style: hasFile ? pa.text.label : pa.text.bodySmall,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: PaSpace.sm),
                  Wrap(
                    spacing: PaSpace.sm,
                    runSpacing: PaSpace.sm,
                    children: [
                      PaButton(
                        label: hasFile ? replaceLabel : pickLabel,
                        icon: Icons.upload_file_outlined,
                        variant: PaButtonVariant.secondary,
                        dense: true,
                        isLoading: isProcessing,
                        loadingLabel: 'Preparando…',
                        onPressed: isProcessing ? null : onPick,
                      ),
                      if (hasFile && onRemove != null)
                        PaButton(
                          label: removeLabel,
                          variant: PaButtonVariant.tertiary,
                          dense: true,
                          onPressed: isProcessing ? null : onRemove,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        if (helper != null && !hasError) ...[
          const SizedBox(height: PaSpace.xs),
          Text(helper!, style: pa.text.bodySmall),
        ],
        if (hasError) ...[
          const SizedBox(height: PaSpace.xs),
          Semantics(
            liveRegion: true,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.error_outline, size: 18, color: pa.colors.ink),
                const SizedBox(width: PaSpace.xs),
                Expanded(child: Text(errorText!, style: pa.text.bodySmall)),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
