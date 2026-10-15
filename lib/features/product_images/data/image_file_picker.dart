import 'package:file_picker/file_picker.dart';
import 'package:injectable/injectable.dart';

import '../domain/product_image.dart';

/// Chọn ảnh trên máy (thư viện ảnh trên điện thoại, hộp thoại chọn tệp trên web / desktop).
@lazySingleton
class ImageFilePicker {
  /// Ảnh đã chọn; rỗng khi người dùng huỷ.
  Future<List<PickedImage>> pick({bool multiple = true}) async {
    final result = await FilePicker.platform.pickFiles(type: FileType.image, allowMultiple: multiple, withData: true);
    if (result == null) return const [];
    return [
      for (final file in result.files)
        if (file.bytes != null) PickedImage(name: file.name, bytes: file.bytes!),
    ];
  }
}
