import 'package:flutter_test/flutter_test.dart';

import 'test_app.dart';

/// A janela rola em telas baixas: leva o alvo à vista antes de tocar.
Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder.first);
  await tester.pumpAndSettle();
  await tester.tap(finder.first);
  await tester.pumpAndSettle();
}

/// Escreve no campo de texto com o rótulo informado.
Future<void> typeInto(WidgetTester tester, String label, String text) async {
  final field = textFieldLabeled(label);
  await tester.ensureVisible(field);
  await tester.pumpAndSettle();
  await tester.enterText(field, text);
  await tester.pump();
}
