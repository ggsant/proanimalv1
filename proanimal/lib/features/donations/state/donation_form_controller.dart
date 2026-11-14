import 'package:flutter/foundation.dart';

import '../../../shared/app_clock.dart';
import '../../../shared/formatters.dart';
import '../../../shared/phone.dart';
import '../../finance/models/receipt.dart';
import '../../finance/state/receipt_picker.dart';
import '../../finance/state/receipt_processor.dart';
import '../data/donation_repository.dart';
import '../models/donation.dart';
import '../models/donation_failure.dart';
import '../models/donation_limits.dart';
import '../models/donation_status.dart';
import '../models/donation_type.dart';

enum DonationField {
  amount,
  name,
  phone,
  item,
  quantity,
  method,
  message,
  date,
  receipt,
}

enum DonationFormStatus { editing, sending, sent }

/// Textos dos formulários de doação.
abstract final class DonationTexts {
  static const String privacy =
      'Usaremos seu nome e telefone somente para que o Grupo ProAnimal '
      'confirme a doação com você.';
  static const String sent =
      'Aviso enviado. A equipe vai confirmar o recebimento.';
  static const String notAccepted =
      'Não foi possível enviar o aviso. Confira os dados e tente de novo.';
  static const String receiptMissing = 'Anexe o comprovante (PDF ou imagem).';
  static const String unavailable =
      'Não foi possível enviar agora. Seus dados continuam aqui: confira a '
      'conexão e tente de novo.';
}

/// Formulário de doação, nos dois usos:
/// - **aviso público** (`origin == public`): visitante sem login; a doação
///   nasce pendente, o telefone é obrigatório, o item vem da lista da ONG e há
///   campo-isca e tempo mínimo contra robôs (como no pedido de adoção);
/// - em **doação financeira** (nos dois usos) o **comprovante** é obrigatório
///   (PDF ou imagem; ADR 0012);
/// - **registro manual** (`origin == manual`): administrador; situação e data à
///   escolha, telefone opcional, item em texto livre e mensagem opcional.
///
/// Valida, evita envio duplicado e mantém os dados se o envio falhar.
class DonationFormController extends ChangeNotifier {
  DonationFormController(
    this._repository, {
    required this._receiptPicker,
    required this._receiptProcessor,
    required this.origin,
    this.type = DonationType.money,
    this.paymentMethods = const [],
    this.deliveryOptions = const [],
    this.itemOptions = const [],
    String? initialItem,
    int? initialAmountCents,
    String initialMethod = '',
    this.clock = const AppClock(),
    this.minFillTime = const Duration(seconds: 3),
  }) : _openedAt = clock.now(),
       item = initialItem ?? '',
       amountCents = initialAmountCents,
       method = initialMethod,
       date = DateTime(clock.now().year, clock.now().month, clock.now().day);

  final DonationRepository _repository;
  final ReceiptPicker _receiptPicker;
  final ReceiptProcessor _receiptProcessor;
  final DonationOrigin origin;
  final AppClock clock;
  final DateTime _openedAt;

  /// Antes disso o preenchimento é rápido demais para uma pessoa.
  final Duration minFillTime;

  /// Meios de pagamento (financeira, só no registro manual) e formas de
  /// entrega (materiais) que a ONG cadastrou.
  final List<String> paymentMethods;
  final List<String> deliveryOptions;

  /// A lista de formas que vale para o tipo atual.
  List<String> get methods =>
      type == DonationType.money ? paymentMethods : deliveryOptions;

  /// Itens que o doador pode escolher (aviso público de materiais).
  final List<String> itemOptions;

  bool get isPublic => origin == DonationOrigin.public;

  DonationType type;

  int? amountCents;
  String name = '';
  String phone = '';
  bool showName = false;
  String item;
  String quantity = '';
  String method;
  String message = '';
  DateTime date;
  DonationStatus status = DonationStatus.confirmed;

  /// Campo-isca: invisível para pessoas; só robôs o preenchem.
  String website = '';

  /// Comprovante já preparado (PDF ou imagem reduzida), na doação financeira.
  Receipt? receipt;
  String? _receiptError;
  bool _pickingReceipt = false;

  DonationFormStatus _status = DonationFormStatus.editing;
  String? _submitError;
  bool _attempted = false;

  DonationFormStatus get formStatus => _status;
  bool get isPickingReceipt => _pickingReceipt;
  bool get isSending => _status == DonationFormStatus.sending;
  bool get isSent => _status == DonationFormStatus.sent;
  String? get submitError => _submitError;

  void setType(DonationType value) {
    if (type == value) return;
    type = value;
    method = '';
    notifyListeners();
  }

  void setAmountCents(int? value) => _set(() => amountCents = value);
  void setName(String value) => _set(() => name = value);
  void setPhone(String value) => _set(() => phone = value);
  void setShowName(bool value) {
    showName = value;
    notifyListeners();
  }

  void setItem(String value) {
    item = value;
    notifyListeners();
  }

  void setQuantity(String value) {
    quantity = value;
    // O contador de caracteres acompanha a digitação desde a primeira letra.
    notifyListeners();
  }

  void setMethod(String value) {
    method = value;
    notifyListeners();
  }

  void setMessage(String value) => _set(() => message = value);
  void setDate(DateTime value) {
    date = value;
    notifyListeners();
  }

  void setStatus(DonationStatus value) {
    status = value;
    notifyListeners();
  }

  void setWebsite(String value) => website = value;

