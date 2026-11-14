import '../models/donation_need.dart';
import '../models/donation_options.dart';

/// Itens necessários e listas de meios e formas de entrega (ADR 0011). Leitura
/// pública; só administradores gravam.
abstract class DonationCatalogRepository {
  Stream<List<DonationNeed>> watchNeeds();

  /// Listas salvas pela ONG, ou os valores iniciais se ainda não salvou.
  Stream<DonationOptions> watchOptions();

  Future<void> addNeed(NewDonationNeed need);

  /// Muda a situação e se aparece na lista inicial (o nome não muda).
  Future<void> updateNeed(String id, {NeedStatus? status, bool? featured});

  Future<void> removeNeed(String id);

  /// Grava de uma vez a lista sugerida de itens.
  Future<void> addSuggestedNeeds(List<NewDonationNeed> needs);

  Future<void> saveOptions(DonationOptions options);
}
