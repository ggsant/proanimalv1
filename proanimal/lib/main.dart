import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_web_plugins/url_strategy.dart';

import 'app/app.dart';
import 'features/animals/data/firestore_animal_repository.dart';
import 'features/animals/data/photo_compressor_factory.dart';
import 'features/auth/data/firebase_auth_repository.dart';
import 'features/auth/state/auth_controller.dart';
import 'firebase_options.dart';

/// Único ponto que liga o app ao Firebase (junto com `features/*/data/`).
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  usePathUrlStrategy();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // O estado de login (inclusive a checagem da lista de administradores) é
  // resolvido antes do primeiro desenho, para as rotas não piscarem.
  final auth = AuthController(FirebaseAuthRepository());
  await auth.initialize();

  runApp(
    ProAnimalApp(
      authController: auth,
      animalRepository: FirestoreAnimalRepository(),
      photoCompressor: createPhotoCompressor(),
    ),
  );
}
