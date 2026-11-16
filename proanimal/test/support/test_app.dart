import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:proanimal/app/app.dart';
import 'package:proanimal/design_system/design_system.dart';
import 'package:proanimal/features/about/state/external_link_opener.dart';
import 'package:proanimal/features/animals/models/animal.dart';
import 'package:proanimal/features/animals/models/animal_enums.dart';
import 'package:proanimal/features/animals/models/animal_photo.dart';
import 'package:proanimal/features/animals/state/photo_picker.dart';
import 'package:proanimal/features/auth/models/auth_user.dart';
import 'package:proanimal/shared/app_clock.dart';
import 'package:proanimal/features/auth/state/auth_controller.dart';

import 'donation_fakes.dart';
import 'finance_fakes.dart';
import 'fakes.dart';

export 'fakes.dart';

/// Abridor de links falso: só registra os endereços abertos.
class FakeExternalLinkOpener extends ExternalLinkOpener {
  FakeExternalLinkOpener();

  final List<String> opened = [];

  @override
  void open(String url) => opened.add(url);
}

/// Tamanhos de tela usados na validação (largura × altura, em px lógicos).
const phone = Size(360, 780);
const tablet = Size(768, 1024);
const desktop = Size(1280, 800);

/// Administradora já cadastrada nos fakes.
const adminUser = AuthUser(uid: 'uid-ana', email: 'ana@exemplo.test');

// PNG válido de 1 pixel.
final Uint8List kTransparentImage = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAIAAACQd1PeAAAADElEQVR4nGN4nFUIAAPyAb/J/d7nAAAAAElFTkSuQmCC',
);

/// Seletor de foto falso: devolve o arquivo configurado (ou `null` = cancelou).
class FakePhotoPicker extends PhotoPicker {
  FakePhotoPicker([this.file]);

  PickedPhotoFile? file;
  int calls = 0;

  @override
  Future<PickedPhotoFile?> pick() async {
    calls++;
    return file;
  }
}

PickedPhotoFile fakeFile(String name, {int size = 1000}) => PickedPhotoFile(
  name: name,
  sizeInBytes: size,
  readBytes: () async => kTransparentImage,
);

/// Animal completo (publicável), para montar cenários.
Animal completeAnimal(
  String id, {
  String name = 'Thor',
  AnimalStatus status = AnimalStatus.draft,
  DateTime? publishedAt,
  DateTime? updatedAt,
}) => Animal(
  id: id,
  name: name,
  updatedAt: updatedAt ?? DateTime(2026, 11, 7, 10),
  species: AnimalSpecies.dog,
  sex: AnimalSex.male,
  size: AnimalSize.large,
  ageGroup: AnimalAgeGroup.adult,
  ageYears: 4,
  breed: 'SRD',
  description: 'Encontrado na rodoviária, magro e assustado.',
  care: 'Passeios diários e quintal protegido.',
  publicLocation: 'São Carlos',
  availability: AnimalAvailability.available,
  status: status,
  publishedAt: publishedAt,
  photo: AnimalPhoto(fileName: 'thor.jpg', bytes: kTransparentImage),
  internalNotes: 'contato do resgatante',
);

