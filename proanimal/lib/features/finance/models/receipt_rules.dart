/// Regras do comprovante (demanda 005, ADR 0012): PDF ou imagem guardados no
/// próprio Firestore, como a foto do animal.
abstract final class ReceiptRules {
  static const List<String> allowedExtensions = [
    'pdf',
    'jpg',
    'jpeg',
    'png',
    'webp',
  ];

  /// Tamanho máximo do arquivo gravado (igual ao das regras do Firestore).
  static const int maxStoredBytes = 700000;

  /// Tamanho máximo de uma imagem escolhida (ela é reduzida no navegador).
  static const int maxImageInputBytes = 10 * 1024 * 1024;

  static const int nameMax = 120;

  /// Tipo do arquivo pela extensão, ou `null` se não for aceito.
  static String? contentTypeFor(String fileName) {
    final dot = fileName.lastIndexOf('.');
    final extension = dot < 0 ? '' : fileName.substring(dot + 1).toLowerCase();
    return switch (extension) {
      'pdf' => 'application/pdf',
      'jpg' || 'jpeg' => 'image/jpeg',
      'png' => 'image/png',
      'webp' => 'image/webp',
      _ => null,
    };
  }

  static bool isPdf(String contentType) => contentType == 'application/pdf';

  /// Mensagem de recusa antes de ler o arquivo, ou `null` se pode seguir.
  static String? check({required String fileName, required int sizeInBytes}) {
    final type = contentTypeFor(fileName);
    if (type == null) {
      return '"$fileName": formato não aceito. Use PDF, JPG, PNG ou WebP.';
    }
    if (isPdf(type) && sizeInBytes > maxStoredBytes) {
      return '"$fileName": o PDF passa de 700 KB. Envie um PDF menor ou uma '
          'foto do comprovante.';
    }
    if (!isPdf(type) && sizeInBytes > maxImageInputBytes) {
      return '"$fileName": a imagem passa de 10 MB.';
    }
    return null;
  }
}
