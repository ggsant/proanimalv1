/// Regras da foto (demandas 001 e 002).
///
/// A entrada aceita JPG, PNG ou WebP de até 5 MB (decisão da responsável); a
/// foto é então reduzida no navegador e o resultado precisa caber no limite de
/// segurança do Firestore (as regras do banco usam o mesmo valor).
abstract final class PhotoRules {
  static const List<String> allowedExtensions = ['jpg', 'jpeg', 'png', 'webp'];

  /// Tamanho máximo do arquivo escolhido.
  static const int maxInputBytes = 5 * 1024 * 1024;

  /// Tamanho máximo da foto depois de reduzida (igual ao das regras do
  /// Firestore, `firestore.rules`).
  static const int maxStoredBytes = 900000;

  /// Devolve a mensagem de recusa, ou `null` se o arquivo pode ser usado.
  static String? check({required String fileName, required int sizeInBytes}) {
    final dot = fileName.lastIndexOf('.');
    final extension = dot < 0 ? '' : fileName.substring(dot + 1).toLowerCase();
    if (!allowedExtensions.contains(extension)) {
      return '"$fileName": formato não aceito. Use JPG, PNG ou WebP.';
    }
    if (sizeInBytes > maxInputBytes) {
      return '"$fileName": o arquivo passa de 5 MB.';
    }
    return null;
  }
}
