import 'package:flutter/foundation.dart';

import '../../../shared/app_clock.dart';
import '../../../shared/formatters.dart';
import '../data/finance_repository.dart';
import '../models/finance_failure.dart';
import '../models/finance_limits.dart';
import '../models/ledger_entry.dart';
import '../models/ledger_type.dart';
import '../models/receipt.dart';
import 'receipt_picker.dart';
import 'receipt_processor.dart';

enum LedgerField { description, amount, date, receipt }

enum LedgerFormStatus { editing, saving, saved }

/// Textos do formulário de lançamento.
abstract final class LedgerTexts {
  static const String receiptMissing = 'Anexe o comprovante (PDF ou imagem).';
  static const String receiptPublicNotice =
      'Comprovantes de despesas públicas ficam visíveis a qualquer pessoa; '
      'não envie documentos com dados pessoais.';
  static const String notAccepted =
      'Não foi possível salvar. Confira os dados e tente de novo.';
  static const String unavailable =
      'Não foi possível salvar agora. Seus dados continuam aqui: confira a '
      'conexão e tente de novo.';
}

/// Formulário de lançamento: novo (`editing == null`) ou edição. Valida,
/// evita envio duplicado e mantém os dados se a gravação falhar. Em receita
/// criada por doação só a categoria, o comprovante e "público" mudam.
class LedgerFormController extends ChangeNotifier {
  LedgerFormController(
    this._repository, {
    required this._receiptPicker,
    required this._receiptProcessor,
    this.editing,
    this.clock = const AppClock(),
  }) : type = editing?.type ?? LedgerType.expense,
       description = editing?.description ?? '',
       amountCents = editing?.amountCents,
       category = editing?.category ?? LedgerCategory.other,
       date =
           editing?.date ??
           DateTime(clock.now().year, clock.now().month, clock.now().day),
       isPublic = editing?.isPublic ?? true;

  final FinanceRepository _repository;
  final ReceiptPicker _receiptPicker;
  final ReceiptProcessor _receiptProcessor;
  final LedgerEntry? editing;
  final AppClock clock;

  bool get isEditing => editing != null;

  /// Receita criada por doação: descrição, valor, tipo e data não mudam.
  bool get isLocked => editing?.fromDonation ?? false;

  LedgerType type;
  String description;
  int? amountCents;
  LedgerCategory category;
  DateTime date;
  bool isPublic;

  /// Comprovante novo (na edição, `null` mantém o que já existe).
  Receipt? receipt;
  String? _receiptError;
  bool _pickingReceipt = false;

  LedgerFormStatus _status = LedgerFormStatus.editing;
  String? _submitError;
  bool _attempted = false;

  LedgerFormStatus get formStatus => _status;
  bool get isSaving => _status == LedgerFormStatus.saving;
  bool get isSaved => _status == LedgerFormStatus.saved;
  bool get isPickingReceipt => _pickingReceipt;
  String? get submitError => _submitError;

  /// Nome do comprovante mostrado no campo.
  String? get receiptName => receipt?.name ?? editing?.receiptName;

  void setType(LedgerType value) {
    type = value;
    notifyListeners();
  }

  void setDescription(String value) => _set(() => description = value);
  void setAmountCents(int? value) => _set(() => amountCents = value);
  void setCategory(LedgerCategory value) {
    category = value;
    notifyListeners();
  }

  void setDate(DateTime value) {
    date = value;
    notifyListeners();
  }

  void setPublic(bool value) {
    isPublic = value;
    notifyListeners();
  }

  void _set(VoidCallback change) {
    change();
    if (_attempted) notifyListeners();
  }

  Future<void> pickReceipt() async {
    if (_pickingReceipt || isSaving) return;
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

  /// Campos editáveis, na ordem da tela.
  List<LedgerField> get fields => [
    if (!isLocked) LedgerField.description,
    if (!isLocked) LedgerField.amount,
    if (!isLocked) LedgerField.date,
    LedgerField.receipt,
  ];

  String? errorFor(LedgerField field) {
    if (field == LedgerField.receipt && _receiptError != null) {
      return _receiptError;
    }
    return _attempted ? _validate(field) : null;
  }

  String? _validate(LedgerField field) => switch (field) {
    LedgerField.description =>
      description.trim().length < FinanceLimits.descriptionMin
          ? 'Descreva o lançamento.'
          : description.trim().length > FinanceLimits.descriptionMax
          ? 'Use até ${FinanceLimits.descriptionMax} caracteres.'
          : null,
    LedgerField.amount =>
      amountCents == null ||
              amountCents! < FinanceLimits.amountMinCents ||
              amountCents! > FinanceLimits.amountMaxCents
          ? 'Informe um valor entre ${formatBrl(FinanceLimits.amountMinCents)} '
                'e ${formatBrl(FinanceLimits.amountMaxCents)}.'
          : null,
    LedgerField.date =>
      date.isAfter(clock.now()) ? 'A data não pode ser futura.' : null,
    LedgerField.receipt =>
      receiptName == null ? LedgerTexts.receiptMissing : null,
  };

  LedgerField? _firstInvalid() {
    for (final field in fields) {
      if (_validate(field) != null) return field;
    }
    return null;
  }

  /// Valida e grava. Devolve o primeiro campo com erro (para levar o foco) ou
  /// `null`. Toques repetidos enquanto grava são ignorados.
  Future<LedgerField?> submit() async {
    if (isSaving || isSaved) return null;
    _attempted = true;
    _submitError = null;
    final invalid = _firstInvalid();
    if (invalid != null) {
      notifyListeners();
      return invalid;
    }
    _status = LedgerFormStatus.saving;
    notifyListeners();
    try {
      final entry = NewLedgerEntry(
        type: type,
        description: description.trim(),
        amountCents: amountCents ?? 0,
        category: category,
        date: date,
        isPublic: isPublic,
        receipt: receipt,
      );
      final current = editing;
      if (current == null) {
        await _repository.create(entry);
      } else {
        await _repository.update(current, entry);
      }
      _status = LedgerFormStatus.saved;
    } on FinanceFailure catch (failure) {
      _status = LedgerFormStatus.editing;
      _submitError = failure.kind == FinanceFailureKind.notAccepted
          ? LedgerTexts.notAccepted
          : LedgerTexts.unavailable;
    } catch (_) {
      _status = LedgerFormStatus.editing;
      _submitError = LedgerTexts.unavailable;
    }
    notifyListeners();
    return null;
  }
}
