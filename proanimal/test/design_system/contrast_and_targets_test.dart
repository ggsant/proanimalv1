import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:proanimal/app/pro_animal_brand.dart';
import 'package:proanimal/design_system/design_system.dart';

double _luminance(Color c) {
  double channel(double v) =>
      v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * channel(c.r) + 0.7152 * channel(c.g) + 0.0722 * channel(c.b);
}

double contrastRatio(Color a, Color b) {
  final la = _luminance(a);
  final lb = _luminance(b);
  final hi = math.max(la, lb);
  final lo = math.min(la, lb);
  return (hi + 0.05) / (lo + 0.05);
}

Widget _host(Widget child) => MaterialApp(
  theme: buildPaTheme(proAnimalBrand),
  home: Scaffold(body: Center(child: child)),
);

void main() {
  final c = PaColors.fromBrand(proAnimalBrand.palette);

  group('Contraste mínimo de 4,5:1 nos textos (CA-32)', () {
    final pairs = <String, (Color, Color)>{
      'texto sobre fundo': (c.ink, c.background),
      'texto sobre superfície': (c.ink, c.surface),
      'texto secundário sobre fundo': (c.muted, c.background),
      'texto secundário sobre superfície': (c.muted, c.surface),
      'texto secundário sobre realce neutro': (c.muted, c.subtle),
      'texto secundário sobre área interna': (c.muted, c.tint),
      'texto branco sobre marrom (botão principal)': (c.onPrimary, c.primary),
      'marrom sobre superfície (botão secundário, títulos)': (
        c.primary,
        c.surface,
      ),
      'marrom sobre fundo (títulos)': (c.primary, c.background),
      'marrom sobre área interna': (c.primary, c.tint),
      'marrom sobre pêssego (selo)': (c.onSoft, c.soft),
      'texto escuro sobre coral': (c.onAccent, c.accent),
      'rosa de destaque sobre fundo (asterisco, links)': (
        c.accentText,
        c.background,
      ),
      'rosa de destaque sobre superfície': (c.accentText, c.surface),
      'erro sobre superfície': (PaColors.danger, c.surface),
      'erro sobre fundo': (PaColors.danger, c.background),
      'texto de erro sobre rosa suave': (
        PaColors.onDangerSoft,
        PaColors.dangerSoft,
      ),
      'branco sobre erro (botão destrutivo)': (
        PaColors.onDanger,
        PaColors.danger,
      ),
      'sucesso sobre verde suave': (
        PaColors.onSuccessSoft,
        PaColors.successSoft,
      ),
      'alerta sobre amarelo suave': (
        PaColors.onWarningSoft,
        PaColors.warningSoft,
      ),
      'informação sobre azul suave': (PaColors.onInfoSoft, PaColors.infoSoft),
      'texto desabilitado': (PaColors.onDisabled, PaColors.disabled),
      'neutro do selo "Rascunho"': (
        PaColors.onDisabled,
        const Color(0xFFEEE8E4),
      ),
      'branco sobre fundo escuro da mensagem': (
        Colors.white,
        const Color(0xFF241913),
      ),
      'rótulo do menu (branco sobre marrom)': (c.onPrimary, c.primary),
    };
    for (final entry in pairs.entries) {
      test(entry.key, () {
        final (fg, bg) = entry.value;
        final ratio = contrastRatio(fg, bg);
        expect(
          ratio,
          greaterThanOrEqualTo(4.5),
          reason: '${entry.key}: ${ratio.toStringAsFixed(2)}:1',
        );
      });
    }
  });

  group('Alvos de toque de pelo menos 44 × 44 px (CA-32)', () {
    testWidgets('botões, botão de ícone e chip', (tester) async {
      await tester.pumpWidget(
        _host(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final v in PaButtonVariant.values)
                PaButton(label: 'OK', variant: v, onPressed: () {}),
              PaButton(label: 'OK', dense: true, onPressed: () {}),
              PaIconButton(
                icon: Icons.close,
                tooltip: 'Fechar',
                onPressed: () {},
              ),
              PaChoiceChip(label: 'A', selected: false, onPressed: () {}),
              PaChoiceChip(label: 'A', selected: true, onPressed: () {}),
              PaTappable(
                onPressed: () {},
                child: const SizedBox(width: 10, height: 10),
              ),
            ],
          ),
        ),
      );

      for (final type in [PaButton, PaIconButton, PaChoiceChip, PaTappable]) {
        for (final element in find.byType(type).evaluate()) {
          final size = tester.getSize(
            find.byElementPredicate((e) => e == element),
          );
          expect(size.height, greaterThanOrEqualTo(44), reason: '$type altura');
          expect(size.width, greaterThanOrEqualTo(44), reason: '$type largura');
        }
      }
    });
  });

  group('Alvos de 44 px também em plataformas de computador (CA-32)', () {
    // No computador o Flutter usa densidade compacta por padrão; o tema fixa a
    // padrão. Este teste falha se isso for desfeito.
    for (final platform in [
      TargetPlatform.macOS,
      TargetPlatform.windows,
      TargetPlatform.linux,
    ]) {
      testWidgets('botões visíveis em ${platform.name}', (tester) async {
        debugDefaultTargetPlatformOverride = platform;
        try {
          await tester.pumpWidget(
            _host(
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final v in PaButtonVariant.values)
                    PaButton(label: 'OK', variant: v, onPressed: () {}),
                  PaIconButton(
                    icon: Icons.close,
                    tooltip: 'Fechar',
                    onPressed: () {},
                  ),
                ],
              ),
            ),
          );
          for (final type in [
            FilledButton,
            OutlinedButton,
            TextButton,
            IconButton,
          ]) {
            for (final element in find.byType(type).evaluate()) {
              final box = element.renderObject! as RenderBox;
              expect(
                box.size.height,
                greaterThanOrEqualTo(44),
                reason: '$type em ${platform.name}',
              );
              expect(
                box.size.width,
                greaterThanOrEqualTo(44),
                reason: '$type em ${platform.name}',
              );
            }
          }
        } finally {
          debugDefaultTargetPlatformOverride = null;
        }
      });
    }
  });

  group('Estados dos botões (CA-25)', () {
    testWidgets('hover, foco por teclado e pressionado', (tester) async {
      final controller = WidgetStatesController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _host(
          PaButton(
            label: 'Salvar',
            statesController: controller,
            onPressed: () {},
          ),
        ),
      );

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(tester.getCenter(find.byType(PaButton)));
      await tester.pump();
      expect(controller.value, contains(WidgetState.hovered));

      await mouse.moveTo(const Offset(5, 5));
      await tester.pump();
      expect(controller.value, isNot(contains(WidgetState.hovered)));

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(controller.value, contains(WidgetState.focused));

      final press = await tester.startGesture(
        tester.getCenter(find.byType(PaButton)),
      );
      await tester.pump();
      expect(controller.value, contains(WidgetState.pressed));
      await press.up();
      await tester.pump();
    });

    testWidgets('desabilitado explica o motivo e não responde', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        _host(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const PaButton(
                label: 'Salvar',
                disabledReason: 'Preencha o nome.',
              ),
              PaButton(label: 'Outro', onPressed: () => taps++),
            ],
          ),
        ),
      );

      expect(find.byTooltip('Preencha o nome.'), findsOneWidget);
      await tester.tap(find.text('Salvar'), warnIfMissed: false);
      expect(taps, 0);
    });

    testWidgets('processando mostra indicador, troca o texto e ignora toques', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        _host(
          PaButton(
            label: 'Salvar',
            loadingLabel: 'Salvando…',
            isLoading: true,
            onPressed: () => taps++,
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Salvando…'), findsOneWidget);
      await tester.tap(find.byType(PaButton));
      expect(taps, 0);
    });
  });

  group('Componentes de campo', () {
    testWidgets(
      'PaTextField mostra rótulo, obrigatório e erro com ícone e texto (CA-33)',
      (tester) async {
        await tester.pumpWidget(
          _host(
            const PaTextField(
              label: 'Nome',
              isRequired: true,
              errorText: 'Informe o nome.',
            ),
          ),
        );
        expect(find.textContaining('Nome', findRichText: true), findsOneWidget);
        expect(find.text('Informe o nome.'), findsOneWidget);
        expect(find.byIcon(Icons.error_outline), findsOneWidget);
      },
    );

    testWidgets('PaChoiceField seleciona, mostra marcação e desmarca', (
      tester,
    ) async {
      String? value = 'b';
      await tester.pumpWidget(
        _host(
          StatefulBuilder(
            builder: (context, setState) => PaChoiceField<String>(
              label: 'Escolha',
              options: const [
                PaChoiceOption(value: 'a', label: 'A'),
                PaChoiceOption(value: 'b', label: 'B'),
              ],
              value: value,
              onChanged: (v) => setState(() => value = v),
            ),
          ),
        ),
      );
      expect(find.byIcon(Icons.check), findsOneWidget);

      await tester.tap(find.text('A'));
      await tester.pump();
      expect(value, 'a');

      await tester.tap(find.text('A'));
      await tester.pump();
      expect(value, isNull);
      expect(find.byIcon(Icons.check), findsNothing);
    });

    testWidgets('PaChoiceField com erro mostra ícone e texto', (tester) async {
      await tester.pumpWidget(
        _host(
          PaChoiceField<String>(
            label: 'Escolha',
            options: const [PaChoiceOption(value: 'a', label: 'A')],
            value: null,
            errorText: 'Escolha uma opção.',
            onChanged: (_) {},
          ),
        ),
      );
      expect(find.text('Escolha uma opção.'), findsOneWidget);
      expect(find.byIcon(Icons.error_outline), findsOneWidget);
    });
  });

  group('Selos, mensagens e diálogo (CA-33)', () {
    testWidgets('tons com significado têm ícone', (tester) async {
      await tester.pumpWidget(
        _host(
          const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              PaStatusBadge(label: 'a', tone: PaBadgeTone.success),
              PaStatusBadge(label: 'b', tone: PaBadgeTone.warning),
              PaStatusBadge(label: 'c', tone: PaBadgeTone.error),
              PaStatusBadge(label: 'd', tone: PaBadgeTone.info),
            ],
          ),
        ),
      );
      expect(find.byType(Icon), findsNWidgets(4));
    });

    testWidgets('banners de cada tom têm ícone e texto', (tester) async {
      await tester.pumpWidget(
        _host(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final t in PaTone.values)
                PaBanner(tone: t, message: 'msg ${t.name}'),
            ],
          ),
        ),
      );
      expect(find.byType(Icon), findsNWidgets(PaTone.values.length));
      for (final t in PaTone.values) {
        expect(
          find.textContaining('msg ${t.name}', findRichText: true),
          findsOneWidget,
        );
      }
    });

    testWidgets('diálogo devolve a ação escolhida e Esc devolve null', (
      tester,
    ) async {
      String? result = 'nada';
      await tester.pumpWidget(
        _host(
          Builder(
            builder: (context) => PaButton(
              label: 'Abrir',
              onPressed: () async {
                result = await showPaConfirmDialog<String>(
                  context,
                  title: 'Título',
                  message: 'Mensagem',
                  actions: const [
                    PaDialogAction(
                      value: 'sim',
                      label: 'Sim',
                      variant: PaButtonVariant.primary,
                    ),
                    PaDialogAction(value: 'nao', label: 'Não'),
                  ],
                );
              },
            ),
          ),
        ),
      );

      await tester.tap(find.text('Abrir'));
      await tester.pumpAndSettle();
      expect(find.text('Título'), findsOneWidget);
      await tester.tap(find.text('Não'));
      await tester.pumpAndSettle();
      expect(result, 'nao');

      await tester.tap(find.text('Abrir'));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(result, isNull);
    });
  });
}
