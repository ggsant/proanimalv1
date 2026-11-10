import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../shared/load_state.dart';
import '../data/adoption_repository.dart';
import '../models/adoption_request.dart';
import '../models/adoption_request_status.dart';

/// Pedidos de adoção da gestão, em tempo real, com mudança de andamento e
/// exclusão. Só administradores conseguem ler (regras do Firestore).
class AdoptionRequestsController extends ChangeNotifier {
  AdoptionRequestsController(this._repository);

  final AdoptionRepository _repository;
  StreamSubscription<List<AdoptionRequest>>? _subscription;
  LoadState<List<AdoptionRequest>> _state = const LoadState.loading();
  final Set<String> _working = {};
  String? _actionError;

  LoadState<List<AdoptionRequest>> get state => _state;

  /// Falha da última mudança de andamento ou exclusão (some na próxima ação).
  String? get actionError => _actionError;

  bool isWorking(String id) => _working.contains(id);

  List<AdoptionRequest> get requests => switch (_state) {
    LoadStateData<List<AdoptionRequest>>(:final value) => value,
    _ => const [],
  };

  /// Quantos animais esta pessoa (mesmo e-mail) pediu.
  int animalsRequestedBy(String email) =>
      requests.where((r) => r.email == email).length;

  /// Os outros pedidos da mesma pessoa.
  List<AdoptionRequest> othersFrom(AdoptionRequest request) => requests
      .where((r) => r.email == request.email && r.id != request.id)
      .toList();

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

  Future<void> setStatus(
    AdoptionRequest request,
    AdoptionRequestStatus status,
  ) => _run(
    request.id,
    () => _repository.updateStatus(request.id, status),
    'Não foi possível mudar o andamento. Tente de novo.',
  );

  Future<void> remove(AdoptionRequest request) => _run(
    request.id,
    () => _repository.delete(request.id),
    'Não foi possível apagar o pedido. Tente de novo.',
  );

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
