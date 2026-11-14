import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../shared/app_clock.dart';
import '../../../shared/load_state.dart';
import '../data/finance_repository.dart';
import '../models/ledger_entry.dart';
import '../models/ledger_type.dart';
import '../models/receipt.dart';

/// Período da Prestação de contas.
enum LedgerPeriod {
  days30('Últimos 30 dias', Duration(days: 30)),
  days90('Últimos 90 dias', Duration(days: 90)),
  all('Tudo', null);

  const LedgerPeriod(this.label, this.window);

  final String label;
  final Duration? window;
}

/// Uma categoria nas barras "De onde vem" e "Para onde vai".
class CategoryShare {
  const CategoryShare({
    required this.category,
    required this.cents,
    required this.percent,
  });

  final LedgerCategory category;
  final int cents;

  /// Porcentagem inteira do total do bloco.
  final int percent;
}

/// Prestação de contas pública (demanda 005): só lançamentos públicos, em
/// tempo real, sem login. Totais, categorias e período são calculados aqui.
class PublicLedgerController extends ChangeNotifier {
  PublicLedgerController(this._repository, {this.clock = const AppClock()});

  final FinanceRepository _repository;
  final AppClock clock;
  StreamSubscription<List<LedgerEntry>>? _subscription;
  LoadState<List<LedgerEntry>> _state = const LoadState.loading();
  LedgerPeriod _period = LedgerPeriod.days90;

  LoadState<List<LedgerEntry>> get state => _state;
  LedgerPeriod get period => _period;

  List<LedgerEntry> get _all => switch (_state) {
    LoadStateData<List<LedgerEntry>>(:final value) => value,
    _ => const [],
  };

  /// Lançamentos do período, do mais recente para o mais antigo.
  List<LedgerEntry> get entries {
    final window = _period.window;
    if (window == null) return _all;
    final from = clock.now().subtract(window);
    return _all.where((e) => !e.date.isBefore(from)).toList();
  }

  int get receivedCents =>
      entries.where((e) => e.isIncome).fold(0, (sum, e) => sum + e.amountCents);

  int get spentCents => entries
      .where((e) => !e.isIncome)
      .fold(0, (sum, e) => sum + e.amountCents);

  int get resultCents => receivedCents - spentCents;

  List<CategoryShare> get incomeByCategory => _shares(LedgerType.income);
  List<CategoryShare> get expenseByCategory => _shares(LedgerType.expense);

  List<CategoryShare> _shares(LedgerType type) {
    final totals = <LedgerCategory, int>{};
    for (final e in entries.where((e) => e.type == type)) {
      totals.update(
        e.category,
        (sum) => sum + e.amountCents,
        ifAbsent: () => e.amountCents,
      );
    }
    final total = totals.values.fold(0, (a, b) => a + b);
    final shares = [
      for (final MapEntry(:key, :value) in totals.entries)
        CategoryShare(
          category: key,
          cents: value,
          percent: total == 0 ? 0 : (value * 100 / total).round(),
        ),
    ]..sort((a, b) => b.cents.compareTo(a.cents));
    return shares;
  }

  /// Data do lançamento público mais recente (todos os períodos).
  DateTime? get lastUpdate {
    DateTime? latest;
    for (final e in _all) {
      if (latest == null || e.date.isAfter(latest)) latest = e.date;
    }
    return latest;
  }

  void setPeriod(LedgerPeriod value) {
    if (_period == value) return;
    _period = value;
    notifyListeners();
  }

  void start() {
    unawaited(_subscription?.cancel());
    _state = const LoadState.loading();
    notifyListeners();
    _subscription = _repository.watchPublic().listen(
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

  /// Comprovante de despesa pública (`null` se falhar).
  Future<Receipt?> loadReceipt(String id) async {
    try {
      return await _repository.receipt(id);
    } catch (_) {
      return null;
    }
  }

  @override
  void dispose() {
    unawaited(_subscription?.cancel());
    super.dispose();
  }
}
