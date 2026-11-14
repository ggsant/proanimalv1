import 'package:flutter/material.dart';

import '../theme/pa_theme.dart';
import '../tokens/colors.dart';

/// Círculo com as iniciais de um nome (ex.: "Marcos Teixeira" → "MT"). A cor
/// de fundo vem do nome, sempre a mesma para o mesmo nome. É decorativo: o
/// nome já aparece em texto ao lado.
class PaAvatar extends StatelessWidget {
  const PaAvatar({super.key, required this.name, this.size = 40});

  final String name;
  final double size;

  /// Primeira letra do primeiro e do último nome, em maiúsculas.
  static String initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    if (parts.isEmpty) return '?';
    final first = parts.first.characters.first;
    if (parts.length == 1) return first.toUpperCase();
    return (first + parts.last.characters.first).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    final palette = <(Color, Color)>[
      (PaColors.successSoft, PaColors.onSuccessSoft),
      (PaColors.infoSoft, PaColors.onInfoSoft),
      (PaColors.warningSoft, PaColors.onWarningSoft),
      (PaColors.dangerSoft, PaColors.onDangerSoft),
      (pa.colors.soft, pa.colors.onSoft),
    ];
    final index = name.runes.fold<int>(0, (sum, r) => sum + r) % palette.length;
    final (background, foreground) = palette[index];
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: background, shape: BoxShape.circle),
        child: Text(
          initials(name),
          style: pa.text.labelSmall.copyWith(color: foreground),
        ),
      ),
    );
  }
}
