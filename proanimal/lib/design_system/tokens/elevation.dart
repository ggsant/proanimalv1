import 'package:flutter/painting.dart';

/// Sombras do design system.
abstract final class PaElevation {
  static const List<BoxShadow> card = [
    BoxShadow(color: Color(0x14563929), blurRadius: 20, offset: Offset(0, 4)),
  ];

  static const List<BoxShadow> overlay = [
    BoxShadow(color: Color(0x4D000000), blurRadius: 50, offset: Offset(0, 20)),
  ];

  static const List<BoxShadow> bottomBar = [
    BoxShadow(color: Color(0x14281910), blurRadius: 20, offset: Offset(0, -6)),
  ];
}
