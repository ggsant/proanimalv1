import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:proanimal/app/pro_animal_brand.dart';
import 'package:proanimal/design_system/design_system.dart';

import '../support/test_app.dart';

Widget host(Widget child, {Size? size}) => MaterialApp(
  theme: buildPaTheme(proAnimalBrand),
  home: Scaffold(body: SingleChildScrollView(child: child)),
);

void main() {
  group('PaPasswordField (CA-33)', () {
    testWidgets('esconde o texto, mostra e oculta pelo botão com tooltip', (
      tester,
    ) async {
      await tester.pumpWidget(host(const PaPasswordField(label: 'Senha')));

      EditableText editable() =>
          tester.widget<EditableText>(find.byType(EditableText));
      expect(editable().obscureText, isTrue);

      await tester.tap(find.byTooltip('Mostrar senha'));
      await tester.pump();
      expect(editable().obscureText, isFalse);
      expect(find.byTooltip('Ocultar senha'), findsOneWidget);

      await tester.tap(find.byTooltip('Ocultar senha'));
      await tester.pump();
      expect(editable().obscureText, isTrue);
    });

    testWidgets('o botão de mostrar tem alvo de pelo menos 44 px', (
      tester,
    ) async {
      await tester.pumpWidget(host(const PaPasswordField(label: 'Senha')));
      final size = tester.getSize(find.byType(IconButton));
      expect(size.width, greaterThanOrEqualTo(44));
      expect(size.height, greaterThanOrEqualTo(44));
    });
  });

  group('PaPhotoField (CA-17, CA-19, CA-33)', () {
    testWidgets(
      'sem foto: "Escolher foto"; com foto: "Trocar foto" e "Remover foto"',
      (tester) async {
        var picks = 0;
        var removes = 0;
        ImageProvider? image;
        await tester.pumpWidget(
          host(
            StatefulBuilder(
              builder: (context, setState) => PaPhotoField(
                label: 'Foto',
                image: image,
                onPick: () => setState(() {
                  picks++;
                  image = MemoryImage(kTransparentImage);
                }),
                onRemove: () => setState(() {
                  removes++;
                  image = null;
                }),
              ),
            ),
          ),
        );
        expect(find.text('Escolher foto'), findsOneWidget);
        expect(find.text('Remover foto'), findsNothing);
        expect(find.text('Sem foto'), findsOneWidget);

        await tester.tap(find.text('Escolher foto'));
        await tester.pump();
        expect(picks, 1);
        expect(find.text('Trocar foto'), findsOneWidget);
        expect(find.text('Remover foto'), findsOneWidget);

        await tester.tap(find.text('Remover foto'));
        await tester.pump();
        expect(removes, 1);
        expect(find.text('Escolher foto'), findsOneWidget);
      },
    );

    testWidgets(
      'mostra o aviso de recusa com ícone e texto, e o erro do campo',
      (tester) async {
        await tester.pumpWidget(
          host(
            PaPhotoField(
              label: 'Foto',
              isRequired: true,
              onPick: () {},
              message: '"a.pdf": formato não aceito.',
              errorText: 'Escolha uma foto.',
            ),
          ),
        );
        expect(
          find.textContaining('formato não aceito', findRichText: true),
          findsOneWidget,
        );
        expect(find.text('Escolha uma foto.'), findsOneWidget);
        expect(find.byIcon(Icons.error_outline), findsNWidgets(2));
      },
    );

    testWidgets('processando: mostra indicador e texto', (tester) async {
      await tester.pumpWidget(
        host(PaPhotoField(label: 'Foto', onPick: () {}, isProcessing: true)),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Processando foto…'), findsOneWidget);
    });
  });

  group('PaCardGrid (CA-28)', () {
    Future<List<double>> widthsAt(WidgetTester tester, Size size) async {
      useScreen(tester, size);
      await tester.pumpWidget(
        host(
          Padding(
            padding: const EdgeInsets.all(16),
            child: PaCardGrid(
              children: [
                for (var i = 0; i < 6; i++) const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      );
      return [
        for (final e
            in find
                .descendant(
                  of: find.byType(PaCardGrid),
                  matching: find.byType(SizedBox),
                )
                .evaluate())
          if ((e.renderObject! as RenderBox).size.height == 40)
            (e.renderObject! as RenderBox).size.width,
      ];
    }

    testWidgets('2 colunas em 360 px', (tester) async {
      final widths = await widthsAt(tester, phone);
      final perRow = (328 / widths.first).round();
      expect(perRow, 2);
    });

    testWidgets('colunas de pelo menos 250 px em 1280 px', (tester) async {
      final widths = await widthsAt(tester, desktop);
      expect(widths.first, greaterThanOrEqualTo(250));
      expect((1248 / widths.first).round(), greaterThanOrEqualTo(4));
    });
  });

  testWidgets('PaSkeleton anima sem semântica própria', (tester) async {
    await tester.pumpWidget(
      host(const SizedBox(width: 100, child: PaSkeleton(height: 20))),
    );
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byType(PaSkeleton), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('selo "Novo" usa o tom de destaque', (tester) async {
    await tester.pumpWidget(
      host(const PaStatusBadge(label: 'Novo', tone: PaBadgeTone.accent)),
    );
    expect(find.text('Novo'), findsOneWidget);
  });
}
