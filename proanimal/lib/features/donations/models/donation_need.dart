import 'package:freezed_annotation/freezed_annotation.dart';

part 'donation_need.freezed.dart';

/// Situação de um item necessário (selo na página "Como ajudar").
enum NeedStatus {
  urgent('urgent', 'Urgente'),
  low('low', 'Em falta'),
  needed('needed', 'Precisa'),
  inStock('inStock', 'Em estoque');

  const NeedStatus(this.code, this.label);

  final String code;
  final String label;

  static NeedStatus fromCode(Object? code) => values.firstWhere(
    (status) => status.code == code,
    orElse: () => NeedStatus.needed,
  );
}

/// Item de que a ONG precisa. [featured] = aparece na lista inicial.
@freezed
abstract class DonationNeed with _$DonationNeed {
  const factory DonationNeed({
    required String id,
    required String name,
    required NeedStatus status,
    required bool featured,
    DateTime? createdAt,
  }) = _DonationNeed;
}

/// Item a gravar (ainda sem identificador).
@freezed
abstract class NewDonationNeed with _$NewDonationNeed {
  const factory NewDonationNeed({
    required String name,
    required NeedStatus status,
    required bool featured,
  }) = _NewDonationNeed;
}
