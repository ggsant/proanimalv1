import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../shared/formatters.dart';
import '../../../shared/load_state.dart';
import '../data/donation_catalog_repository.dart';
import '../models/donation_limits.dart';
import '../models/donation_need.dart';
import '../models/donation_options.dart';

/// Itens necessários e listas de meios e formas de entrega, em tempo real.
/// Usado pela página pública "Como ajudar" (leitura) e pela gestão (edição).
class DonationCatalogController extends ChangeNotifier {
  DonationCatalogController(this._repository);

  final DonationCatalogRepository _repository;
  StreamSubscription<List<DonationNeed>>? _needsSub;
  StreamSubscription<DonationOptions>? _optionsSub;
  LoadState<List<DonationNeed>> _needsState = const LoadState.loading();
  DonationOptions _options = DonationDefaults.options;
  bool _working = false;
  String? _actionError;

  LoadState<List<DonationNeed>> get needsState => _needsState;

  /// Listas salvas pela ONG ou os valores iniciais.
  DonationOptions get options => _options;
  List<String> get paymentMethods => _options.paymentMethods;
  List<String> get deliveryOptions => _options.deliveryOptions;

  bool get isWorking => _working;
  String? get actionError => _actionError;

  List<DonationNeed> get needs => switch (_needsState) {
    LoadStateData<List<DonationNeed>>(:final value) => value,
    _ => const [],
  };

  /// Itens da lista inicial da página pública.
  List<DonationNeed> get featuredNeeds =>
      needs.where((n) => n.featured).toList();

  void start() {
    unawaited(_needsSub?.cancel());
    unawaited(_optionsSub?.cancel());
    _needsState = const LoadState.loading();
    notifyListeners();
    _needsSub = _repository.watchNeeds().listen(
      (items) {
        _needsState = LoadState.data(items);
        notifyListeners();
      },
      onError: (Object error) {
        _needsState = LoadState.error(error);
        notifyListeners();
      },
    );
    _optionsSub = _repository.watchOptions().listen(
      (options) {
        _options = options;
        notifyListeners();
      },
      // Sem as listas salvas valem os valores iniciais.
      onError: (Object _) {},
    );
  }

  // ----------------------------------------------------------------- itens

  /// Erro de um nome de item novo, ou `null`.
  String? validateNeedName(String name) {
    final value = name.trim();
    if (value.length < 2) return 'Informe o nome do item.';
    if (value.length > DonationLimits.itemMax) {
      return 'Use até ${DonationLimits.itemMax} caracteres.';
    }
    if (needs.any((n) => foldText(n.name) == foldText(value))) {
      return 'Este item já está na lista.';
    }
    if (needs.length >= DonationLimits.maxNeeds) {
      return 'A lista já tem ${DonationLimits.maxNeeds} itens. Remova algum.';
    }
    return null;
  }

  /// Adiciona um item. Devolve a mensagem de erro de validação, ou `null`.
  Future<String?> addNeed({
    required String name,
    required NeedStatus status,
    required bool featured,
  }) async {
    final error = validateNeedName(name);
    if (error != null) return error;
    await _run(
      () => _repository.addNeed(
        NewDonationNeed(name: name.trim(), status: status, featured: featured),
      ),
      'Não foi possível adicionar o item. Tente de novo.',
    );
    return null;
  }

  Future<void> updateNeed(
    DonationNeed need, {
    NeedStatus? status,
    bool? featured,
  }) => _run(
    () => _repository.updateNeed(need.id, status: status, featured: featured),
    'Não foi possível salvar o item. Tente de novo.',
  );

  Future<void> removeNeed(DonationNeed need) => _run(
    () => _repository.removeNeed(need.id),
    'Não foi possível remover o item. Tente de novo.',
  );

  /// Grava a lista sugerida, ignorando itens que já existem.
  Future<void> applySuggestedNeeds() => _run(() {
    final existing = needs.map((n) => foldText(n.name)).toSet();
    final missing = [
      for (final need in DonationDefaults.suggestedNeeds)
        if (!existing.contains(foldText(need.name))) need,
    ];
    return _repository.addSuggestedNeeds(missing);
  }, 'Não foi possível aplicar a lista sugerida. Tente de novo.');

  // ---------------------------------------------------------------- listas

  String? _validateOption(List<String> current, String name) {
    final value = name.trim();
    if (value.isEmpty) return 'Informe o nome.';
    if (value.length > DonationLimits.methodMax) {
      return 'Use até ${DonationLimits.methodMax} caracteres.';
    }
    if (current.any((o) => foldText(o) == foldText(value))) {
      return 'Já está na lista.';
    }
    if (current.length >= DonationLimits.maxOptions) {
      return 'A lista já tem ${DonationLimits.maxOptions} itens. Remova algum.';
    }
    return null;
  }

  Future<String?> addPaymentMethod(String name) async {
    final error = _validateOption(paymentMethods, name);
    if (error != null) return error;
    await _saveOptions(
      DonationOptions(
        paymentMethods: [...paymentMethods, name.trim()],
        deliveryOptions: deliveryOptions,
      ),
    );
    return null;
  }

  Future<String?> addDeliveryOption(String name) async {
    final error = _validateOption(deliveryOptions, name);
    if (error != null) return error;
    await _saveOptions(
      DonationOptions(
        paymentMethods: paymentMethods,
        deliveryOptions: [...deliveryOptions, name.trim()],
      ),
    );
    return null;
  }

  /// Remove um meio. A lista precisa ficar com pelo menos um; devolve o motivo
  /// quando não pode remover.
  Future<String?> removePaymentMethod(String name) async {
    if (paymentMethods.length <= 1) {
      return 'A lista precisa ter pelo menos um meio.';
    }
    await _saveOptions(
      DonationOptions(
        paymentMethods: [...paymentMethods.where((o) => o != name)],
        deliveryOptions: deliveryOptions,
      ),
    );
    return null;
  }

  Future<String?> removeDeliveryOption(String name) async {
    if (deliveryOptions.length <= 1) {
      return 'A lista precisa ter pelo menos uma forma de entrega.';
    }
    await _saveOptions(
      DonationOptions(
        paymentMethods: paymentMethods,
        deliveryOptions: [...deliveryOptions.where((o) => o != name)],
      ),
    );
    return null;
  }

  Future<void> _saveOptions(DonationOptions options) => _run(
    () => _repository.saveOptions(options),
    'Não foi possível salvar a lista. Tente de novo.',
  );

  Future<void> _run(Future<void> Function() action, String errorMessage) async {
    if (_working) return;
    _working = true;
    _actionError = null;
    notifyListeners();
    try {
      await action();
    } catch (_) {
      _actionError = errorMessage;
    } finally {
      _working = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    unawaited(_needsSub?.cancel());
    unawaited(_optionsSub?.cancel());
    super.dispose();
  }
}
