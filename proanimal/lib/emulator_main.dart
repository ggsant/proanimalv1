import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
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

/// Roda o app contra os **emuladores locais** do Firebase (Authentication e
/// Firestore), sem tocar no projeto real e sem precisar de `firebase_options.dart`.
/// Somente desenvolvimento.
///
/// 1. `cd firebase && npm run emuladores` (sobe os emuladores; precisa de Java 21)
/// 2. em outro terminal: `cd firebase && npm run semear` (cria a conta de teste)
/// 3. `flutter run -d chrome -t lib/emulator_main.dart`
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  usePathUrlStrategy();

  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: 'chave-de-demonstracao',
      appId: '1:000000000000:web:demonstracao',
      messagingSenderId: '000000000000',
      projectId: 'demo-proanimal',
    ),
  );
  FirebaseFirestore.instance.useFirestoreEmulator('localhost', 8080);
  await FirebaseAuth.instance.useAuthEmulator('localhost', 9099);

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
