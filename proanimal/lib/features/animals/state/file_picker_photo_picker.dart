import 'package:file_picker/file_picker.dart';

import '../models/photo_rules.dart';
import 'photo_picker.dart';

/// Seletor de fotos real, baseado no pacote `file_picker`.
class FilePickerPhotoPicker extends PhotoPicker {
  const FilePickerPhotoPicker();

  @override
  Future<List<PickedPhotoFile>> pick() async {
    final files = await FilePicker.pickFiles(
      dialogTitle: 'Escolher fotos',
      type: FileType.custom,
      allowedExtensions: PhotoRules.allowedExtensions,
    );
    return [
      for (final file in files)
        PickedPhotoFile(
          name: file.name,
          sizeInBytes: await file.length() ?? 0,
          readBytes: file.readAsBytes,
        ),
    ];
  }
}