void useScreen(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// Tudo que um teste de tela pode querer mexer.
class TestEnv {
  TestEnv({
    required this.animals,
    required this.adoptions,
    required this.donations,
    required this.donationCatalog,
    required this.finance,
    required this.receiptPicker,
    required this.receiptOpener,
    required this.linkOpener,
    required this.authRepository,
    required this.auth,
    required this.picker,
    required this.compressor,
  });

  final InMemoryAnimalRepository animals;
  final InMemoryAdoptionRepository adoptions;
  final InMemoryDonationRepository donations;
  final InMemoryDonationCatalogRepository donationCatalog;
  final InMemoryFinanceRepository finance;
  final FakeReceiptPicker receiptPicker;
  final FakeReceiptOpener receiptOpener;
  final FakeExternalLinkOpener linkOpener;
  final FakeAuthRepository authRepository;
  final AuthController auth;
  final FakePhotoPicker picker;
  final FakePhotoCompressor compressor;
}

/// Monta o app com fakes. Por padrão a pessoa já está logada como
/// administradora; passe `signedIn: false` para um visitante.
Future<TestEnv> pumpApp(
  WidgetTester tester, {
  Size size = desktop,
  String location = '/',
  bool signedIn = true,
  InMemoryAnimalRepository? animals,
  InMemoryAdoptionRepository? adoptions,
  InMemoryDonationRepository? donations,
  InMemoryDonationCatalogRepository? donationCatalog,
  InMemoryFinanceRepository? finance,
  FakeReceiptPicker? receiptPicker,
  FakeReceiptOpener? receiptOpener,
  FakeExternalLinkOpener? linkOpener,
  AppClock? clock,
  FakePhotoPicker? picker,
  FakePhotoCompressor? compressor,
  bool settle = true,
}) async {
  useScreen(tester, size);
  // Garante um app novo (estado limpo) mesmo se o teste montar mais de um.
  await tester.pumpWidget(const SizedBox());

  final repo = animals ?? InMemoryAnimalRepository();
  final adoptionRepo = adoptions ?? InMemoryAdoptionRepository();
  final donationRepo =
      donations ?? InMemoryDonationRepository(finance: finance);
  final financeRepo = finance ?? donationRepo.finance;
  final receiptPk =
      receiptPicker ?? FakeReceiptPicker(fakeReceiptFile('comprovante.pdf'));
  final receiptOp = receiptOpener ?? FakeReceiptOpener();
  final linkOp = linkOpener ?? FakeExternalLinkOpener();
  final catalogRepo = donationCatalog ?? InMemoryDonationCatalogRepository();
  final authRepo = FakeAuthRepository(signedIn: signedIn ? adminUser : null);
  final auth = AuthController(authRepo);
  await auth.initialize();
  addTearDown(auth.dispose);
  final pk = picker ?? FakePhotoPicker();
  final cp = compressor ?? FakePhotoCompressor();

  await tester.pumpWidget(
    ProAnimalApp(
      authController: auth,
      animalRepository: repo,
      adoptionRepository: adoptionRepo,
      donationRepository: donationRepo,
      donationCatalogRepository: catalogRepo,
      financeRepository: financeRepo,
      clock: clock ?? const AppClock(),
      photoCompressor: cp,
      photoPicker: pk,
      receiptPicker: receiptPk,
      receiptOpener: receiptOp,
      linkOpener: linkOp,
      initialLocation: location,
    ),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
  }
  return TestEnv(
    animals: repo,
    adoptions: adoptionRepo,
    donations: donationRepo,
    donationCatalog: catalogRepo,
    finance: financeRepo,
    receiptPicker: receiptPk,
    receiptOpener: receiptOp,
    linkOpener: linkOp,
    authRepository: authRepo,
    auth: auth,
    picker: pk,
    compressor: cp,
  );
}

/// Encontra o campo de texto com o rótulo informado.
Finder textFieldLabeled(String label) => find.descendant(
  of: find.byWidgetPredicate((w) => w is PaTextField && w.label == label),
  matching: find.byType(TextFormField),
);

/// Caminho atual do roteador.
String currentPath(WidgetTester tester) =>
    GoRouter.of(tester.element(find.byType(Scaffold).first))
        .routeInformationProvider
        .value
        .uri
        .path;

/// Endereço completo atual (com parâmetros).
String currentUri(WidgetTester tester) =>
    GoRouter.of(tester.element(find.byType(Scaffold).first))
        .routeInformationProvider
        .value
        .uri
        .toString();

/// Abre o cadastro, preenche o nome e salva como rascunho.
Future<void> createDraft(WidgetTester tester, String name) async {
  await tester.tap(find.text('Cadastrar animal').first);
  await tester.pumpAndSettle();
  await tester.enterText(textFieldLabeled('Nome do animal'), name);
  await tester.pump();
  await tester.tap(find.text('Salvar rascunho').last);
  await tester.pumpAndSettle();
}

/// Aperta Tab até o foco entrar num widget que satisfaz [inside]. Devolve se
/// chegou (no máximo [limit] tentativas).
Future<bool> tabUntilFocusInside(
  WidgetTester tester,
  bool Function(BuildContext context) inside, {
  int limit = 60,
}) async {
  for (var i = 0; i < limit; i++) {
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    final focusContext = FocusManager.instance.primaryFocus?.context;
    if (focusContext != null && inside(focusContext)) return true;
  }
  return false;
}

/// O campo está com o foco do teclado?
bool fieldHasFocus(WidgetTester tester, String label) => tester
    .widget<EditableText>(
      find.descendant(
        of: textFieldLabeled(label),
        matching: find.byType(EditableText),
      ),
    )
    .focusNode
    .hasFocus;

/// Rola até o elemento ficar visível e atualiza a tela (o `ensureVisible` do
/// teste só aplica a rolagem no próximo quadro).
Future<void> reveal(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump();
}
