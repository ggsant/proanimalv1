import 'package:flutter/material.dart';

import '../theme/pa_theme.dart';
import '../tokens/colors.dart';
import '../tokens/radii.dart';
import '../tokens/sizes.dart';
import '../tokens/spacing.dart';

enum PaTone { info, success, warning, error }

({Color bg, Color fg, Color line, IconData icon}) _toneStyle(PaTone tone) =>
    switch (tone) {
      PaTone.info => (
        bg: PaColors.infoSoft,
        fg: PaColors.onInfoSoft,
        line: const Color(0xFFB6CCDE),
        icon: Icons.info_outline,
      ),
      PaTone.success => (
        bg: PaColors.successSoft,
        fg: PaColors.onSuccessSoft,
        line: const Color(0xFFA9CDB8),
        icon: Icons.check_circle_outline,
      ),
      PaTone.warning => (
        bg: PaColors.warningSoft,
        fg: PaColors.onWarningSoft,
        line: PaColors.warning,
        icon: Icons.warning_amber_rounded,
      ),
      PaTone.error => (
        bg: PaColors.dangerSoft,
        fg: PaColors.onDangerSoft,
        line: PaColors.dangerLine,
        icon: Icons.error_outline,
      ),
    };

/// Mensagem em destaque dentro da página (informação, sucesso, alerta ou
/// erro). Sempre tem ícone e texto; erros são anunciados por leitores de tela.
class PaBanner extends StatelessWidget {
  const PaBanner({
    super.key,
    required this.message,
    this.tone = PaTone.info,
    this.title,
    this.action,
  });

  final String message;
  final PaTone tone;
  final String? title;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    final s = _toneStyle(tone);
    final textStyle = pa.text.body.copyWith(color: s.fg);
    return Semantics(
      liveRegion: tone == PaTone.error || tone == PaTone.warning,
      container: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: s.bg,
          borderRadius: PaRadii.mdAll,
          border: Border.all(color: s.line),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: PaSpace.lg,
            vertical: PaSpace.md + 2,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(s.icon, size: PaSizes.iconMd - 2, color: s.fg),
              const SizedBox(width: PaSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text.rich(
                      TextSpan(
                        children: [
                          if (title != null)
                            TextSpan(
                              text: '$title ',
                              style: textStyle.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          TextSpan(text: message),
                        ],
                      ),
                      style: textStyle,
                    ),
                    if (action != null)
                      Padding(
                        padding: const EdgeInsets.only(top: PaSpace.sm),
                        child: action,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Mostra uma mensagem temporária na base da tela, com ícone e, se houver,
/// uma ação.
void showPaSnackBar(
  BuildContext context,
  String message, {
  PaTone tone = PaTone.success,
  String? actionLabel,
  VoidCallback? onAction,
}) {
  final pa = context.pa;
  final s = _toneStyle(tone);
  // Em telas largas a mensagem fica estreita e centralizada, para não cobrir o
  // menu lateral nem os botões da base.
  final wide = MediaQuery.sizeOf(context).width >= 600;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        width: wide ? 480 : null,
        backgroundColor: const Color(0xFF241913),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(PaRadii.md + 2),
        ),
        duration: const Duration(seconds: 5),
        content: Row(
          children: [
            Icon(s.icon, color: Colors.white, size: PaSizes.iconMd - 2),
            const SizedBox(width: PaSpace.md),
            Expanded(
              child: Text(
                message,
                style: pa.text.body.copyWith(color: Colors.white),
              ),
            ),
          ],
        ),
        action: actionLabel == null
            ? null
            : SnackBarAction(
                label: actionLabel,
                textColor: pa.colors.soft,
                onPressed: onAction ?? () {},
              ),
      ),
    );
}
