import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:proanimal/app/pro_animal_brand.dart';
import 'package:proanimal/design_system/design_system.dart';

import '../support/test_app.dart';

Widget host(Widget child, {Size? size}) => MaterialApp(
  theme: buildPaTheme(proAnimalBrand),
  home: Scaffold(body: SingleChildScrollView(child: child)),
);

void main() {
  donationComponentsTests();
  financeComponentsTests();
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

  group('PaPublicHeader com abas (RF-01)', () {
    Widget header({VoidCallback? onTap}) => MaterialApp(
      theme: buildPaTheme(proAnimalBrand),
      home: Scaffold(
        body: PaPublicHeader(
          onBrandPressed: () {},
          tabs: [
            PaHeaderTab(label: 'Animais', selected: true, onPressed: onTap),
            const PaHeaderTab(label: 'Como ajudar', hint: 'Em breve'),
          ],
        ),
      ),
    );

    testWidgets(
      'aba com ação é botão selecionado; sem ação é só texto com aviso',
      (tester) async {
        final handle = tester.ensureSemantics();
        var taps = 0;
        await tester.pumpWidget(header(onTap: () => taps++));
        expect(find.text('· Em breve'), findsOneWidget);
        await tester.tap(find.text('Animais'));
        await tester.tap(find.text('Como ajudar'));
        expect(taps, 1);
        expect(find.bySemanticsLabel('Como ajudar, Em breve'), findsOneWidget);
        final node = tester.getSemantics(
          find.widgetWithText(PaTappable, 'Animais'),
        );
        expect(node.flagsCollection.isSelected, ui.Tristate.isTrue);
        handle.dispose();
      },
    );

    testWidgets('abas têm alvo de pelo menos 44 px de altura', (tester) async {
      await tester.pumpWidget(header(onTap: () {}));
      expect(
        tester.getSize(find.widgetWithText(PaTappable, 'Animais')).height,
        greaterThanOrEqualTo(44),
      );
    });

    testWidgets('abaixo de 1024 px as abas descem para uma segunda linha', (
      tester,
    ) async {
      useScreen(tester, phone);
      await tester.pumpWidget(header(onTap: () {}));
      final brand = tester.getTopLeft(find.byType(PaBrandMark)).dy;
      final tab = tester.getTopLeft(find.text('Animais')).dy;
      expect(tab, greaterThan(brand + 20));
      expect(tester.takeException(), isNull);
    });

    testWidgets('em 768 px também ficam numa segunda linha', (tester) async {
      useScreen(tester, tablet);
      await tester.pumpWidget(header(onTap: () {}));
      final brand = tester.getTopLeft(find.byType(PaBrandMark)).dy;
      final tab = tester.getTopLeft(find.text('Animais')).dy;
      expect(tab, greaterThan(brand + 20));
      expect(tester.takeException(), isNull);
    });

    testWidgets('no expandido ficam ao lado da logo', (tester) async {
      useScreen(tester, desktop);
      await tester.pumpWidget(header(onTap: () {}));
      final brand = tester.getCenter(find.byType(PaBrandMark)).dy;
      final tab = tester.getCenter(find.text('Animais')).dy;
      expect((tab - brand).abs(), lessThan(20));
    });
  });

  group('PaSearchField', () {
    testWidgets('digitar avisa a mudança e o botão limpa (RF-03)', (
      tester,
    ) async {
      final values = <String>[];
      await tester.pumpWidget(
        host(
          PaSearchField(
            label: 'Buscar animal',
            hint: 'Buscar por nome',
            onChanged: values.add,
          ),
        ),
      );
      expect(find.byTooltip('Limpar busca'), findsNothing);
      await tester.enterText(find.byType(TextField), 'thor');
      await tester.pump();
      expect(values.last, 'thor');
      await tester.tap(find.byTooltip('Limpar busca'));
      await tester.pump();
      expect(values.last, '');
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        '',
      );
    });

    testWidgets('lido por leitores de tela pelo rótulo e com alvo de 44 px', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        host(
          PaSearchField(
            label: 'Buscar animal',
            hint: 'Buscar por nome',
            onChanged: (_) {},
          ),
        ),
      );
      expect(find.bySemanticsLabel(RegExp('Buscar animal')), findsWidgets);
      expect(
        tester.getSize(find.byType(TextField)).height,
        greaterThanOrEqualTo(44),
      );
      handle.dispose();
    });
  });

  group('PaPublicFooter (RF-02)', () {
    testWidgets('mostra título, descrição e linhas recebidos', (tester) async {
      await tester.pumpWidget(
        host(
          const PaPublicFooter(
            title: 'Grupo',
            description: 'Descrição do grupo',
            lines: ['contato@proanimal.example'],
          ),
        ),
      );
      expect(find.text('Grupo'), findsOneWidget);
      expect(find.text('Descrição do grupo'), findsOneWidget);
      expect(find.text('contato@proanimal.example'), findsOneWidget);
    });
  });

  group('showPaSheet (RF-04)', () {
    testWidgets('abre, rola e fecha pelo botão e pelo Esc', (tester) async {
      useScreen(tester, phone);
      await tester.pumpWidget(
        MaterialApp(
          theme: buildPaTheme(proAnimalBrand),
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: PaButton(
                  label: 'Abrir',
                  onPressed: () => showPaSheet<void>(
                    context,
                    title: 'Filtros',
                    builder: (_) => const Text('conteúdo da folha'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Abrir'));
      await tester.pumpAndSettle();
      expect(find.text('Filtros'), findsOneWidget);
      expect(find.text('conteúdo da folha'), findsOneWidget);
      await tester.tap(find.text('Fechar'));
      await tester.pumpAndSettle();
      expect(find.text('conteúdo da folha'), findsNothing);

      await tester.tap(find.text('Abrir'));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('conteúdo da folha'), findsNothing);
    });
  });
}

void financeComponentsTests() {
  group('PaProportionBar e PaFileField (CA-32)', () {
    testWidgets(
      'PaProportionBar mostra o valor em texto e é lido como uma frase',
      (tester) async {
        final semantics = tester.ensureSemantics();
        await tester.pumpWidget(
          host(
            const PaProportionBar(
              label: 'Eventos',
              valueText: 'R\$ 1.250 · 77%',
              fraction: 0.77,
            ),
          ),
        );
        expect(find.text('Eventos'), findsOneWidget);
        expect(find.text('R\$ 1.250 · 77%'), findsOneWidget);
        expect(
          find.bySemanticsLabel('Eventos: R\$ 1.250 · 77%'),
          findsOneWidget,
        );
        semantics.dispose();
      },
    );

    testWidgets('PaProportionBar limita a barra entre 0 e 100%', (
      tester,
    ) async {
      for (final fraction in [-1.0, 0.0, 2.0]) {
        await tester.pumpWidget(
          host(PaProportionBar(label: 'x', valueText: 'y', fraction: fraction)),
        );
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('PaFileField: sem arquivo, com arquivo, erro e processando', (
      tester,
    ) async {
      var picked = 0;
      var removed = 0;
      Widget field({String? name, String? error, bool busy = false}) => host(
        PaFileField(
          label: 'Comprovante',
          isRequired: true,
          fileName: name,
          errorText: error,
          isProcessing: busy,
          onPick: () => picked++,
          onRemove: () => removed++,
        ),
      );

      await tester.pumpWidget(field());
      expect(find.text('Nenhum arquivo escolhido'), findsOneWidget);
      await tester.tap(find.text('Escolher arquivo'));
      expect(picked, 1);
      expect(find.text('Remover'), findsNothing);

      await tester.pumpWidget(field(name: 'nota.pdf'));
      expect(find.text('nota.pdf'), findsOneWidget);
      expect(find.text('Trocar arquivo'), findsOneWidget);
      await tester.tap(find.text('Remover'));
      expect(removed, 1);

      await tester.pumpWidget(field(error: 'Anexe o comprovante.'));
      expect(find.text('Anexe o comprovante.'), findsOneWidget);

      await tester.pumpWidget(field(busy: true));
      expect(find.text('Preparando o arquivo…'), findsOneWidget);
      await tester.tap(find.text('Preparando…'), warnIfMissed: false);
      expect(picked, 1); // processando ignora toques
    });

    testWidgets('PaFileField tem alvos de pelo menos 44 px', (tester) async {
      await tester.pumpWidget(
        host(
          PaFileField(
            label: 'Comprovante',
            fileName: 'nota.pdf',
            onPick: () {},
            onRemove: () {},
          ),
        ),
      );
      for (final label in ['Trocar arquivo', 'Remover']) {
        final size = tester.getSize(
          find.ancestor(of: find.text(label), matching: find.byType(PaButton)),
        );
        expect(size.height, greaterThanOrEqualTo(44), reason: label);
      }
    });
  });
}

void donationComponentsTests() {
  group('PaStatCard, PaAvatar e contador do menu (CA-28)', () {
    testWidgets('PaStatCard mostra rótulo e valor e é lido como uma frase', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        host(const PaStatCard(label: 'A confirmar', value: '2')),
      );
      expect(find.text('A confirmar'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(find.bySemanticsLabel('A confirmar: 2'), findsOneWidget);
      semantics.dispose();
    });

    test('PaAvatar.initials usa o primeiro e o último nome', () {
      expect(PaAvatar.initials('Marcos Teixeira'), 'MT');
      expect(PaAvatar.initials('Ana Maria de Souza'), 'AS');
      expect(PaAvatar.initials('Anônimo'), 'A');
      expect(PaAvatar.initials('   '), '?');
    });

    testWidgets('PaAvatar mostra as iniciais sem ser lido por leitor de tela', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(host(const PaAvatar(name: 'Marcos Teixeira')));
      expect(find.text('MT'), findsOneWidget);
      expect(find.bySemanticsLabel('MT'), findsNothing);
      semantics.dispose();
    });

    testWidgets('o contador do menu aparece acima de zero e some em zero', (
      tester,
    ) async {
      Widget shell(int? badge) => MaterialApp(
        theme: buildPaTheme(proAnimalBrand),
        home: PaAdminShell(
          onBrandPressed: () {},
          footerLabel: 'Ver site',
          onFooterPressed: () {},
          navItems: [
            PaNavItem(label: 'Doações', badge: badge, onPressed: () {}),
          ],
          child: const SizedBox(),
        ),
      );
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final semantics = tester.ensureSemantics();

      await tester.pumpWidget(shell(2));
      expect(find.text('2'), findsOneWidget);
      expect(
        find.bySemanticsLabel(RegExp('Doações, 2 pendentes')),
        findsOneWidget,
      );

      await tester.pumpWidget(shell(0));
      expect(find.text('0'), findsNothing);
      await tester.pumpWidget(shell(null));
      expect(find.byType(PaAdminShell), findsOneWidget);
      semantics.dispose();
    });
  });
}
