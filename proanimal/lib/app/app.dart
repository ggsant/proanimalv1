import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../design_system/design_system.dart';
import '../features/animals/state/animals_controller.dart';
import '../features/animals/state/file_picker_photo_picker.dart';
import '../features/animals/state/photo_picker.dart';
import '../features/animals/state/unsaved_changes_guard.dart';
import 'pro_animal_brand.dart';
import 'router.dart';

/// Raiz do app. Não toca em Firebase: a inicialização fica no `main.dart`.
///
/// Os parâmetros opcionais existem para testes e para trocar a marca.
class ProAnimalApp extends StatefulWidget {
  const ProAnimalApp({
    super.key,
    this.brand = proAnimalBrand,
    this.animals,
    this.photoPicker,
    this.initialLocation = '/',
  });

  final BrandConfig brand;
  final AnimalsController? animals;
  final PhotoPicker? photoPicker;
  final String initialLocation;

  @override
  State<ProAnimalApp> createState() => _ProAnimalAppState();
}

class _ProAnimalAppState extends State<ProAnimalApp> {
  late final AnimalsController _animals;
  late final bool _ownsAnimals;
  late final UnsavedChangesGuard _guard;
  late final GoRouter _router;
  late final PhotoPicker _picker;

  @override
  void initState() {
    super.initState();
    _ownsAnimals = widget.animals == null;
    _animals = widget.animals ?? AnimalsController();
    _guard = UnsavedChangesGuard();
    _picker = widget.photoPicker ?? const FilePickerPhotoPicker();
    _router = createRouter(
      guard: _guard,
      initialLocation: widget.initialLocation,
    );
  }

  @override
  void dispose() {
    _router.dispose();
    if (_ownsAnimals) _animals.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AnimalsController>.value(value: _animals),
        Provider<UnsavedChangesGuard>.value(value: _guard),
        Provider<PhotoPicker>.value(value: _picker),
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
