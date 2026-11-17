import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../design_system.dart';
import 'pa_catalog_sections.dart';

/// Catálogo visual do design system, para desenvolvimento.
///
/// Não faz parte do app público: abra com
/// `flutter run -d chrome -t lib/catalog_main.dart`.
class PaCatalogApp extends StatelessWidget {
  const PaCatalogApp({super.key, required this.brand});

  final BrandConfig brand;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Catálogo · ${brand.name}',
      debugShowCheckedModeBanner: false,
      theme: buildPaTheme(brand),
      locale: const Locale('pt', 'BR'),
      supportedLocales: const [Locale('pt', 'BR')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const PaCatalogPage(),
    );
  }
}

class PaCatalogPage extends StatelessWidget {
  const PaCatalogPage({super.key});

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    return Scaffold(
      body: SingleChildScrollView(
        child: PaContentContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(
                  'Catálogo do design system',
                  style: context.windowSize == PaWindowSize.compact
                      ? pa.text.displaySmall
                      : pa.text.displayLarge,
                ),
              ),
              const SizedBox(height: PaSpace.sm),
              Text(
                'Marca atual: ${pa.brand.name}. Largura atual: '
                '${MediaQuery.sizeOf(context).width.round()} px '
                '(${context.windowSize.name}). Os estados de hover, foco e '
                'pressionado dos botões estão forçados nas linhas indicadas; '
                'nos demais componentes, passe o mouse, use Tab e clique.',
                style: pa.text.bodySmall,
              ),
              const SizedBox(height: PaSpace.xl),
              const CatalogBrandSection(),
              const CatalogColorsSection(),
              const CatalogTypographySection(),
              const CatalogButtonsSection(),
              const CatalogFieldsSection(),
              const CatalogBadgesAndFeedbackSection(),
              const CatalogSectionsAndEmptySection(),
              const CatalogImageGallerySection(),
              const CatalogPhotoPasswordGridSection(),
              const CatalogNavigationSearchSection(),
              const CatalogSummaryAndAvatarSection(),
              const CatalogHomeSection(),
              const CatalogDialogSection(),
              const CatalogLayoutSection(),
            ],
          ),
        ),
      ),
    );
  }
}
