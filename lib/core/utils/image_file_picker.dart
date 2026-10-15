import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:injectable/injectable.dart';

/// Dung lượng tối đa mỗi ảnh tải lên (`UPLOAD_MAX_FILE_SIZE` mặc định của BE).
const maxImageBytes = 5 * 1024 * 1024;

/// Ảnh người dùng vừa chọn trên máy (đọc sẵn nội dung để chạy được cả trên web).
class PickedImage {
  const PickedImage({required this.name, required this.bytes});

  final String name;
  final Uint8List bytes;

  bool get tooLarge => bytes.length > maxImageBytes;
}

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
