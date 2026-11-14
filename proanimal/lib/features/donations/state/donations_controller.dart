import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../shared/app_clock.dart';
import '../../../shared/formatters.dart';
import '../../../shared/load_state.dart';
import '../../finance/models/receipt.dart';
import '../data/donation_repository.dart';
import '../models/donation.dart';
import '../models/donation_failure.dart';
import '../models/donation_status.dart';
import '../models/donation_type.dart';

/// Filtros da lista de doações (um de cada vez).
enum DonationFilter {
  all('Todas'),
  pending('A confirmar'),
  money('Financeiras'),
  materials('Materiais');

  const DonationFilter(this.label);

  final String label;

  bool matches(Donation d) => switch (this) {
    DonationFilter.all => true,
    DonationFilter.pending => d.status == DonationStatus.pending,
    DonationFilter.money => d.type == DonationType.money,
    DonationFilter.materials => d.type == DonationType.materials,
  };
}

/// Doações da gestão, em tempo real: busca, filtro, cartões-resumo, confirmar,
/// "não recebida", correção e exclusão. Só administradores conseguem ler
/// (regras do Firestore).
class DonationsController extends ChangeNotifier {
  DonationsController(this._repository, {this.clock = const AppClock()});

  final DonationRepository _repository;

  /// Relógio dos cartões "(30 dias)" (os testes entregam um controlável).
  final AppClock clock;
  StreamSubscription<List<Donation>>? _subscription;
  LoadState<List<Donation>> _state = const LoadState.loading();
  final Set<String> _working = {};
  String? _actionError;
  DonationFilter _filter = DonationFilter.all;
  String _query = '';

  /// Janela dos cartões "(30 dias)".
  static const Duration summaryWindow = Duration(days: 30);

  LoadState<List<Donation>> get state => _state;
  DonationFilter get filter => _filter;
  String get query => _query;

  /// Falha da última mudança ou exclusão (some na próxima ação).
  String? get actionError => _actionError;

  bool isWorking(String id) => _working.contains(id);

  List<Donation> get donations => switch (_state) {
    LoadStateData<List<Donation>>(:final value) => value,
    _ => const [],
  };

  Donation? byId(String id) {
    for (final d in donations) {
      if (d.id == id) return d;
    }
    return null;
  }

  /// Lista mostrada: filtro e busca (sem diferenciar maiúsculas e acentos).
  List<Donation> get visible {
    final needle = foldText(_query.trim());
    return donations.where((d) {
      if (!_filter.matches(d)) return false;
      if (needle.isEmpty) return true;
      return [
        d.donorName,
        d.itemName,
        d.quantity,
        d.method,
        d.message,
      ].any((field) => field != null && foldText(field).contains(needle));
    }).toList();
  }

  /// Número de doações de cada filtro (sem considerar a busca).
  int countFor(DonationFilter filter) => donations.where(filter.matches).length;

  int get pendingCount => countFor(DonationFilter.pending);

  bool _confirmedRecently(Donation d) {
    final at = d.confirmedAt;
    if (d.status != DonationStatus.confirmed || at == null) return false;
    return !at.isBefore(clock.now().subtract(summaryWindow));
  }

  /// Confirmadas nos últimos 30 dias (pela data da confirmação).
  int get confirmedLast30Count => donations.where(_confirmedRecently).length;

  /// Soma, em centavos, das doações financeiras confirmadas nos últimos 30 dias.
  int get moneyLast30Cents => donations
      .where((d) => d.type == DonationType.money && _confirmedRecently(d))
      .fold(0, (sum, d) => sum + (d.amountCents ?? 0));

  void setFilter(DonationFilter value) {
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
    _filter = DonationFilter.all;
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

  Future<void> setStatus(Donation donation, DonationStatus status) => _run(
    donation.id,
    () => _repository.updateStatus(donation, status),
    'Não foi possível mudar a situação. Tente de novo.',
  );

  Future<void> confirm(Donation donation) =>
      setStatus(donation, DonationStatus.confirmed);

  Future<void> markNotReceived(Donation donation) =>
      setStatus(donation, DonationStatus.notReceived);

  Future<void> remove(Donation donation) => _run(
    donation.id,
    () => _repository.delete(donation),
    'Não foi possível excluir a doação. Tente de novo.',
  );

  /// Comprovante enviado pelo doador (`null` se não existir ou falhar).
  Future<Receipt?> loadReceipt(String donationId) async {
    try {
      return await _repository.receipt(donationId);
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
    } on DonationFailure catch (failure) {
      _actionError = failure.kind == DonationFailureKind.missingReceipt
          ? 'Esta doação não tem comprovante gravado, então não dá para '
                'confirmar e lançar a receita. Exclua e registre de novo, '
                'com o comprovante.'
          : errorMessage;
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
