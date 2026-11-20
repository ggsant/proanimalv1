import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../layout/pa_responsive.dart';
import '../theme/pa_theme.dart';
import '../tokens/breakpoints.dart';
import '../tokens/spacing.dart';

part 'pa_stat_band.freezed.dart';

/// Um número da faixa (ex.: valor "+ de 37" e rótulo "gatos adotados").
@freezed
abstract class PaStatBandItem with _$PaStatBandItem {
  const factory PaStatBandItem({required String value, required String label}) =
      _PaStatBandItem;
}

/// Faixa escura em largura total com números grandes lado a lado (empilhados
/// no celular). Cada número é lido como uma frase só ("gatos adotados: + de
/// 37").
class PaStatBand extends StatelessWidget {
  const PaStatBand({super.key, required this.items});

  final List<PaStatBandItem> items;

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    final compact = context.windowSize == PaWindowSize.compact;
    final tiles = [
      for (final item in items)
        Semantics(
          container: true,
          label: '${item.label}: ${item.value}',
          excludeSemantics: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.value,
                style: (compact ? pa.text.displaySmall : pa.text.displayLarge)
                    .copyWith(color: pa.colors.soft),
              ),
              Text(
                item.label,
                style: pa.text.bodyLarge.copyWith(color: pa.colors.onPrimary),
              ),
            ],
          ),
        ),
    ];
    return ColoredBox(
      color: pa.colors.primary,
      child: PaContentContainer(
        maxWidth: PaBreakpoints.publicContentMaxWidth,
        verticalPadding: PaSpace.xxxl,
        child: compact
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < tiles.length; i++) ...[
                    if (i > 0) const SizedBox(height: PaSpace.xl),
                    tiles[i],
                  ],
                ],
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [for (final tile in tiles) Expanded(child: tile)],
              ),
      ),
    );
  }
}
