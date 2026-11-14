import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/finance_failure.dart';
import '../models/ledger_entry.dart';
import '../models/receipt.dart';
import 'finance_repository.dart';
import 'ledger_mapper.dart';

/// Implementação do [FinanceRepository] com o Cloud Firestore (ADR 0012).
class FirestoreFinanceRepository implements FinanceRepository {
  FirestoreFinanceRepository({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _ledger =>
      _db.collection('ledger');
  CollectionReference<Map<String, dynamic>> get _private =>
      _db.collection('ledgerPrivate');
  CollectionReference<Map<String, dynamic>> get _receipts =>
      _db.collection('ledgerReceipts');

  @override
  Stream<List<LedgerEntry>> watchAll() {
    late final StreamController<List<LedgerEntry>> controller;
    StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? ledgerSub;
    StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? privateSub;
    QuerySnapshot<Map<String, dynamic>>? ledgerSnap;
    QuerySnapshot<Map<String, dynamic>>? privateSnap;

    void emit() {
      final entries = ledgerSnap;
      final privates = privateSnap;
      if (entries == null || privates == null) return;
      final byId = {for (final doc in privates.docs) doc.id: doc.data()};
      final now = DateTime.now();
      controller.add(
        entries.docs
            .map(
              (doc) => LedgerMapper.fromData(
                doc.id,
                doc.data(),
                private: byId[doc.id],
                now: now,
              ),
            )
            .toList()
          ..sort(_newestFirst),
      );
    }

    controller = StreamController<List<LedgerEntry>>(
      onListen: () {
        ledgerSub = _ledger.snapshots().listen((snap) {
          ledgerSnap = snap;
          emit();
        }, onError: controller.addError);
        privateSub = _private.snapshots().listen((snap) {
          privateSnap = snap;
          emit();
        }, onError: controller.addError);
      },
      onCancel: () async {
        await ledgerSub?.cancel();
        await privateSub?.cancel();
      },
    );
    return controller.stream;
  }

  @override
  Stream<List<LedgerEntry>> watchPublic() =>
      _ledger.where('isPublic', isEqualTo: true).snapshots().map((snap) {
        final now = DateTime.now();
        return snap.docs
            .map((doc) => LedgerMapper.fromData(doc.id, doc.data(), now: now))
            .toList()
          ..sort(_newestFirst);
      });

  static int _newestFirst(LedgerEntry a, LedgerEntry b) {
    final byDate = b.date.compareTo(a.date);
    return byDate != 0 ? byDate : b.createdAt.compareTo(a.createdAt);
  }

  @override
  Future<void> create(NewLedgerEntry entry) => _guard('Lançamento', () async {
    final ref = _ledger.doc();
    final batch = _db.batch()
      ..set(
        ref,
        LedgerMapper.toCreateData(
          entry,
          serverTime: FieldValue.serverTimestamp(),
        ),
      )
      ..set(_receipts.doc(ref.id), LedgerMapper.toReceiptData(entry.receipt!));
    await batch.commit();
  });

  @override
  Future<void> update(LedgerEntry current, NewLedgerEntry entry) =>
      _guard('Edição', () async {
        final batch = _db.batch()
          ..update(
            _ledger.doc(current.id),
            LedgerMapper.toUpdateData(
              current,
              entry,
              serverTime: FieldValue.serverTimestamp(),
            ),
          );
        final receipt = entry.receipt;
        if (receipt != null) {
          batch.set(
            _receipts.doc(current.id),
            LedgerMapper.toReceiptData(receipt),
          );
        }
        await batch.commit();
      });

  @override
  Future<void> setPublic(LedgerEntry entry, bool isPublic) =>
      _guard('Publicação', () {
        return _ledger.doc(entry.id).update({
          'isPublic': isPublic,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      });

  @override
  Future<void> setNameDisclosed(LedgerEntry entry, bool disclosed) =>
      _guard('Nome público', () async {
        final batch = _db.batch()
          ..update(_ledger.doc(entry.id), {
            'description': LedgerMapper.donationDescription(
              donorName: entry.donorName ?? '',
              showName: disclosed,
            ),
            'updatedAt': FieldValue.serverTimestamp(),
          })
          ..update(_private.doc(entry.id), {'showName': disclosed});
        await batch.commit();
      });

  @override
  Future<void> delete(LedgerEntry entry) => _guard('Exclusão', () async {
    final batch = _db.batch()
      ..delete(_ledger.doc(entry.id))
      ..delete(_receipts.doc(entry.id));
    if (entry.fromDonation) {
      // A doação deixa de estar confirmada no mesmo lote (as regras exigem).
      batch
        ..delete(_private.doc(entry.id))
        ..update(_db.collection('donations').doc(entry.id), {
          'status': 'pending',
          'confirmedAt': FieldValue.delete(),
        });
    }
    await batch.commit();
  });

  @override
  Future<Receipt?> receipt(String id) async {
    try {
      final snap = await _receipts.doc(id).get();
      return LedgerMapper.receiptFromData(snap.data());
    } on FirebaseException catch (error) {
      debugPrint('Comprovante não lido: ${error.code} ${error.message}');
      throw const FinanceFailure(FinanceFailureKind.unavailable);
    }
  }

  Future<void> _guard(String what, Future<void> Function() action) async {
    try {
      await action();
    } on FirebaseException catch (error) {
      // Para quem mantém o site: o motivo real aparece no console do navegador.
      debugPrint('$what não gravado: ${error.code} ${error.message}');
      throw FinanceFailure(
        error.code == 'permission-denied'
            ? FinanceFailureKind.notAccepted
            : FinanceFailureKind.unavailable,
      );
    }
  }
}
