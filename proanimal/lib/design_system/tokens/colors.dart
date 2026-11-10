import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import '../brand/brand_config.dart';

/// Cores resolvidas para os componentes: as da marca (vindas do
/// `BrandPalette`) mais as semânticas, fixas.
@immutable
class PaColors {
  const PaColors({
    required this.primary,
    required this.onPrimary,
    required this.accent,
    required this.onAccent,
    required this.accentText,
    required this.soft,
    required this.onSoft,
    required this.background,
    required this.surface,
    required this.ink,
    required this.muted,
    required this.line,
    required this.subtle,
    required this.tint,
    required this.tintLine,
  });

  factory PaColors.fromBrand(BrandPalette p) => PaColors(
    primary: p.primary,
    onPrimary: p.onPrimary,
    accent: p.accent,
    onAccent: p.onAccent,
    accentText: p.accentText,
    soft: p.soft,
    onSoft: p.onSoft,
    background: p.background,
    surface: p.surface,
    ink: p.ink,
    muted: p.muted,
    line: p.line,
    subtle: p.subtle,
    tint: p.tint,
    tintLine: p.tintLine,
  );

  final Color primary;
  final Color onPrimary;
  final Color accent;
  final Color onAccent;
  final Color accentText;
  final Color soft;
  final Color onSoft;
  final Color background;
  final Color surface;
  final Color ink;
  final Color muted;
  final Color line;
  final Color subtle;
  final Color tint;
  final Color tintLine;

  // Semânticas (não dependem da marca).
  static const Color danger = Color(0xFFC3030F);
  static const Color onDanger = Color(0xFFFFFFFF);
  static const Color dangerSoft = Color(0xFFFCE8E9);
  static const Color onDangerSoft = Color(0xFF7A0009);
  static const Color dangerLine = Color(0xFFE9A9AD);

  static const Color success = Color(0xFF1E5A3A);
  static const Color successSoft = Color(0xFFE3F1E8);
  static const Color onSuccessSoft = Color(0xFF1E5A3A);

  static const Color warning = Color(0xFFF9C177);
  static const Color warningSoft = Color(0xFFFFF0D2);
  static const Color onWarningSoft = Color(0xFF5A3A00);

  static const Color info = Color(0xFF1B4F72);
  static const Color infoSoft = Color(0xFFE3EEF7);
  static const Color onInfoSoft = Color(0xFF12354F);

  /// Fundo e texto de elementos desabilitados.
  static const Color disabled = Color(0xFFD8CEC8);
  static const Color onDisabled = Color(0xFF4A3B32);

  /// Fundo de áreas de carregamento/imagem ausente.
  static const Color placeholder = Color(0xFFEFE8E3);

  /// Fundo escurecido atrás de diálogos.
  static const Color scrim = Color(0x80140E0A);
}
