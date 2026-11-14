import '../models/ledger_entry.dart';
import '../models/receipt.dart';

/// Acesso aos lançamentos financeiros (ADR 0012 e 0008).
abstract class FinanceRepository {
  /// Todos os lançamentos, para a gestão, em tempo real. Só administradores
  /// conseguem ler.
  Stream<List<LedgerEntry>> watchAll();

  /// Só os lançamentos públicos, em tempo real. Qualquer pessoa lê.
  Stream<List<LedgerEntry>> watchPublic();

  /// Cria um lançamento manual com o comprovante, no mesmo lote.
  /// Lança `FinanceFailure`.
  Future<void> create(NewLedgerEntry entry);

  /// Edita um lançamento; `entry.receipt` nulo mantém o comprovante.
  Future<void> update(LedgerEntry current, NewLedgerEntry entry);

  /// Mostra ou oculta na prestação de contas pública.
  Future<void> setPublic(LedgerEntry entry, bool isPublic);

  /// Divulga o nome do doador (só quem autorizou) ou volta a anônima.
  Future<void> setNameDisclosed(LedgerEntry entry, bool disclosed);

  /// Exclui. Em receita de doação, a doação volta a Pendente no mesmo lote.
  Future<void> delete(LedgerEntry entry);

  /// Comprovante do lançamento (só administradores; o visitante só lê o de
  /// despesa pública).
  Future<Receipt?> receipt(String id);
}
