import 'package:flutter/foundation.dart';

import '../../../shared/app_clock.dart';
import '../data/adoption_repository.dart';
import '../models/adoption_application.dart';
import '../models/adoption_failure.dart';

enum AdoptionField { name, phone, email, message }

enum AdoptionFormStatus { editing, sending, sent }

/// Textos do formulário de pedido.
abstract final class AdoptionTexts {
  static const String messageQuestion =
      'O que fez você querer adotar este animal e como imagina que ele fará '
      'parte da sua vida?';
  static const String privacy =
      'Usaremos seus dados somente para que o Grupo ProAnimal entre em '
      'contato sobre este pedido.';
  static const String notAccepted =
      'Não foi possível registrar este pedido. Isso acontece quando este '
      'e-mail já pediu este animal ou já pediu 3 animais. Se for o seu caso, '
      'a ONG entrará em contato; se não for, tente de novo mais tarde ou '
      'fale com a ONG.';
  static const String unavailable =
      'Não foi possível enviar agora. Seus dados continuam aqui: confira a '
      'conexão e tente de novo.';
}

/// Estado do formulário "Quero adotar": valida, evita envio duplicado, mantém
/// os dados quando o envio falha e descarta robôs (campo-isca preenchido ou
/// preenchimento rápido demais) sem avisar.
class AdoptionFormController extends ChangeNotifier {
  AdoptionFormController(
    this._repository, {
    required this.animalId,
    AppClock clock = const AppClock(),
    this.minFillTime = const Duration(seconds: 3),
  }) : _clock = clock,
       _openedAt = clock.now();

  final AdoptionRepository _repository;
  final String animalId;
  final AppClock _clock;
  final DateTime _openedAt;

  /// Antes disso o preenchimento é rápido demais para uma pessoa.
  final Duration minFillTime;

  String name = '';
  String phone = '';
  String email = '';
  String message = '';

  /// Campo-isca: invisível para pessoas; só robôs o preenchem.
  String website = '';

  AdoptionFormStatus _status = AdoptionFormStatus.editing;
  String? _submitError;
  bool _attempted = false;

  AdoptionFormStatus get status => _status;
  bool get isSending => _status == AdoptionFormStatus.sending;
  bool get isSent => _status == AdoptionFormStatus.sent;

  /// Mensagem de falha do último envio (os dados continuam no formulário).
  String? get submitError => _submitError;

  void setName(String value) => _set(() => name = value);
  void setPhone(String value) => _set(() => phone = value);
  void setEmail(String value) => _set(() => email = value);
  void setMessage(String value) {
    message = value;
    // O contador de caracteres acompanha a digitação desde a primeira letra.
    notifyListeners();
  }

  void setWebsite(String value) => website = value;

  void _set(VoidCallback change) {
    change();
    // Depois da primeira tentativa, os erros acompanham a digitação.
    if (_attempted) notifyListeners();
  }

  /// Erro do campo, ou `null`. Só aparece depois da primeira tentativa de envio.
  String? errorFor(AdoptionField field) => _attempted ? _validate(field) : null;

  String? _validate(AdoptionField field) => switch (field) {
    AdoptionField.name =>
      name.trim().length < AdoptionLimits.nameMin
          ? 'Informe seu nome completo.'
          : name.trim().length > AdoptionLimits.nameMax
          ? 'Use até ${AdoptionLimits.nameMax} caracteres.'
          : null,
    AdoptionField.phone =>
      isValidPhone(phone)
          ? null
          : 'Informe um telefone com DDD, com 10 ou 11 números.',
    AdoptionField.email =>
      isValidEmail(email)
          ? null
          : 'Informe um e-mail válido, como nome@exemplo.test.',
    AdoptionField.message =>
      message.trim().isEmpty
          ? 'Conte o que fez você querer adotar este animal.'
          : message.trim().length > AdoptionLimits.messageMax
          ? 'Use até ${AdoptionLimits.messageMax} caracteres.'
          : null,
  };

  AdoptionField? _firstInvalid() {
    for (final field in AdoptionField.values) {
      if (_validate(field) != null) return field;
    }
    return null;
  }

  bool get _looksLikeBot =>
      website.trim().isNotEmpty ||
      _clock.now().difference(_openedAt) < minFillTime;

  /// Valida e envia. Devolve o primeiro campo com erro (para levar o foco até
  /// ele) ou `null`. Toques repetidos enquanto envia são ignorados.
  Future<AdoptionField?> submit() async {
    if (isSending || isSent) return null;
    _attempted = true;
    _submitError = null;
    final invalid = _firstInvalid();
    if (invalid != null) {
      notifyListeners();
      return invalid;
    }
    _status = AdoptionFormStatus.sending;
    notifyListeners();

    if (_looksLikeBot) {
      // Finge sucesso: nada é gravado e o robô não sabe por quê.
      _status = AdoptionFormStatus.sent;
      notifyListeners();
      return null;
    }

    try {
      await _repository.submit(
        AdoptionApplication(
          animalId: animalId,
          name: name.trim(),
          phone: normalizePhone(phone),
          email: normalizeEmail(email),
          message: message.trim(),
        ),
      );
      _status = AdoptionFormStatus.sent;
    } on AdoptionFailure catch (failure) {
      _status = AdoptionFormStatus.editing;
      _submitError = failure.kind == AdoptionFailureKind.notAccepted
          ? AdoptionTexts.notAccepted
          : AdoptionTexts.unavailable;
    } catch (_) {
      _status = AdoptionFormStatus.editing;
      _submitError = AdoptionTexts.unavailable;
    }
    notifyListeners();
    return null;
  }
}
