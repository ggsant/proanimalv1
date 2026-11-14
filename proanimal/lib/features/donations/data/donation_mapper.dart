import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/donation.dart';
import '../models/donation_need.dart';
import '../models/donation_options.dart';
import '../models/donation_status.dart';
import '../models/donation_type.dart';

/// Converte entre doações, itens e listas e os documentos do Firestore
/// (ADR 0011). Funções puras.
abstract final class DonationMapper {
  /// Documento `donations/{id}` novo. [serverTime] é o horário do servidor;
  /// o aviso público usa-o também como data da doação.
  static Map<String, Object?> toDonationData(
    NewDonation d, {
    required Object serverTime,
  }) {
    final confirmed = d.status == DonationStatus.confirmed;
    return {
      'type': d.type.code,
      'donorName': d.donorName,
      'phone': d.phone,
      'showName': d.showName,
      'status': d.status.code,
      'method': d.method,
      'origin': d.origin.code,
      'donatedAt': d.donatedAt == null
          ? serverTime
          : Timestamp.fromDate(d.donatedAt!),
      'createdAt': serverTime,
      if (d.type == DonationType.money) ...{
        'amountCents': d.amountCents,
        'receiptName': d.receipt?.name,
      },
      if (d.type == DonationType.materials) ...{
        'itemName': d.itemName,
        'quantity': d.quantity,
      },
      if (d.message != null && d.message!.isNotEmpty) 'message': d.message,
      if (confirmed) 'confirmedAt': serverTime,
    };
  }

  static Donation fromDonationData(
    String id,
    Map<String, Object?> data, {
    required DateTime now,
  }) => Donation(
    id: id,
    type: DonationType.fromCode(data['type']),
    donorName: (data['donorName'] as String?) ?? '',
    phone: (data['phone'] as String?) ?? '',
    showName: data['showName'] == true,
    status: DonationStatus.fromCode(data['status']),
    method: (data['method'] as String?) ?? '',
    origin: DonationOrigin.fromCode(data['origin']),
    // O horário do servidor ainda pode faltar numa doação recém-gravada.
    donatedAt: _date(data['donatedAt']) ?? now,
    createdAt: _date(data['createdAt']) ?? now,
    amountCents: (data['amountCents'] as num?)?.toInt(),
    itemName: data['itemName'] as String?,
    quantity: data['quantity'] as String?,
    message: data['message'] as String?,
    confirmedAt: _date(data['confirmedAt']),
    receiptName: data['receiptName'] as String?,
  );

  /// Campos que mudam com a situação: `confirmedAt` só nas confirmadas.
  static Map<String, Object?> statusUpdate(
    DonationStatus status, {
    required Object serverTime,
    required Object remove,
  }) => {
    'status': status.code,
    'confirmedAt': status == DonationStatus.confirmed ? serverTime : remove,
  };

  static Map<String, Object?> toNeedData(
    NewDonationNeed need, {
    required Object serverTime,
  }) => {
    'name': need.name,
    'status': need.status.code,
    'featured': need.featured,
    'createdAt': serverTime,
  };

  static DonationNeed fromNeedData(String id, Map<String, Object?> data) =>
      DonationNeed(
        id: id,
        name: (data['name'] as String?) ?? '',
        status: NeedStatus.fromCode(data['status']),
        featured: data['featured'] == true,
        createdAt: _date(data['createdAt']),
      );

  static Map<String, Object?> toOptionsData(DonationOptions options) => {
    'paymentMethods': options.paymentMethods,
    'deliveryOptions': options.deliveryOptions,
  };

  /// Documento ausente ou lista vazia: valores iniciais.
  static DonationOptions fromOptionsData(Map<String, Object?>? data) {
    List<String> list(Object? value, List<String> fallback) {
      if (value is! List) return fallback;
      final items = value.whereType<String>().toList();
      return items.isEmpty ? fallback : items;
    }

    return DonationOptions(
      paymentMethods: list(
        data?['paymentMethods'],
        DonationDefaults.options.paymentMethods,
      ),
      deliveryOptions: list(
        data?['deliveryOptions'],
        DonationDefaults.options.deliveryOptions,
      ),
    );
  }

  static DateTime? _date(Object? value) =>
      value is Timestamp ? value.toDate() : (value is DateTime ? value : null);
}
