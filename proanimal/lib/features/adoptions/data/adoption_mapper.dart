import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/adoption_application.dart';
import '../models/adoption_request.dart';
import '../models/adoption_request_status.dart';

/// Converte entre pedidos e documentos do Firestore (ADR 0009). Funções puras.
abstract final class AdoptionMapper {
  /// Documento `adoptionRequests/{animalId}_{email}`.
  static Map<String, Object?> toRequestData(
    AdoptionApplication a, {
    required Object serverTime,
  }) => {
    'animalId': a.animalId,
    'name': a.name,
    'phone': a.phone,
    'email': a.email,
    'message': a.message,
    'status': AdoptionRequestStatus.newRequest.code,
    'createdAt': serverTime,
  };

  /// Documento `applicants/{email}`: contador de animais pedidos.
  static Map<String, Object?> toCounterData({
    required int count,
    required String lastRequestId,
  }) => {'count': count, 'lastRequestId': lastRequestId};

  static AdoptionRequest fromData(
    String id,
    Map<String, Object?> data, {
    required DateTime now,
  }) => AdoptionRequest(
    id: id,
    animalId: (data['animalId'] as String?) ?? '',
    name: (data['name'] as String?) ?? '',
    phone: (data['phone'] as String?) ?? '',
    email: (data['email'] as String?) ?? '',
    message: (data['message'] as String?) ?? '',
    status: AdoptionRequestStatus.fromCode(data['status']),
    // O horário do servidor ainda pode faltar num pedido recém-gravado.
    createdAt: _date(data['createdAt']) ?? now,
  );

  static DateTime? _date(Object? value) =>
      value is Timestamp ? value.toDate() : (value is DateTime ? value : null);
}
