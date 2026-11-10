import 'package:flutter/material.dart';

import '../theme/pa_theme.dart';
import '../tokens/colors.dart';
import '../tokens/durations.dart';
import '../tokens/radii.dart';
import '../tokens/sizes.dart';
import '../tokens/spacing.dart';
import 'pa_icon_button.dart';

/// Campo de busca: ícone de lupa, dica do que se pode buscar e botão para
/// limpar. Diferente dos campos de formulário, não tem rótulo visível acima;
/// o [label] é lido por leitores de tela e a [hint] mostra o que digitar.
///
/// Para limpar de fora (ex.: "Limpar filtros"), troque a `key` do campo: o
/// texto de um campo na web não deve ser apagado por código enquanto ele está
/// em uso, porque a digitação seguinte deixa de chegar ao app.
class PaSearchField extends StatefulWidget {
  const PaSearchField({
    super.key,
    required this.label,
    required this.hint,
    required this.onChanged,
    this.clearLabel = 'Limpar busca',
  });

  final String label;
  final String hint;
  final ValueChanged<String> onChanged;
  final String clearLabel;

  @override
  State<PaSearchField> createState() => _PaSearchFieldState();
}

class _PaSearchFieldState extends State<PaSearchField> {
  TextEditingController _controller = TextEditingController();

  /// Muda a cada "Limpar": cria um campo novo, em vez de apagar o texto do
  /// campo em uso.
  int _epoch = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _clear() {
    final old = _controller;
    setState(() {
      _epoch++;
      _controller = TextEditingController();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
    widget.onChanged('');
  }

  OutlineInputBorder _border(Color color, double width) => OutlineInputBorder(
    borderRadius: PaRadii.pillAll,
    borderSide: BorderSide(color: color, width: width),
  );

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    final c = pa.colors;
    return Semantics(
      container: true,
      label: widget.label,
      child: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
          final hasText = _controller.text.isNotEmpty;
          // O botão de limpar fica ao lado do campo (não dentro dele): assim o
          // campo mantém a mesma estrutura de acessibilidade ao aparecer e
          // sumir o botão, e continua recebendo a digitação.
          return Stack(
            alignment: Alignment.centerRight,
            children: [
              AnimatedContainer(
                duration: PaDurations.fast,
                constraints: const BoxConstraints(minHeight: PaSizes.control),
                child: TextField(
                  key: ValueKey(_epoch),
                  autofocus: _epoch > 0,
                  controller: _controller,
                  onChanged: widget.onChanged,
                  textInputAction: TextInputAction.search,
                  style: pa.text.bodyLarge,
                  decoration: InputDecoration(
                    hintText: widget.hint,
                    hintStyle: pa.text.bodyLarge.copyWith(color: c.muted),
                    filled: true,
                    fillColor: c.surface,
                    isDense: false,
                    prefixIcon: Icon(
                      Icons.search,
                      size: PaSizes.iconMd,
                      color: c.muted,
                    ),
                    contentPadding: const EdgeInsets.fromLTRB(
                      PaSpace.lg,
                      PaSpace.md,
                      PaSpace.xxl + PaSpace.xl,
                      PaSpace.md,
                    ),
                    enabledBorder: _border(
                      PaColors.disabled,
                      PaSizes.borderStrong,
                    ),
                    focusedBorder: _border(c.primary, PaSizes.focusRing - 1),
                  ),
                ),
              ),
              if (hasText)
                Padding(
                  padding: const EdgeInsets.only(right: PaSpace.xs),
                  child: PaIconButton(
                    icon: Icons.close,
                    tooltip: widget.clearLabel,
                    onPressed: _clear,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
