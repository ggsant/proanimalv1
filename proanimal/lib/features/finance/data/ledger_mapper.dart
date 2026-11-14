import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/ledger_entry.dart';
import '../models/ledger_type.dart';
import '../models/receipt.dart';

/// Converte lançamentos e comprovantes de e para documentos do Firestore
/// (ADR 0012). Funções puras.
abstract final class LedgerMapper {
  static const String anonymousDescription = 'Doação anônima';

  /// Texto público de uma receita de doação: o nome só aparece se o doador
  /// autorizou e a equipe não voltou a anônima.
  static String donationDescription({
    required String donorName,
    required bool showName,
  }) => showName ? 'Doação · $donorName' : anonymousDescription;

  /// Documento `ledger/{id}` novo (registro manual).
  static Map<String, Object?> toCreateData(
    NewLedgerEntry e, {
    required Object serverTime,
  }) {
    final receipt = e.receipt!;
    return {
      'type': e.type.code,
      'description': e.description,
      'amountCents': e.amountCents,
      'category': e.category.code,
      'date': Timestamp.fromDate(e.date),
      'isPublic': e.isPublic,
      'source': LedgerSource.manual.code,
      'receiptName': receipt.name,
      'receiptType': receipt.contentType,
      'createdAt': serverTime,
      'updatedAt': serverTime,
    };
  }

  /// Campos que a edição regrava. Em receita de doação só mudam a categoria,
  /// o comprovante e "público" (a descrição é fixa; ver as regras).
  static Map<String, Object?> toUpdateData(
    LedgerEntry current,
    NewLedgerEntry e, {
    required Object serverTime,
  }) {
    final receipt = e.receipt;
    return {
      if (!current.fromDonation) ...{
        'type': e.type.code,
        'description': e.description,
        'amountCents': e.amountCents,
        'date': Timestamp.fromDate(e.date),
      },
      'category': e.category.code,
      'isPublic': e.isPublic,
      if (receipt != null) ...{
        'receiptName': receipt.name,
        'receiptType': receipt.contentType,
      },
      'updatedAt': serverTime,
    };
  }

  /// Receita criada ao confirmar uma doação financeira. O id é o da doação.
  static Map<String, Object?> toDonationLedgerData({
    required String donorName,
    required bool showName,
    required int amountCents,
    required Object serverTime,
    required DateTime date,
    required String receiptName,
    required String receiptType,
  }) => {
    'type': LedgerType.income.code,
    'description': donationDescription(
      donorName: donorName,
      showName: showName,
    ),
    'amountCents': amountCents,
    'category': LedgerCategory.donations.code,
    'date': Timestamp.fromDate(date),
    'isPublic': true,
    'source': LedgerSource.donation.code,
    'receiptName': receiptName,
    'receiptType': receiptType,
    'createdAt': serverTime,
    'updatedAt': serverTime,
  };

  /// Dados internos da receita de doação (só administradores leem).
  static Map<String, Object?> toPrivateData({
    required String donorName,
    required bool showName,
  }) => {'donorName': donorName, 'showName': showName, 'authorized': showName};

  static Map<String, Object?> toReceiptData(Receipt r) => {
    'bytes': Blob(r.bytes),
    'contentType': r.contentType,
    'name': r.name,
  };

  static Receipt? receiptFromData(Map<String, Object?>? data) {
    if (data == null) return null;
    final blob = data['bytes'];
    if (blob is! Blob) return null;
    return Receipt(
      name: (data['name'] as String?) ?? 'comprovante',
      contentType: (data['contentType'] as String?) ?? 'application/pdf',
      bytes: Uint8List.fromList(blob.bytes),
    );
  }

  static LedgerEntry fromData(
    String id,
    Map<String, Object?> data, {
    Map<String, Object?>? private,
    required DateTime now,
  }) => LedgerEntry(
    id: id,
    type: LedgerType.fromCode(data['type']),
    description: (data['description'] as String?) ?? '',
    amountCents: (data['amountCents'] as num?)?.toInt() ?? 0,
    category: LedgerCategory.fromCode(data['category']),
    date: _date(data['date']) ?? now,
    isPublic: data['isPublic'] == true,
    source: LedgerSource.fromCode(data['source']),
    receiptName: (data['receiptName'] as String?) ?? '',
    receiptType: (data['receiptType'] as String?) ?? '',
    // O horário do servidor ainda pode faltar num lançamento recém-gravado.
    createdAt: _date(data['createdAt']) ?? now,
    updatedAt: _date(data['updatedAt']) ?? now,
    donorName: private?['donorName'] as String?,
    donorShowName: private == null ? null : private['showName'] == true,
    donorAuthorized: private == null ? null : private['authorized'] == true,
  );

  static DateTime? _date(Object? value) =>
      value is Timestamp ? value.toDate() : (value is DateTime ? value : null);
}
