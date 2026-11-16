import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../design_system/design_system.dart';
import '../features/adoptions/data/adoption_repository.dart';
import '../features/animals/data/animal_repository.dart';
import '../features/about/state/external_link_opener.dart';
import '../features/about/state/external_link_opener_factory.dart';
import '../features/donations/data/donation_catalog_repository.dart';
import '../features/donations/data/donation_repository.dart';
import '../features/finance/data/finance_repository.dart';
import '../features/finance/state/file_picker_receipt_picker.dart';
import '../features/finance/state/receipt_opener.dart';
import '../features/finance/state/receipt_opener_factory.dart';
import '../features/finance/state/receipt_picker.dart';
import '../features/finance/state/receipt_processor.dart';
import '../features/animals/data/photo_compressor.dart';
import '../features/animals/state/file_picker_photo_picker.dart';
import '../features/animals/state/photo_picker.dart';
import '../features/animals/state/unsaved_changes_guard.dart';
import '../features/auth/state/auth_controller.dart';
import '../shared/app_clock.dart';
import 'pro_animal_brand.dart';
import 'router.dart';

/// Raiz do app. Não importa pacotes do Firebase: quem monta o app (o
/// `main.dart`) entrega o login e os repositórios.
///
/// [authController] precisa estar inicializado (`initialize`) antes do
/// `runApp`, para as rotas já nascerem com o estado de login certo.
class ProAnimalApp extends StatefulWidget {
  const ProAnimalApp({
    super.key,
    required this.authController,
    required this.animalRepository,
    required this.adoptionRepository,
    required this.donationRepository,
    required this.donationCatalogRepository,
    required this.financeRepository,
    required this.photoCompressor,
    this.brand = proAnimalBrand,
    this.photoPicker,
    this.receiptPicker,
    this.receiptOpener,
    this.linkOpener,
    this.initialLocation = '/',
    this.clock = const AppClock(),
  });

  final AuthController authController;
  final AnimalRepository animalRepository;
  final AdoptionRepository adoptionRepository;
  final DonationRepository donationRepository;
  final DonationCatalogRepository donationCatalogRepository;
  final FinanceRepository financeRepository;
  final PhotoCompressor photoCompressor;
  final BrandConfig brand;
  final PhotoPicker? photoPicker;
  final ReceiptPicker? receiptPicker;
  final ReceiptOpener? receiptOpener;
  final ExternalLinkOpener? linkOpener;
  final String initialLocation;

  /// Relógio do app (os testes entregam um controlável).
  final AppClock clock;

  @override
  State<ProAnimalApp> createState() => _ProAnimalAppState();
}

class _ProAnimalAppState extends State<ProAnimalApp> {
  late final UnsavedChangesGuard _guard;
  late final GoRouter _router;
  late final PhotoPicker _picker;
  late final ReceiptPicker _receiptPicker;
  late final ReceiptOpener _receiptOpener;
  late final ExternalLinkOpener _linkOpener;

  @override
  void initState() {
    super.initState();
    _guard = UnsavedChangesGuard();
    _picker = widget.photoPicker ?? const FilePickerPhotoPicker();
    _receiptPicker = widget.receiptPicker ?? const FilePickerReceiptPicker();
    _receiptOpener = widget.receiptOpener ?? createReceiptOpener();
    _linkOpener = widget.linkOpener ?? createExternalLinkOpener();
    _router = createRouter(
      auth: widget.authController,
      guard: _guard,
      initialLocation: widget.initialLocation,
    );
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthController>.value(
          value: widget.authController,
        ),
        Provider<AnimalRepository>.value(value: widget.animalRepository),
        Provider<AdoptionRepository>.value(value: widget.adoptionRepository),
        Provider<DonationRepository>.value(value: widget.donationRepository),
        Provider<DonationCatalogRepository>.value(
          value: widget.donationCatalogRepository,
        ),
        Provider<FinanceRepository>.value(value: widget.financeRepository),
        Provider<AppClock>.value(value: widget.clock),
        Provider<PhotoCompressor>.value(value: widget.photoCompressor),
        Provider<UnsavedChangesGuard>.value(value: _guard),
        Provider<PhotoPicker>.value(value: _picker),
        Provider<ReceiptPicker>.value(value: _receiptPicker),
        Provider<ReceiptOpener>.value(value: _receiptOpener),
        Provider<ExternalLinkOpener>.value(value: _linkOpener),
        Provider<ReceiptProcessor>.value(
          value: ReceiptProcessor(widget.photoCompressor),
        ),
      ],
      child: MaterialApp.router(
        title: widget.brand.name,
        debugShowCheckedModeBanner: false,
        theme: buildPaTheme(widget.brand),
        // Interface somente em português do Brasil.
        locale: const Locale('pt', 'BR'),
        supportedLocales: const [Locale('pt', 'BR')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        routerConfig: _router,
      ),
    );
  }
}
