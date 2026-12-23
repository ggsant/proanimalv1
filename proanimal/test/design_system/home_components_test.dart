import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:proanimal/app/pro_animal_brand.dart';
import 'package:proanimal/design_system/design_system.dart';

Widget host(Widget child) => MaterialApp(
  theme: buildPaTheme(proAnimalBrand),
  home: Scaffold(body: SingleChildScrollView(child: child)),
);

void main() {
  group('Componentes da página inicial (demanda 007)', () {
    testWidgets(
      'PaArchPhotoCard: um controle com o nome; sem foto não quebra',
      (tester) async {
        final handle = tester.ensureSemantics();
        var taps = 0;
        await tester.pumpWidget(
          host(
            SizedBox(
              width: 200,
              child: PaArchPhotoCard(label: 'Bolt', onPressed: () => taps++),
            ),
          ),
        );
        final node = tester.getSemantics(find.byType(PaTappable));
        expect(node.label, 'Bolt');
        expect(node.flagsCollection.isButton, isTrue);
        await tester.tap(find.byType(PaArchPhotoCard));
        expect(taps, 1);
        expect(tester.takeException(), isNull);
        handle.dispose();
      },
    );

    testWidgets('PaArchPhotoCard sem onPressed é desabilitado', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        host(const SizedBox(width: 200, child: PaArchPhotoCard(label: 'Mel'))),
      );
      expect(
        tester.getSemantics(find.byType(PaTappable)).flagsCollection.isEnabled,
        ui.Tristate.isFalse,
      );
      handle.dispose();
    });

    testWidgets('PaStatBand: cada número é lido como "rótulo: valor"', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        host(
          const PaStatBand(
            items: [
              PaStatBandItem(value: '+ de 37', label: 'gatos adotados'),
              PaStatBandItem(value: '+ de 1498', label: 'cães adotados'),
            ],
          ),
        ),
      );
      expect(find.bySemanticsLabel('gatos adotados: + de 37'), findsOneWidget);
      expect(find.text('+ de 1498'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('PaNumberedCard: link navega com onPressed e é desabilitado '
        'sem ele', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        host(
          Column(
            children: [
              PaNumberedCard(
                number: '01',
                title: 'Adote',
                text: 'Texto',
                linkLabel: 'Ver animais',
                onPressed: () => taps++,
              ),
              const PaNumberedCard(
                number: '03',
                title: 'Seja voluntário',
                text: 'Texto',
                linkLabel: 'Escolher uma área',
              ),
            ],
          ),
        ),
      );
      await tester.tap(find.text('Ver animais'));
      expect(taps, 1);
      await tester.tap(find.text('Escolher uma área'));
      expect(taps, 1);
    });

    testWidgets(
      'PaPublicFooter: links navegam; sem ação vira texto "Em breve"',
      (tester) async {
        var taps = 0;
        await tester.pumpWidget(
          host(
            PaPublicFooter(
              title: 'Grupo',
              links: [
                PaFooterLink(label: 'Animais', onPressed: () => taps++),
                const PaFooterLink(label: 'Fale conosco'),
              ],
            ),
          ),
        );
        await tester.tap(find.text('Animais'));
        expect(taps, 1);
        expect(find.text('Fale conosco · Em breve'), findsOneWidget);
        expect(find.widgetWithText(PaTappable, 'Fale conosco'), findsNothing);
      },
    );

    testWidgets('PaHeroBand empilha no compacto e fica lado a lado no largo', (
      tester,
    ) async {
      Future<void> pump(Size size) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          host(
            const PaHeroBand(
              leading: SizedBox(key: Key('l'), height: 100),
              trailing: SizedBox(key: Key('t'), height: 100),
            ),
          ),
        );
      }

      await pump(const Size(360, 800));
      expect(
        tester.getTopLeft(find.byKey(const Key('t'))).dy,
        greaterThan(tester.getTopLeft(find.byKey(const Key('l'))).dy),
      );
      await pump(const Size(1440, 800));
      expect(
        tester.getTopLeft(find.byKey(const Key('t'))).dy,
        tester.getTopLeft(find.byKey(const Key('l'))).dy,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('PaHeroBand com patinhas desenha o fundo sem estourar', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        host(
          const PaHeroBand(
            shapes: PaHeroShapes.paws,
            leading: SizedBox(key: Key('l'), height: 100),
          ),
        ),
      );
      expect(find.byKey(const Key('l')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(PaHeroBand),
          matching: find.byType(CustomPaint),
        ),
        findsWidgets,
      );
      expect(tester.takeException(), isNull);
    });
  });
}
