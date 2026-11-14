import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/donation_need.dart';
import '../models/donation_options.dart';
import 'donation_catalog_repository.dart';
import 'donation_mapper.dart';

/// Implementação do [DonationCatalogRepository] com o Cloud Firestore
/// (ADR 0011).
class FirestoreDonationCatalogRepository implements DonationCatalogRepository {
  FirestoreDonationCatalogRepository({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _needs =>
      _db.collection('donationNeeds');

  DocumentReference<Map<String, dynamic>> get _options =>
      _db.collection('donationOptions').doc('main');

  @override
  Stream<List<DonationNeed>> watchNeeds() => _needs.snapshots().map((snap) {
    final now = DateTime.now();
    return snap.docs
        .map((doc) => DonationMapper.fromNeedData(doc.id, doc.data()))
        .toList()
      ..sort((a, b) {
        final byDate = (a.createdAt ?? now).compareTo(b.createdAt ?? now);
        return byDate != 0 ? byDate : a.name.compareTo(b.name);
      });
  });

  @override
  Stream<DonationOptions> watchOptions() => _options.snapshots().map(
    (snap) => DonationMapper.fromOptionsData(snap.data()),
  );

  @override
  Future<void> addNeed(NewDonationNeed need) => _needs.add(
    DonationMapper.toNeedData(need, serverTime: FieldValue.serverTimestamp()),
  );

  @override
  Future<void> updateNeed(String id, {NeedStatus? status, bool? featured}) =>
      _needs.doc(id).update({'status': ?status?.code, 'featured': ?featured});

  @override
  Future<void> removeNeed(String id) => _needs.doc(id).delete();

  @override
  Future<void> addSuggestedNeeds(List<NewDonationNeed> needs) async {
    final batch = _db.batch();
    for (final need in needs) {
      batch.set(
        _needs.doc(),
        DonationMapper.toNeedData(
          need,
          serverTime: FieldValue.serverTimestamp(),
        ),
      );
    }
    await batch.commit();
  }

  @override
  Future<void> saveOptions(DonationOptions options) =>
      _options.set(DonationMapper.toOptionsData(options));
}
