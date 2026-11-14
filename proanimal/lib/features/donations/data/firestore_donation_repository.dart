import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/donation.dart';
import '../models/donation_failure.dart';
import '../models/donation_status.dart';
import 'donation_mapper.dart';
import 'donation_repository.dart';

/// Implementação do [DonationRepository] com o Cloud Firestore (ADR 0011).
class FirestoreDonationRepository implements DonationRepository {
  FirestoreDonationRepository({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _donations =>
      _db.collection('donations');

  @override
  Future<void> submit(NewDonation donation) async {
    try {
      await _donations.add(
        DonationMapper.toDonationData(
          donation,
          serverTime: FieldValue.serverTimestamp(),
        ),
      );
    } on FirebaseException catch (error) {
      // Para quem mantém o site: o motivo real aparece no console do navegador.
      debugPrint('Doação não gravada: ${error.code} ${error.message}');
      throw DonationFailure(
        error.code == 'permission-denied'
            ? DonationFailureKind.notAccepted
            : DonationFailureKind.unavailable,
      );
    }
  }

  @override
  Stream<List<Donation>> watchAll() => _donations.snapshots().map((snap) {
    final now = DateTime.now();
    return snap.docs
        .map(
          (doc) =>
              DonationMapper.fromDonationData(doc.id, doc.data(), now: now),
        )
        .toList()
      ..sort((a, b) => b.donatedAt.compareTo(a.donatedAt));
  });

  @override
  Future<void> updateStatus(String id, DonationStatus status) => _donations
      .doc(id)
      .update(
        DonationMapper.statusUpdate(
          status,
          serverTime: FieldValue.serverTimestamp(),
          remove: FieldValue.delete(),
        ),
      );

  @override
  Future<void> delete(String id) => _donations.doc(id).delete();
}
