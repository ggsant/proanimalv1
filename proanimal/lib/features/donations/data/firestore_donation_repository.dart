import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../finance/data/ledger_mapper.dart';
import '../../finance/models/receipt.dart';
import '../models/donation.dart';
import '../models/donation_failure.dart';
import '../models/donation_status.dart';
import '../models/donation_type.dart';
import 'donation_mapper.dart';
import 'donation_repository.dart';

/// Implementação do [DonationRepository] com o Cloud Firestore (ADR 0011 e
/// 0012). Doação financeira confirmada e a receita em Finanças mudam sempre
/// no mesmo lote: as regras recusam qualquer outro caminho.
class FirestoreDonationRepository implements DonationRepository {
  FirestoreDonationRepository({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _donations =>
      _db.collection('donations');
  CollectionReference<Map<String, dynamic>> get _donationReceipts =>
      _db.collection('donationReceipts');
  CollectionReference<Map<String, dynamic>> get _ledger =>
      _db.collection('ledger');
  CollectionReference<Map<String, dynamic>> get _ledgerPrivate =>
      _db.collection('ledgerPrivate');
  CollectionReference<Map<String, dynamic>> get _ledgerReceipts =>
      _db.collection('ledgerReceipts');

  @override
  Future<void> submit(NewDonation donation) async {
    try {
      final ref = _donations.doc();
      final serverTime = FieldValue.serverTimestamp();
      final batch = _db.batch()
        ..set(
          ref,
          DonationMapper.toDonationData(donation, serverTime: serverTime),
        );
      final receipt = donation.receipt;
      if (donation.type == DonationType.money && receipt != null) {
        batch.set(
          _donationReceipts.doc(ref.id),
          LedgerMapper.toReceiptData(receipt),
        );
        // Registro manual já confirmado: a receita nasce junto.
        if (donation.status == DonationStatus.confirmed) {
          _addLedger(
            batch,
            id: ref.id,
            donorName: donation.donorName,
            showName: donation.showName,
            amountCents: donation.amountCents ?? 0,
            date: donation.donatedAt ?? DateTime.now(),
            receipt: receipt,
            serverTime: serverTime,
          );
        }
      }
      await batch.commit();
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
  Future<void> updateStatus(Donation donation, DonationStatus status) async {
    final wasConfirmed = donation.status == DonationStatus.confirmed;
    final willConfirm = status == DonationStatus.confirmed;
    final batch = _db.batch();
    final serverTime = FieldValue.serverTimestamp();
    batch.update(
      _donations.doc(donation.id),
      DonationMapper.statusUpdate(
        status,
        serverTime: serverTime,
        remove: FieldValue.delete(),
      ),
    );
    if (donation.type == DonationType.money) {
      if (willConfirm && !wasConfirmed) {
        final receipt = await _readReceipt(donation.id);
        if (receipt == null) {
          throw const DonationFailure(DonationFailureKind.missingReceipt);
        }
        _addLedger(
          batch,
          id: donation.id,
          donorName: donation.donorName,
          showName: donation.showName,
          amountCents: donation.amountCents ?? 0,
          // Aviso público: a data da confirmação; registro manual: a informada.
          date: donation.origin == DonationOrigin.manual
              ? donation.donatedAt
              : DateTime.now(),
          receipt: receipt,
          serverTime: serverTime,
        );
      } else if (wasConfirmed && !willConfirm) {
        _removeLedger(batch, donation.id);
      }
    }
    await batch.commit();
  }

  @override
  Future<void> delete(Donation donation) async {
    final batch = _db.batch()..delete(_donations.doc(donation.id));
    if (donation.type == DonationType.money) {
      batch.delete(_donationReceipts.doc(donation.id));
      if (donation.status == DonationStatus.confirmed) {
        _removeLedger(batch, donation.id);
      }
    }
    await batch.commit();
  }

  @override
  Future<Receipt?> receipt(String donationId) => _readReceipt(donationId);

  Future<Receipt?> _readReceipt(String donationId) async {
    final snap = await _donationReceipts.doc(donationId).get();
    return LedgerMapper.receiptFromData(snap.data());
  }

  void _addLedger(
    WriteBatch batch, {
    required String id,
    required String donorName,
    required bool showName,
    required int amountCents,
    required DateTime date,
    required Receipt receipt,
    required Object serverTime,
  }) {
    batch
      ..set(
        _ledger.doc(id),
        LedgerMapper.toDonationLedgerData(
          donorName: donorName,
          showName: showName,
          amountCents: amountCents,
          serverTime: serverTime,
          date: date,
          receiptName: receipt.name,
          receiptType: receipt.contentType,
        ),
      )
      ..set(
        _ledgerPrivate.doc(id),
        LedgerMapper.toPrivateData(donorName: donorName, showName: showName),
      )
      ..set(_ledgerReceipts.doc(id), LedgerMapper.toReceiptData(receipt));
  }

  void _removeLedger(WriteBatch batch, String id) {
    batch
      ..delete(_ledger.doc(id))
      ..delete(_ledgerPrivate.doc(id))
      ..delete(_ledgerReceipts.doc(id));
  }
}
