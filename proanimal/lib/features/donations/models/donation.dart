import 'package:freezed_annotation/freezed_annotation.dart';

import '../../finance/models/receipt.dart';
import 'donation_status.dart';
import 'donation_type.dart';

part 'donation.freezed.dart';

/// Doação como a gestão a vê (ADR 0011). O item e a forma ficam como texto
/// copiado: editar a lista de itens depois não muda o histórico.
@freezed
abstract class Donation with _$Donation {
  const Donation._();

  const factory Donation({
    required String id,
    required DonationType type,
    required String donorName,

    /// Só dígitos; pode ficar vazio no registro manual.
    required String phone,

    /// O doador autorizou divulgar o nome (a gestão sempre mostra o nome).
    required bool showName,
    required DonationStatus status,

    /// Meio de pagamento (financeira) ou forma de entrega (materiais).
    required String method,
    required DonationOrigin origin,
    required DateTime donatedAt,
    required DateTime createdAt,

    /// Valor em centavos (só financeira).
    int? amountCents,

    /// Item e quantidade (só materiais).
    String? itemName,
    String? quantity,
    String? message,

    /// Quando foi confirmada (só confirmadas).
    DateTime? confirmedAt,

    /// Nome do arquivo do comprovante (só financeira; os bytes ficam em
    /// documento à parte, ADR 0012).
    String? receiptName,
  }) = _Donation;

  bool get isMoney => type == DonationType.money;
  bool get isPending => status == DonationStatus.pending;
}

/// Doação a gravar: o aviso do visitante (situação pendente) ou o registro da
/// equipe. Já normalizada, pronta para o repositório.
@freezed
abstract class NewDonation with _$NewDonation {
  const NewDonation._();

  const factory NewDonation({
    required DonationType type,
    required String donorName,
    required String phone,
    required bool showName,
    required String method,
    required DonationOrigin origin,
    @Default(DonationStatus.pending) DonationStatus status,

    /// Data da doação (registro manual); no aviso público é a do servidor.
    DateTime? donatedAt,
    int? amountCents,
    String? itemName,
    String? quantity,
    String? message,

    /// Comprovante (obrigatório na doação financeira, ADR 0012).
    Receipt? receipt,
  }) = _NewDonation;
}
