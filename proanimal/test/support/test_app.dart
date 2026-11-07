import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:proanimal/app/app.dart';
import 'package:proanimal/design_system/design_system.dart';
import 'package:proanimal/features/animals/state/animals_controller.dart';
import 'package:proanimal/features/animals/state/photo_picker.dart';

/// Tamanhos de tela usados na validação (largura × altura, em px lógicos).
const phone = Size(360, 780);
const tablet = Size(768, 1024);
const desktop = Size(1280, 800);

/// Seletor de fotos falso: devolve os arquivos informados.
class FakePhotoPicker extends PhotoPicker {
  FakePhotoPicker([this.files = const []]);

  List<PickedPhotoFile> files;
  int calls = 0;

  @override
  Future<List<PickedPhotoFile>> pick() async {
    calls++;
    return files;
  }
}

// PNG válido de 1 pixel.
final Uint8List _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAIAAACQd1PeAAAADElEQVR4nGN4nFUIAAPyAb/J/d7nAAAAAElFTkSuQmCC',
);

PickedPhotoFile fakeFile(String name, {int size = 1000}) =>
    PickedPhotoFile(name: name, sizeInBytes: size, readBytes: () async => _png);

void useScreen(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<void> pumpApp(
  WidgetTester tester, {
  Size size = desktop,
  String location = '/',
  AnimalsController? animals,
  PhotoPicker? picker,
}) async {
  useScreen(tester, size);
  // Garante um app novo (estado limpo) mesmo se o teste montar mais de um.
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(
    ProAnimalApp(
      animals: animals ?? AnimalsController(),
      photoPicker: picker ?? FakePhotoPicker(),
      initialLocation: location,
    ),
  );
  await tester.pumpAndSettle();
}

/// Encontra o campo de texto com o rótulo informado.
Finder textFieldLabeled(String label) => find.descendant(
  of: find.byWidgetPredicate((w) => w is PaTextField && w.label == label),
  matching: find.byType(TextFormField),
);

/// Abre o formulário de cadastro, preenche o nome e salva.
Future<void> createAnimal(WidgetTester tester, String name) async {
  await tester.tap(find.text('Cadastrar animal').first);
  await tester.pumpAndSettle();
  await tester.enterText(textFieldLabeled('Nome do animal'), name);
  await tester.pump();
  await tester.tap(find.text('Salvar rascunho').last);
  await tester.pumpAndSettle();
}

/// Caminho atual do roteador.
String currentPath(WidgetTester tester) =>
    GoRouter.of(tester.element(find.byType(Scaffold).first))
        .routeInformationProvider
        .value
        .uri
        .path;