  /// Abre o seletor e prepara o arquivo. Recusas aparecem junto do campo.
  Future<void> pickReceipt() async {
    if (_pickingReceipt || isSending) return;
    _pickingReceipt = true;
    notifyListeners();
    try {
      final file = await _receiptPicker.pick();
      if (file == null) return;
      try {
        receipt = await _receiptProcessor.process(file);
        _receiptError = null;
      } on ReceiptException catch (error) {
        _receiptError = error.message;
      }
    } finally {
      _pickingReceipt = false;
      notifyListeners();
    }
  }

  void removeReceipt() {
    receipt = null;
    _receiptError = null;
    notifyListeners();
  }

  void _set(VoidCallback change) {
    change();
    // Depois da primeira tentativa, os erros acompanham a digitação.
    if (_attempted) notifyListeners();
  }

  /// Campos que valem para o tipo atual, na ordem da tela.
  List<DonationField> get fields => [
    if (type == DonationType.money) DonationField.amount,
    if (type == DonationType.money) DonationField.receipt,
    if (type == DonationType.materials) ...[
      DonationField.item,
      DonationField.quantity,
    ],
    DonationField.name,
    DonationField.phone,
    if (type == DonationType.materials || !isPublic) DonationField.method,
    if (!isPublic) DonationField.date,
    if (!isPublic) DonationField.message,
  ];

  /// Erro do campo, ou `null`. Só aparece depois da primeira tentativa.
  String? errorFor(DonationField field) {
    // A recusa do arquivo aparece assim que a pessoa o escolhe.
    if (field == DonationField.receipt && _receiptError != null) {
      return _receiptError;
    }
    return _attempted ? _validate(field) : null;
  }

  String? _validate(DonationField field) => switch (field) {
    DonationField.amount =>
      amountCents == null ||
              amountCents! < DonationLimits.amountMinCents ||
              amountCents! > DonationLimits.amountMaxCents
          ? 'Informe um valor entre ${formatBrl(DonationLimits.amountMinCents)} '
                'e ${formatBrl(DonationLimits.amountMaxCents)}.'
          : null,
    DonationField.name =>
      name.trim().length < DonationLimits.nameMin
          ? 'Informe seu nome.'
          : name.trim().length > DonationLimits.nameMax
          ? 'Use até ${DonationLimits.nameMax} caracteres.'
          : null,
    DonationField.phone =>
      phone.trim().isEmpty && !isPublic
          ? null
          : isValidPhone(phone)
          ? null
          : 'Informe um telefone com DDD, com 10 ou 11 números.',
    DonationField.item =>
      item.trim().isEmpty
          ? 'Escolha o item.'
          : isPublic && !itemOptions.contains(item)
          ? 'Escolha um dos itens da lista.'
          : item.trim().length > DonationLimits.itemMax
          ? 'Use até ${DonationLimits.itemMax} caracteres.'
          : null,
    DonationField.quantity =>
      quantity.trim().isEmpty
          ? 'Informe a quantidade, como 10 kg ou 3 caixas.'
          : quantity.trim().length > DonationLimits.quantityMax
          ? 'Use até ${DonationLimits.quantityMax} caracteres.'
          : null,
    DonationField.method =>
      method.isEmpty || !methods.contains(method)
          ? (type == DonationType.money
                ? 'Escolha o meio de pagamento.'
                : 'Escolha como entregar.')
          : null,
    DonationField.message =>
      message.trim().length > DonationLimits.messageMax
          ? 'Use até ${DonationLimits.messageMax} caracteres.'
          : null,
    DonationField.date =>
      date.isAfter(clock.now()) ? 'A data não pode ser futura.' : null,
    DonationField.receipt =>
      receipt == null ? DonationTexts.receiptMissing : null,
  };

  DonationField? _firstInvalid() {
    for (final field in fields) {
      if (_validate(field) != null) return field;
    }
    return null;
  }

  bool get _looksLikeBot =>
      website.trim().isNotEmpty ||
      clock.now().difference(_openedAt) < minFillTime;

  /// Valida e envia. Devolve o primeiro campo com erro (para levar o foco até
  /// ele) ou `null`. Toques repetidos enquanto envia são ignorados.
  Future<DonationField?> submit() async {
    if (isSending || isSent) return null;
    _attempted = true;
    _submitError = null;
    final invalid = _firstInvalid();
    if (invalid != null) {
      notifyListeners();
      return invalid;
    }
    _status = DonationFormStatus.sending;
    notifyListeners();

    if (isPublic && _looksLikeBot) {
      // Finge sucesso: nada é gravado e o robô não sabe por quê.
      _status = DonationFormStatus.sent;
      notifyListeners();
      return null;
    }

    final money = type == DonationType.money;
    try {
      await _repository.submit(
        NewDonation(
          type: type,
          donorName: name.trim(),
          phone: normalizePhone(phone),
          showName: showName,
          // O aviso público de dinheiro é sempre um Pix feito fora do site.
          method: isPublic && money ? DonationConstants.pixMethod : method,
          origin: origin,
          status: isPublic ? DonationStatus.pending : status,
          donatedAt: isPublic ? null : date,
          amountCents: money ? amountCents : null,
          itemName: money ? null : item.trim(),
          quantity: money ? null : quantity.trim(),
          message: !isPublic && message.trim().isNotEmpty
              ? message.trim()
              : null,
          receipt: money ? receipt : null,
        ),
      );
      _status = DonationFormStatus.sent;
    } on DonationFailure catch (failure) {
      _status = DonationFormStatus.editing;
      _submitError = failure.kind == DonationFailureKind.notAccepted
          ? DonationTexts.notAccepted
          : DonationTexts.unavailable;
    } catch (_) {
      _status = DonationFormStatus.editing;
      _submitError = DonationTexts.unavailable;
    }
    notifyListeners();
    return null;
  }
}
