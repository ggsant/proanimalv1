import '../models/receipt.dart';

/// Abre um comprovante (PDF ou imagem) para a pessoa ver. Abstração para
/// trocar a implementação nos testes.
abstract class ReceiptOpener {
  const ReceiptOpener();

  Future<void> open(Receipt receipt);
}
