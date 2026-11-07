import 'package:flutter/painting.dart';

import '../design_system/design_system.dart';

/// Configuração da marca Pró Animal (Grupo ProAnimal de São Carlos).
///
/// É o único lugar com nome, logo, paleta e fontes da marca. Para outra
/// organização (white label), forneça outro `BrandConfig` ao `ProAnimalApp`.
const BrandConfig proAnimalBrand = BrandConfig(
  name: 'Pró Animal',
  organization: 'Grupo ProAnimal de São Carlos',
  logoAsset: 'assets/brand/logotipo-grupo-proanimal.svg',
  logoSemanticLabel: 'Logotipo do Grupo ProAnimal de São Carlos',
  headingFontFamily: 'BricolageGrotesque',
  bodyFontFamily: 'Figtree',
  palette: BrandPalette(
    primary: Color(0xFF563929),
    onPrimary: Color(0xFFFFFFFF),
    accent: Color(0xFFE36A71),
    onAccent: Color(0xFF141414),
    accentText: Color(0xFFB13E46),
    soft: Color(0xFFFBBFAE),
    onSoft: Color(0xFF563929),
    background: Color(0xFFFBFAFA),
    surface: Color(0xFFFFFFFF),
    ink: Color(0xFF141414),
    muted: Color(0xFF6A5B52),
    line: Color(0xFFE7DFDA),
    subtle: Color(0xFFF4EEEA),
    tint: Color(0xFFF3EBE6),
    tintLine: Color(0xFFCDB9AD),
  ),
);
