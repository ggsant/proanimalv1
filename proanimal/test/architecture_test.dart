import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Testes de arquitetura: verificam por leitura do código as regras dos ADRs
/// 0005 e 0008 e os critérios de privacidade e marca.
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
  test(
    'design_system não importa features, app, rotas, Firebase nem estado',
    () {
      const forbidden = [
        'features/',
        'app/',
        'package:proanimal/',
        'firebase',
        'cloud_firestore',
        'go_router',
        'package:provider',
        'file_picker',
        'package:web',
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
    },
  );

  test('pacotes do Firebase só em main.dart, firebase_options.dart e features/*/data/', () {
    const firebase = [
      'cloud_firestore',
      'firebase_auth',
      'firebase_storage',
      'firebase_core',
      'firebase_app_check',
    ];
    final dataFiles = RegExp(r'^lib/features/[^/]+/data/');
    final violations = <String>[];
    for (final file in _dartFiles('lib')) {
      final path = _relative(file);
      if (path == 'lib/main.dart' ||
          path == 'lib/emulator_main.dart' ||
          path == 'lib/firebase_options.dart' ||
          dataFiles.hasMatch(path)) {
        continue;
      }
      for (final import in _imports(file)) {
        if (firebase.any(import.contains)) violations.add('$path → $import');
      }
    }
    expect(violations, isEmpty);
  });

  test('o app não grava no navegador por conta própria (a sessão é do Firebase Authentication)', () {
    const forbidden = [
      'localStorage',
      'sessionStorage',
      'indexedDB',
      'IndexedDB',
      'shared_preferences',
      'dart:html',
    ];
    final violations = <String>[];
    for (final file in _dartFiles('lib')) {
      final path = _relative(file);
      if (path == 'lib/firebase_options.dart') {
        continue;
      }
      final text = file.readAsStringSync();
      for (final word in forbidden) {
        if (text.contains(word)) violations.add('$path usa $word');
      }
    }
    expect(violations, isEmpty);
  });

  test('package:web só na compressão de fotos e na abertura de comprovantes e de links', () {
    const allowed = [
      'lib/features/animals/data/photo_compressor_web.dart',
      'lib/features/finance/state/receipt_opener_web.dart',
      'lib/features/about/state/external_link_opener_web.dart',
    ];
    final violations = <String>[];
    for (final file in _dartFiles('lib')) {
      final path = _relative(file);
      if (allowed.contains(path)) {
        continue;
      }
      if (file.readAsStringSync().contains('package:web')) {
        violations.add(path);
      }
    }
    expect(violations, isEmpty);
  });

  test('main.dart inicializa o Firebase e monta os repositórios, sem chamar o Firestore direto', () {
    final text = File('lib/main.dart').readAsStringSync();
    expect(text, contains('Firebase.initializeApp'));
    for (final word in [
      'FirebaseAuth.',
      'FirebaseFirestore.',
      'FirebaseStorage.',
    ]) {
      expect(text, isNot(contains(word)));
    }
  });

  test(
    'sem e-mails, senhas ou chaves reais em código e documentos (CA-35)',
    () {
      final emailPattern = RegExp(
        r'[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}',
      );
      const allowedDomains = [
        'exemplo.test',
        'example.com',
        'proanimal.example',
      ];
      // Contato e chave Pix públicos da ONG, informados pela responsável.
      const allowedEmails = [
        'proanimalsaocarlos@gmail.com',
        'ajudaproanimal@gmail.com',
      ];
      final keyPatterns = [
        RegExp(r'AIza[0-9A-Za-z_\-]{20,}'),
        RegExp(r'-----BEGIN [A-Z ]*PRIVATE KEY-----'),
      ];
      // Configuração local do Firebase (não versionada) fica de fora.
      const skip = ['lib/firebase_options.dart'];
      final roots = ['lib', 'test', 'firebase', '../docs', '../CLAUDE.md'];
      final violations = <String>[];

      void scan(File file) {
        final path = file.path.replaceFirst('${Directory.current.path}/', '');
        if (skip.any(path.endsWith) ||
            path.contains('node_modules') ||
            path.contains('package-lock.json') ||
            path.contains('/evidencias/') ||
            path.endsWith('architecture_test.dart')) {
          return;
        }
        final String text;
        try {
          text = file.readAsStringSync();
        } on FileSystemException {
          return;
        }
        for (final m in emailPattern.allMatches(text)) {
          final email = m.group(0)!;
          if (!allowedDomains.any(email.endsWith) &&
              !allowedEmails.contains(email)) {
            violations.add('$path: $email');
          }
        }
        for (final pattern in keyPatterns) {
          if (pattern.hasMatch(text)) violations.add('$path: chave');
        }
      }

      const extensions = ['.dart', '.md', '.rules', '.mjs', '.json'];
      for (final root in roots) {
        final type = FileSystemEntity.typeSync(root);
        if (type == FileSystemEntityType.file) {
          scan(File(root));
        } else if (type == FileSystemEntityType.directory) {
          for (final entity in Directory(root).listSync(recursive: true)) {
            if (entity is File && extensions.any(entity.path.endsWith)) {
              scan(entity);
            }
          }
        }
      }
      expect(violations, isEmpty);
    },
  );

  test('cores soltas não aparecem em features nem em app, exceto na marca', () {
    final violations = <String>[];
    final pattern = RegExp(
      r'Color\(0x|(?<![A-Za-z])Colors\.(?!transparent)\w+',
    );
    for (final dir in ['lib/features', 'lib/app']) {
      for (final file in _dartFiles(dir)) {
        if (_relative(file) == 'lib/app/pro_animal_brand.dart') continue;
        if (pattern.hasMatch(file.readAsStringSync())) {
          violations.add(_relative(file));
        }
      }
    }
    expect(violations, isEmpty);
  });

  test('o app público não referencia o catálogo do design system', () {
    // "Catálogo" aqui é o app de demonstração do design system
    // (`catalog_main.dart`, `PaCatalogApp`); o catálogo de itens de doação
    // (`DonationCatalog…`) é outra coisa.
    final designCatalog = RegExp(r'catalog_main|pa_catalog|PaCatalog');
    final violations = <String>[];
    for (final dir in ['lib/features', 'lib/app']) {
      for (final file in _dartFiles(dir)) {
        if (designCatalog.hasMatch(file.readAsStringSync())) {
          violations.add(_relative(file));
        }
      }
    }
    expect(
      File('lib/main.dart').readAsStringSync(),
      isNot(contains('catalog_main')),
    );
    expect(violations, isEmpty);
    expect(File('lib/catalog_main.dart').existsSync(), isTrue);
  });

  test('fontes locais declaradas e sem google_fonts', () {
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
    expect(
      File('web/index.html').readAsStringSync(),
      isNot(contains('fonts.googleapis.com')),
    );
  });

  test('o logo compatível não depende de CSS e o original foi preservado', () {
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
  });

  test(
    'as regras do Firestore existem e o limite da foto confere com o do app',
    () {
      final rules = File('firebase/firestore.rules').readAsStringSync();
      expect(rules, contains('900000'));
      expect(rules, contains('match /private/{noteId}'));
      expect(rules, contains('match /admins/{uid}'));
    },
  );
}
