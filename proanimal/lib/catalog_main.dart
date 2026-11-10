import 'package:flutter/material.dart';

import 'app/pro_animal_brand.dart';
import 'design_system/catalog/pa_catalog_app.dart';

/// Catálogo visual do design system (somente desenvolvimento).
///
/// Execute com: `flutter run -d chrome -t lib/catalog_main.dart`
void main() => runApp(const PaCatalogApp(brand: proAnimalBrand));
