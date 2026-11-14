import 'dart:typed_data';

/// Arquivo de comprovante escolhido pela pessoa. Os bytes só são lidos
/// depois que o nome e o tamanho forem aceitos.
class PickedReceiptFile {
  const PickedReceiptFile({
    required this.name,
    required this.sizeInBytes,
    required this.readBytes,
  });

  final String name;
  final int sizeInBytes;
  final Future<Uint8List> Function() readBytes;
}

/// Seletor de comprovante (PDF ou imagem). Abstração para trocar a
/// implementação nos testes.
abstract class ReceiptPicker {
  const ReceiptPicker();

  /// Devolve o arquivo escolhido, ou `null` se a pessoa cancelar.
  Future<PickedReceiptFile?> pick();
}
