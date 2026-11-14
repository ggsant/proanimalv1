import '../../finance/models/receipt.dart';
import '../models/donation.dart';
import '../models/donation_status.dart';

/// Acesso às doações (ADR 0011, 0012 e 0008).
abstract class DonationRepository {
  /// Grava uma doação (e o comprovante, nas financeiras, no mesmo lote). O
  /// aviso do visitante (sem login) nasce pendente; o registro manual só
  /// funciona para administradores. Lança `DonationFailure`.
  Future<void> submit(NewDonation donation);

  /// Todas as doações, da mais recente para a mais antiga. Só administradores
  /// conseguem ler.
  Stream<List<Donation>> watchAll();

  /// Muda a situação (confirmar, não recebida ou corrigir). Numa doação
  /// financeira, confirmar cria a receita em Finanças e deixar de estar
  /// confirmada a remove, no mesmo lote (ADR 0012).
  Future<void> updateStatus(Donation donation, DonationStatus status);

  /// Exclui a doação (e o comprovante; a receita, se houver).
  Future<void> delete(Donation donation);

  /// Comprovante enviado pelo doador (só administradores leem).
  Future<Receipt?> receipt(String donationId);
}
