/// Regras provisórias das fotos (demanda 001). Valores do protótipo adotados
/// pela responsável por enquanto; **não** são política aprovada da ONG.
abstract final class PhotoRules {
  static const List<String> allowedExtensions = ['jpg', 'jpeg', 'png', 'webp'];
  static const int maxBytes = 5 * 1024 * 1024;
  static const int maxCount = 8;

  /// Devolve a mensagem de recusa, ou `null` se a foto pode ser adicionada.
  static String? check({
    required String fileName,
    required int sizeInBytes,
    required int currentCount,
  }) {
    final dot = fileName.lastIndexOf('.');
    final extension = dot < 0 ? '' : fileName.substring(dot + 1).toLowerCase();
    if (!allowedExtensions.contains(extension)) {
      return '"$fileName": formato não aceito. Use JPG, PNG ou WebP.';
    }
    if (sizeInBytes > maxBytes) {
      return '"$fileName": o arquivo passa de 5 MB.';
    }
    if (currentCount >= maxCount) {
      return '"$fileName": o limite é de $maxCount fotos por animal.';
    }
    return null;
  }
}
