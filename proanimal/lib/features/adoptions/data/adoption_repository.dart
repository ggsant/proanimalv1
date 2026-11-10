import '../models/adoption_application.dart';
import '../models/adoption_request.dart';
import '../models/adoption_request_status.dart';

/// Acesso aos pedidos de adoção (ADR 0009 e 0008).
abstract class AdoptionRepository {
  /// Grava o pedido (visitante, sem login). Lança `AdoptionFailure`.
  Future<void> submit(AdoptionApplication application);

  /// Todos os pedidos, do mais recente para o mais antigo. Só administradores
  /// conseguem ler.
  Stream<List<AdoptionRequest>> watchAll();

  Future<void> updateStatus(String id, AdoptionRequestStatus status);

  Future<void> delete(String id);
}
