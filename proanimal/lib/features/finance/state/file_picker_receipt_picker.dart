import 'package:file_picker/file_picker.dart';

import '../models/receipt_rules.dart';
import 'receipt_picker.dart';

/// Seletor de comprovante real, baseado no pacote `file_picker`.
class FilePickerReceiptPicker extends ReceiptPicker {
  const FilePickerReceiptPicker();

  @override
  Future<PickedReceiptFile?> pick() async {
    final file = await FilePicker.pickFile(
      dialogTitle: 'Escolher comprovante',
      type: FileType.custom,
      allowedExtensions: ReceiptRules.allowedExtensions,
    );
    if (file == null) return null;
    return PickedReceiptFile(
      name: file.name,
      sizeInBytes: await file.length() ?? 0,
      readBytes: file.readAsBytes,
    );
  }
}
