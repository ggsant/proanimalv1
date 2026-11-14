import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_web_plugins/url_strategy.dart';

import 'app/app.dart';
import 'features/adoptions/data/firestore_adoption_repository.dart';
import 'features/animals/data/firestore_animal_repository.dart';
import 'features/donations/data/firestore_donation_catalog_repository.dart';
import 'features/donations/data/firestore_donation_repository.dart';
import 'features/finance/data/firestore_finance_repository.dart';
import 'features/animals/data/photo_compressor_factory.dart';
import 'features/auth/data/firebase_auth_repository.dart';
import 'features/auth/state/auth_controller.dart';
import 'firebase_options.dart';

/// Chave pública do reCAPTCHA v3 do App Check (ADR 0010). Não fica no
/// repositório: vem do build (`--dart-define=RECAPTCHA_SITE_KEY=...`). Sem ela
/// o App Check não é ativado (desenvolvimento e testes).
const String _recaptchaSiteKey = String.fromEnvironment('RECAPTCHA_SITE_KEY');

/// Único ponto que liga o app ao Firebase (junto com `features/*/data/`).
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  usePathUrlStrategy();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // App Check: prova ao Firebase que os pedidos vêm do nosso site. Com a
  // fiscalização ligada no console, todo acesso ao Firestore passa a exigir.
  if (_recaptchaSiteKey.isNotEmpty) {
    await FirebaseAppCheck.instance.activate(
      providerWeb: ReCaptchaV3Provider(_recaptchaSiteKey),
    );
  }

  // O estado de login (inclusive a checagem da lista de administradores) é
  // resolvido antes do primeiro desenho, para as rotas não piscarem.
  final auth = AuthController(FirebaseAuthRepository());
  await auth.initialize();

  runApp(
    ProAnimalApp(
      authController: auth,
      animalRepository: FirestoreAnimalRepository(),
      adoptionRepository: FirestoreAdoptionRepository(),
      donationRepository: FirestoreDonationRepository(),
      donationCatalogRepository: FirestoreDonationCatalogRepository(),
      financeRepository: FirestoreFinanceRepository(),
      photoCompressor: createPhotoCompressor(),
    ),
  );
}
