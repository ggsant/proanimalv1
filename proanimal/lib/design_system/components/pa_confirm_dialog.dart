import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../theme/pa_theme.dart';
import '../tokens/radii.dart';
import '../tokens/sizes.dart';
import '../tokens/spacing.dart';
import 'pa_button.dart';

part 'pa_confirm_dialog.freezed.dart';

/// Ação de um diálogo de confirmação.
@freezed
abstract class PaDialogAction<T> with _$PaDialogAction<T> {
  const factory PaDialogAction({
    required T value,
    required String label,
    @Default(PaButtonVariant.secondary) PaButtonVariant variant,
  }) = _PaDialogAction<T>;
}

/// Abre um diálogo de confirmação com as [actions] empilhadas (a primeira
/// recebe o foco). Fechar pelo Esc ou fora do diálogo devolve `null`.
Future<T?> showPaConfirmDialog<T>(
  BuildContext context, {
  required String title,
  required String message,
  required List<PaDialogAction<T>> actions,
}) {
  return showDialog<T>(
    context: context,
    builder: (dialogContext) {
      final pa = dialogContext.pa;
      return Dialog(
        backgroundColor: pa.colors.surface,
        insetPadding: const EdgeInsets.all(PaSpace.lg),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(PaRadii.xl),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: PaSizes.dialogMaxWidth),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(PaSpace.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: pa.text.headline.copyWith(fontSize: 22),
                  ),
                ),
                const SizedBox(height: PaSpace.md),
                Text(message, style: pa.text.bodyLarge),
                const SizedBox(height: PaSpace.xl),
                for (var i = 0; i < actions.length; i++) ...[
                  if (i > 0) const SizedBox(height: PaSpace.sm),
                  PaButton(
                    label: actions[i].label,
                    variant: actions[i].variant,
                    expanded: true,
                    autofocus: i == 0,
                    onPressed: () =>
                        Navigator.of(dialogContext).pop(actions[i].value),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    },
  );
}
