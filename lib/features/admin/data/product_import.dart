import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:injectable/injectable.dart';

import '../../../core/network/api_response.dart';
import '../../../core/network/app_exception.dart';
import '../../../core/network/json_reader.dart';
import '../../../core/utils/file_saver.dart';

/// Kết quả nhập sản phẩm từ Excel (BE `ProductImportResponse`). Có lỗi thì BE không tạo gì.
class ProductImportResult {
  const ProductImportResult({
    required this.applied,
    required this.rows,
    required this.productsCreated,
    required this.productsExtended,
    required this.variantsCreated,
    required this.stockTracked,
    this.errors = const [],
  });

  final bool applied;
  final int rows;
  final int productsCreated;
  final int productsExtended;
  final int variantsCreated;
  final int stockTracked;

  /// (số dòng trong Excel, lỗi).
  final List<(int, String)> errors;

  bool get ok => errors.isEmpty;

  factory ProductImportResult.fromJson(Json json) => ProductImportResult(
        applied: json.flag('applied'),
        rows: json.integer('rows'),
        productsCreated: json.integer('productsCreated'),
        productsExtended: json.integer('productsExtended'),
        variantsCreated: json.integer('variantsCreated'),
        stockTracked: json.integer('stockTracked'),
        errors: [
          for (final e in (json['errors'] as List? ?? const []).cast<Map>())
            ((e['row'] as num?)?.toInt() ?? 0, '${e['message']}'),
        ],
      );
}

abstract interface class ProductImportRepository {
  /// Tệp Excel mẫu (bytes).
  Future<List<int>> template();

  /// Gửi tệp; [dryRun] chỉ kiểm tra và đếm.
  Future<ProductImportResult> upload({required List<int> bytes, required String fileName, required bool dryRun});
}

@LazySingleton(as: ProductImportRepository)
class ProductImportRepositoryImpl implements ProductImportRepository {
  ProductImportRepositoryImpl(this._dio);

  final Dio _dio;

  @override
  Future<List<int>> template() async {
    try {
      final response = await _dio.get<List<int>>(
        '/products/import/template',
        options: Options(responseType: ResponseType.bytes),
      );
      final bytes = response.data;
      if (bytes == null || bytes.isEmpty) throw const AppException('Không tải được tệp mẫu');
      return bytes;
    } on DioException catch (error) {
      throw AppException.from(error);
    }
  }

  @override
  Future<ProductImportResult> upload({required List<int> bytes, required String fileName, required bool dryRun}) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/products/import',
        queryParameters: {'dryRun': dryRun},
        data: FormData.fromMap({
          'file': MultipartFile.fromBytes(bytes, filename: fileName, contentType: DioMediaType.parse(FileSaver.excelMimeType)),
        }),
      );
      return ApiResponse.fromJson(response.data ?? const {}).parse<ProductImportResult>(ProductImportResult.fromJson);
    } on DioException catch (error) {
      throw AppException.from(error);
    }
  }
}

/// Tệp Excel người dùng vừa chọn (đọc sẵn nội dung để chạy cả trên web).
class PickedSpreadsheet {
  const PickedSpreadsheet({required this.name, required this.bytes});

  final String name;
  final Uint8List bytes;
}

/// Chọn một tệp .xlsx trên máy.
@lazySingleton
class SpreadsheetPicker {
  Future<PickedSpreadsheet?> pick() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['xlsx'],
      withData: true,
    );
    final file = result?.files.firstOrNull;
    if (file == null || file.bytes == null) return null;
    return PickedSpreadsheet(name: file.name, bytes: file.bytes!);
  }
}
