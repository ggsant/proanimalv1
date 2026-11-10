import 'package:flutter/material.dart';

import '../theme/pa_theme.dart';
import '../tokens/radii.dart';
import '../tokens/spacing.dart';
import 'pa_button.dart';

/// Abre uma folha inferior modal (ex.: painel de filtros no celular), com
/// título, rolagem e botão de fechar. Esc, toque fora e arrastar para baixo
/// também fecham.
///
/// O [builder] roda de novo a cada mudança de estado de quem o monta se ele
/// usar um `ListenableBuilder`; a folha em si não guarda estado.
Future<T?> showPaSheet<T>(
  BuildContext context, {
  required String title,
  required WidgetBuilder builder,
  String closeLabel = 'Fechar',
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: context.pa.colors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(PaRadii.xl)),
    ),
    builder: (sheetContext) {
      final pa = sheetContext.pa;
      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            PaSpace.lg,
            0,
            PaSpace.lg,
            PaSpace.lg,
          ),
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
              const SizedBox(height: PaSpace.lg),
              builder(sheetContext),
              const SizedBox(height: PaSpace.lg),
              PaButton(
                label: closeLabel,
                expanded: true,
                onPressed: () => Navigator.of(sheetContext).pop(),
              ),
            ],
          ),
        ),
      );
    },
  );
}
