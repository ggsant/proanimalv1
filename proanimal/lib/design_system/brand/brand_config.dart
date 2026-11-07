import 'package:flutter/painting.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'brand_config.freezed.dart';

/// Paleta de uma marca. Toda cor "de marca" usada pelos componentes vem daqui.
///
/// As cores semânticas (erro, alerta, informação, sucesso) ficam em
/// `PaColors` e não mudam com a marca.
@freezed
abstract class BrandPalette with _$BrandPalette {
  const factory BrandPalette({
    /// Cor principal (botões principais, títulos, menu da gestão).
    required Color primary,
    required Color onPrimary,

    /// Cor de destaque (coral).
    required Color accent,
    required Color onAccent,

    /// Variante do destaque com contraste suficiente para texto sobre o fundo.
    required Color accentText,

    /// Tom suave (pêssego) para selos e áreas de apoio.
    required Color soft,
    required Color onSoft,
    required Color background,
    required Color surface,

    /// Texto principal.
    required Color ink,

    /// Texto secundário.
    required Color muted,
    required Color line,

    /// Fundo neutro de realce (hover).
    required Color subtle,

    /// Fundo e borda de áreas internas (não públicas).
    required Color tint,
    required Color tintLine,
  }) = _BrandPalette;
}

/// Configuração de uma marca (white label): nome, logo, paleta e fontes.
///
/// Os componentes não conhecem valores da marca; leem esta configuração pelo
/// tema. Para outra organização, basta fornecer outro `BrandConfig`.
@freezed
abstract class BrandConfig with _$BrandConfig {
  const factory BrandConfig({
    /// Nome público do produto (ex.: "Pró Animal").
    required String name,

    /// Nome da organização atendida.
    required String organization,

    /// Caminho do logo em SVG nos assets.
    required String logoAsset,

    /// Descrição do logo para leitores de tela.
    required String logoSemanticLabel,
    required String headingFontFamily,
    required String bodyFontFamily,
    required BrandPalette palette,
  }) = _BrandConfig;
}
