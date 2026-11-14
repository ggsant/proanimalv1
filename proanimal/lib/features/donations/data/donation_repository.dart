import '../models/donation.dart';
import '../models/donation_status.dart';

/// Acesso às doações (ADR 0011 e 0008).
abstract class DonationRepository {
  /// Grava uma doação. O aviso do visitante (sem login) nasce pendente; o
  /// registro manual só funciona para administradores. Lança `DonationFailure`.
  Future<void> submit(NewDonation donation);

  /// Todas as doações, da mais recente para a mais antiga. Só administradores
  /// conseguem ler.
  Stream<List<Donation>> watchAll();

  /// Muda a situação (confirmar, não recebida ou corrigir).
  Future<void> updateStatus(String id, DonationStatus status);

  Future<void> delete(String id);
}
