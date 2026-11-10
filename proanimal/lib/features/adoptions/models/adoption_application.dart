import 'package:freezed_annotation/freezed_annotation.dart';

part 'adoption_application.freezed.dart';

/// Limites do formulário de pedido de adoção (espelham as regras do Firestore).
abstract final class AdoptionLimits {
  static const int nameMin = 2;
  static const int nameMax = 120;
  static const int messageMax = 1000;
  static const int emailMax = 254;
  static const int maxAnimalsPerPerson = 3;
}

/// E-mail em minúsculas e sem espaços nas pontas: é com ele que se reconhece
/// a mesma pessoa (um pedido por animal; no máximo 3 animais).
String normalizeEmail(String value) => value.trim().toLowerCase();

/// Só os dígitos do telefone.
String normalizePhone(String value) => value.replaceAll(RegExp(r'\D'), '');

final RegExp _emailPattern = RegExp(r'^[^\s@/]+@[^\s@/]+\.[^\s@/]+$');

bool isValidEmail(String value) {
  final email = normalizeEmail(value);
  return email.length <= AdoptionLimits.emailMax &&
      _emailPattern.hasMatch(email);
}

/// Telefone brasileiro com DDD: 10 ou 11 dígitos.
bool isValidPhone(String value) {
  final digits = normalizePhone(value);
  return digits.length == 10 || digits.length == 11;
}

/// Dados do formulário de pedido, já normalizados, prontos para gravar.
@freezed
abstract class AdoptionApplication with _$AdoptionApplication {
  const AdoptionApplication._();

  const factory AdoptionApplication({
    required String animalId,
    required String name,
    required String phone,
    required String email,
    required String message,
  }) = _AdoptionApplication;

  /// Identificador do pedido: um por animal e por e-mail (ADR 0009).
  String get requestId => '${animalId}_$email';
}
