import 'package:file_picker/file_picker.dart';

import '../models/photo_rules.dart';
import 'photo_picker.dart';

/// Seletor de foto real, baseado no pacote `file_picker`.
class FilePickerPhotoPicker extends PhotoPicker {
  const FilePickerPhotoPicker();

  @override
  Future<PickedPhotoFile?> pick() async {
    final file = await FilePicker.pickFile(
      dialogTitle: 'Escolher foto',
      type: FileType.custom,
      allowedExtensions: PhotoRules.allowedExtensions,
    );
    if (file == null) return null;
    return PickedPhotoFile(
      name: file.name,
      sizeInBytes: await file.length() ?? 0,
      readBytes: file.readAsBytes,
    );
  }
}
