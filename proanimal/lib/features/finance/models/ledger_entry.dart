import 'package:freezed_annotation/freezed_annotation.dart';

import 'ledger_type.dart';
import 'receipt.dart';

part 'ledger_entry.freezed.dart';

/// Lançamento como a gestão o vê (ADR 0012). Os campos de [donorName] e
/// [donorShowName] só existem em receitas criadas por doação e vêm de um
/// documento que só administradores leem.
@freezed
abstract class LedgerEntry with _$LedgerEntry {
  const LedgerEntry._();

  const factory LedgerEntry({
    required String id,
    required LedgerType type,

    /// O que a página pública mostra. Em receita de doação é "Doação · nome"
    /// (nome autorizado) ou "Doação anônima".
    required String description,
    required int amountCents,
    required LedgerCategory category,
    required DateTime date,
    required bool isPublic,
    required LedgerSource source,
    required String receiptName,
    required String receiptType,
    required DateTime createdAt,
    required DateTime updatedAt,

    /// Nome real do doador (só equipe).
    String? donorName,

    /// O nome do doador aparece na página pública agora.
    bool? donorShowName,

    /// O doador autorizou divulgar o nome (a equipe só pode divulgar, de novo,
    /// quem autorizou).
    bool? donorAuthorized,
  }) = _LedgerEntry;

  bool get isIncome => type == LedgerType.income;
  bool get fromDonation => source == LedgerSource.donation;

  /// Valor com sinal: positivo na receita, negativo na despesa.
  int get signedCents => isIncome ? amountCents : -amountCents;
}

/// Lançamento a criar ou a regravar (edição). Já normalizado.
@freezed
abstract class NewLedgerEntry with _$NewLedgerEntry {
  const factory NewLedgerEntry({
    required LedgerType type,
    required String description,
    required int amountCents,
    required LedgerCategory category,
    required DateTime date,
    required bool isPublic,

    /// Obrigatório ao criar; na edição, `null` mantém o comprovante atual.
    Receipt? receipt,
  }) = _NewLedgerEntry;
}
