import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../shared/app_clock.dart';
import '../../../shared/formatters.dart';
import '../../../shared/load_state.dart';
import '../data/finance_repository.dart';
import '../models/ledger_entry.dart';
import '../models/ledger_type.dart';
import '../models/receipt.dart';

/// Filtros da lista de lançamentos (um de cada vez).
enum FinanceFilter {
  all('Todos'),
  income('Receitas'),
  expense('Despesas'),
  unpublished('Não publicados');

  const FinanceFilter(this.label);

  final String label;

  bool matches(LedgerEntry e) => switch (this) {
    FinanceFilter.all => true,
    FinanceFilter.income => e.type == LedgerType.income,
    FinanceFilter.expense => e.type == LedgerType.expense,
    FinanceFilter.unpublished => !e.isPublic,
  };
}

/// Lançamentos da gestão, em tempo real: busca, filtro, cartões-resumo,
/// ocultar/exibir, nome público e exclusão. Só administradores conseguem ler
/// (regras do Firestore).
class FinanceController extends ChangeNotifier {
  FinanceController(this._repository, {this.clock = const AppClock()});

  final FinanceRepository _repository;

  /// Relógio dos cartões "(30 dias)" (os testes entregam um controlável).
  final AppClock clock;
  StreamSubscription<List<LedgerEntry>>? _subscription;
  LoadState<List<LedgerEntry>> _state = const LoadState.loading();
  final Set<String> _working = {};
  String? _actionError;
  FinanceFilter _filter = FinanceFilter.all;
  String _query = '';

  /// Janela dos cartões "(30 dias)".
  static const Duration summaryWindow = Duration(days: 30);

  LoadState<List<LedgerEntry>> get state => _state;
  FinanceFilter get filter => _filter;
  String get query => _query;

  /// Falha da última ação (some na próxima).
  String? get actionError => _actionError;

  bool isWorking(String id) => _working.contains(id);

  List<LedgerEntry> get entries => switch (_state) {
    LoadStateData<List<LedgerEntry>>(:final value) => value,
    _ => const [],
  };

  LedgerEntry? byId(String id) {
    for (final e in entries) {
      if (e.id == id) return e;
    }
    return null;
  }

  /// Lista mostrada: filtro e busca (sem diferenciar maiúsculas e acentos).
  List<LedgerEntry> get visible {
    final needle = foldText(_query.trim());
    return entries.where((e) {
      if (!_filter.matches(e)) return false;
      if (needle.isEmpty) return true;
      return [
        e.description,
        e.category.label,
        e.donorName,
      ].any((field) => field != null && foldText(field).contains(needle));
    }).toList();
  }

  /// Número de lançamentos de cada filtro (sem considerar a busca).
  int countFor(FinanceFilter filter) => entries.where(filter.matches).length;

  /// Receitas − despesas de todos os lançamentos, em centavos.
  int get balanceCents => entries.fold(0, (sum, e) => sum + e.signedCents);

  bool _recent(LedgerEntry e) =>
      !e.date.isBefore(clock.now().subtract(summaryWindow));

  /// Receitas dos últimos 30 dias (públicas ou não).
  int get incomeLast30Cents => entries
      .where((e) => e.isIncome && _recent(e))
      .fold(0, (sum, e) => sum + e.amountCents);

  /// Despesas dos últimos 30 dias (públicas ou não).
  int get expenseLast30Cents => entries
      .where((e) => !e.isIncome && _recent(e))
      .fold(0, (sum, e) => sum + e.amountCents);

  void setFilter(FinanceFilter value) {
    if (_filter == value) return;
    _filter = value;
    notifyListeners();
  }

  void setQuery(String value) {
    _query = value;
    notifyListeners();
  }

  void clearSearchAndFilter() {
    _query = '';
    _filter = FinanceFilter.all;
    notifyListeners();
  }

  void start() {
    unawaited(_subscription?.cancel());
    _state = const LoadState.loading();
    notifyListeners();
    _subscription = _repository.watchAll().listen(
      (items) {
        _state = LoadState.data(items);
        notifyListeners();
      },
      onError: (Object error) {
        _state = LoadState.error(error);
        notifyListeners();
      },
    );
  }

  Future<void> setPublic(LedgerEntry entry, bool isPublic) => _run(
    entry.id,
    () => _repository.setPublic(entry, isPublic),
    'Não foi possível mudar a publicação. Tente de novo.',
  );

  Future<void> setNameDisclosed(LedgerEntry entry, bool disclosed) => _run(
    entry.id,
    () => _repository.setNameDisclosed(entry, disclosed),
    'Não foi possível mudar o nome na página pública. Tente de novo.',
  );

  Future<void> remove(LedgerEntry entry) => _run(
    entry.id,
    () => _repository.delete(entry),
    'Não foi possível excluir o lançamento. Tente de novo.',
  );

  /// Comprovante do lançamento (ou `null` se não existir ou falhar).
  Future<Receipt?> loadReceipt(String id) async {
    try {
      return await _repository.receipt(id);
    } catch (_) {
      _actionError = 'Não foi possível abrir o comprovante. Tente de novo.';
      notifyListeners();
      return null;
    }
  }

  Future<void> _run(
    String id,
    Future<void> Function() action,
    String errorMessage,
  ) async {
    if (!_working.add(id)) return;
    _actionError = null;
    notifyListeners();
    try {
      await action();
    } catch (_) {
      _actionError = errorMessage;
    } finally {
      _working.remove(id);
      notifyListeners();
    }
  }

  @override
  void dispose() {
    unawaited(_subscription?.cancel());
    super.dispose();
  }
}
