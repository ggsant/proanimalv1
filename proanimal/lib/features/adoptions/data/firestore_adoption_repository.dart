import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/adoption_application.dart';
import '../models/adoption_failure.dart';
import '../models/adoption_request.dart';
import '../models/adoption_request_status.dart';
import 'adoption_mapper.dart';
import 'adoption_repository.dart';

/// Implementação do [AdoptionRepository] com o Cloud Firestore (ADR 0009).
class FirestoreAdoptionRepository implements AdoptionRepository {
  FirestoreAdoptionRepository({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _requests =>
      _db.collection('adoptionRequests');

  /// O pedido e o contador do e-mail vão no mesmo lote: as regras só aceitam
  /// os dois juntos. O visitante não pode ler o contador, então ele usa
  /// `increment(1)`; as regras conferem o valor que resulta.
  @override
  Future<void> submit(AdoptionApplication application) async {
    final batch = _db.batch()
      ..set(
        _requests.doc(application.requestId),
        AdoptionMapper.toRequestData(
          application,
          serverTime: FieldValue.serverTimestamp(),
        ),
      )
      ..set(_db.collection('applicants').doc(application.email), {
        'count': FieldValue.increment(1),
        'lastRequestId': application.requestId,
      }, SetOptions(merge: true));
    try {
      await batch.commit();
    } on FirebaseException catch (error) {
      // Para quem mantém o site: o motivo real aparece no console do navegador
      // (a tela mostra uma mensagem única; ver ADR 0009).
      debugPrint(
        'Pedido de adoção não gravado: ${error.code} ${error.message}',
      );
      throw AdoptionFailure(
        error.code == 'permission-denied'
            ? AdoptionFailureKind.notAccepted
            : AdoptionFailureKind.unavailable,
      );
    }
  }

  @override
  Stream<List<AdoptionRequest>> watchAll() => _requests.snapshots().map((snap) {
    final now = DateTime.now();
    return snap.docs
        .map((doc) => AdoptionMapper.fromData(doc.id, doc.data(), now: now))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  });

  @override
  Future<void> updateStatus(String id, AdoptionRequestStatus status) =>
      _requests.doc(id).update({'status': status.code});

  @override
  Future<void> delete(String id) => _requests.doc(id).delete();
}
