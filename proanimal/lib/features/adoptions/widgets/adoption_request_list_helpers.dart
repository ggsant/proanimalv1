import 'package:flutter/material.dart';

import '../../../design_system/design_system.dart';

/// Linha "rótulo: valor" do detalhe do pedido.
class DetailLine extends StatelessWidget {
  const DetailLine({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    return Padding(
      padding: const EdgeInsets.only(bottom: PaSpace.xs),
      child: Semantics(
        container: true,
        label: '$label: $value',
        child: ExcludeSemantics(
          child: Wrap(
            spacing: PaSpace.sm,
            children: [
              Text('$label:', style: pa.text.labelSmall),
              SelectableText(value, style: pa.text.body),
            ],
          ),
        ),
      ),
    );
  }
}
