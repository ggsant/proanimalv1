import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Testes de arquitetura: verificam por leitura do código as regras de RF-08,
/// RF-11, RF-12, RF-13 e RF-14.
List<File> _dartFiles(String dir) =>
    Directory(dir)
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        .where((f) => !f.path.endsWith('.freezed.dart'))
        .toList();

String _relative(File f) =>
    f.path.replaceFirst('${Directory.current.path}/', '');

List<String> _imports(File f) => RegExp(
  r'''^import\s+['"]([^'"]+)['"]''',
  multiLine: true,
).allMatches(f.readAsStringSync()).map((m) => m.group(1)!).toList();

void main() {
  test('design_system não importa features, app, rotas, Firebase nem estado (CA-26)', () {
    const forbidden = [
      'features/',
      'app/',
      'package:proanimal/',
      'firebase',
      'cloud_firestore',
      'go_router',
      'package:provider',
      'file_picker',
    ];
    final violations = <String>[];
    for (final file in _dartFiles('lib/design_system')) {
      for (final import in _imports(file)) {
        if (forbidden.any(import.contains)) {
          violations.add('${_relative(file)} → $import');
        }
      }
    }
    expect(violations, isEmpty);
  });

  test('sem persistência nem uso de Firebase fora do main.dart (CA-19)', () {
    const forbidden = [
      'localStorage',
      'sessionStorage',
      'indexedDB',
      'IndexedDB',
      'shared_preferences',
      'dart:html',
      'package:web',
      'cloud_firestore',
      'firebase_auth',
      'firebase_storage',
      'firebase_core',
    ];
    final violations = <String>[];
    for (final file in _dartFiles('lib')) {
      final path = _relative(file);
      if (path == 'lib/main.dart' || path == 'lib/firebase_options.dart') {
        continue;
      }
      final text = file.readAsStringSync();
      for (final word in forbidden) {
        if (text.contains(word)) {
          violations.add('$path usa $word');
        }
      }
    }
    expect(violations, isEmpty);
  });

  test(
    'main.dart só inicializa o Firebase, sem usar Auth, Firestore ou Storage',
    () {
      final text = File('lib/main.dart').readAsStringSync();
      expect(text, contains('Firebase.initializeApp'));
      for (final word in [
        'FirebaseAuth',
        'FirebaseFirestore',
        'FirebaseStorage',
      ]) {
        expect(text, isNot(contains(word)));
      }
    },
  );

  test(
    'cores soltas não aparecem em features nem em app, exceto na marca (CA-23)',
    () {
      final violations = <String>[];
      final pattern = RegExp(r'Color\(0x|Colors\.(?!transparent)\w+');
      for (final dir in ['lib/features', 'lib/app']) {
        for (final file in _dartFiles(dir)) {
          if (_relative(file) == 'lib/app/pro_animal_brand.dart') continue;
          if (pattern.hasMatch(file.readAsStringSync())) {
            violations.add(_relative(file));
          }
        }
      }
      expect(violations, isEmpty);
    },
  );

  test('o app público não referencia o catálogo (CA-27)', () {
    final violations = <String>[];
    for (final dir in ['lib/features', 'lib/app']) {
      for (final file in _dartFiles(dir)) {
        if (file.readAsStringSync().contains('catalog')) {
          violations.add(_relative(file));
        }
      }
    }
    final main = File('lib/main.dart').readAsStringSync();
    expect(main, isNot(contains('catalog')));
    expect(violations, isEmpty);
    expect(File('lib/catalog_main.dart').existsSync(), isTrue);
  });

  test('fontes locais declaradas e sem google_fonts (CA-29)', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, isNot(contains('google_fonts')));
    expect(pubspec, contains('assets/fonts/BricolageGrotesque-Variable.ttf'));
    expect(pubspec, contains('assets/fonts/Figtree-Variable.ttf'));
    expect(
      File('assets/fonts/BricolageGrotesque-Variable.ttf').existsSync(),
      isTrue,
    );
    expect(File('assets/fonts/Figtree-Variable.ttf').existsSync(), isTrue);
    expect(
      File('assets/fonts/BricolageGrotesque-OFL.txt').existsSync(),
      isTrue,
    );
    expect(File('assets/fonts/Figtree-OFL.txt').existsSync(), isTrue);
    final index = File('web/index.html').readAsStringSync();
    expect(index, isNot(contains('fonts.googleapis.com')));
  });

  test(
    'o logo compatível não depende de CSS e o original foi preservado (CA-28)',
    () {
      final compat = File('assets/brand/logotipo-grupo-proanimal.svg')
          .readAsStringSync();
      expect(compat, isNot(contains('<style')));
      expect(compat, isNot(contains('class=')));
      expect(compat, contains('#563929'));
      final original = File(
        'assets/brand/original/logotipo-grupo-proanimal.original.svg',
      );
      expect(original.existsSync(), isTrue);
      expect(original.readAsStringSync(), contains('.cls-1'));
    },
  );
}
