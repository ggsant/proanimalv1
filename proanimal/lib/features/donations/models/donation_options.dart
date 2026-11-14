import 'package:freezed_annotation/freezed_annotation.dart';

import 'donation_need.dart';

part 'donation_options.freezed.dart';

/// Listas de meios de pagamento e de formas de entrega que a ONG edita.
@freezed
abstract class DonationOptions with _$DonationOptions {
  const factory DonationOptions({
    required List<String> paymentMethods,
    required List<String> deliveryOptions,
  }) = _DonationOptions;
}

/// Valores iniciais (ADR 0011): valem enquanto a ONG não salvar as listas, e a
/// lista sugerida de itens é aplicada por botão na gestão.
abstract final class DonationDefaults {
  static const DonationOptions options = DonationOptions(
    paymentMethods: ['Pix', 'Transferência', 'Boleto'],
    deliveryOptions: ['Entrega no abrigo', 'Retirada pela equipe'],
  );

  /// Os cinco itens dos protótipos mais os que fazem sentido ao contexto. Os
  /// quatro primeiros aparecem na lista inicial.
  static const List<NewDonationNeed> suggestedNeeds = [
    NewDonationNeed(
      name: 'Ração para cães adultos',
      status: NeedStatus.urgent,
      featured: true,
    ),
    NewDonationNeed(
      name: 'Ração para filhotes',
      status: NeedStatus.low,
      featured: true,
    ),
    NewDonationNeed(
      name: 'Areia sanitária',
      status: NeedStatus.low,
      featured: true,
    ),
    NewDonationNeed(
      name: 'Cobertores e mantas',
      status: NeedStatus.needed,
      featured: true,
    ),
    NewDonationNeed(
      name: 'Vermífugo',
      status: NeedStatus.inStock,
      featured: false,
    ),
    NewDonationNeed(
      name: 'Ração para gatos',
      status: NeedStatus.needed,
      featured: false,
    ),
    NewDonationNeed(
      name: 'Remédios e antipulgas',
      status: NeedStatus.needed,
      featured: false,
    ),
    NewDonationNeed(
      name: 'Tapetes higiênicos',
      status: NeedStatus.needed,
      featured: false,
    ),
    NewDonationNeed(
      name: 'Produtos de limpeza',
      status: NeedStatus.needed,
      featured: false,
    ),
    NewDonationNeed(
      name: 'Caixas de transporte',
      status: NeedStatus.needed,
      featured: false,
    ),
    NewDonationNeed(
      name: 'Coleiras e guias',
      status: NeedStatus.needed,
      featured: false,
    ),
    NewDonationNeed(
      name: 'Comedouros e bebedouros',
      status: NeedStatus.needed,
      featured: false,
    ),
  ];
}
