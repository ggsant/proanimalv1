import 'package:freezed_annotation/freezed_annotation.dart';

import 'adoption_request_status.dart';

part 'adoption_request.freezed.dart';

/// Pedido de adoção recebido, como a gestão o vê.
@freezed
abstract class AdoptionRequest with _$AdoptionRequest {
  const factory AdoptionRequest({
    required String id,
    required String animalId,
    required String name,
    required String phone,
    required String email,
    required String message,
    required AdoptionRequestStatus status,
    required DateTime createdAt,
  }) = _AdoptionRequest;
}
