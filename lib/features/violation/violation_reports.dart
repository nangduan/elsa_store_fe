import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:retrofit/retrofit.dart';

import '../../core/network/api_response.dart';
import '../../core/network/json_reader.dart';
import '../../core/network/paged.dart';

part 'violation_reports.g.dart';

/// Lý do báo cáo sản phẩm vi phạm (khớp BE `ViolationReason`).
enum ViolationReason {
  fake('FAKE', 'Hàng giả, hàng nhái'),
  wrongDescription('WRONG_DESCRIPTION', 'Mô tả / hình ảnh sai sự thật'),
  scam('SCAM', 'Lừa đảo, đòi giao dịch ngoài sàn'),
  prohibited('PROHIBITED', 'Hàng cấm, nội dung phản cảm'),
  other('OTHER', 'Lý do khác');

  const ViolationReason(this.value, this.label);

  final String value;
  final String label;

  static ViolationReason parse(String? raw) => values.firstWhere((r) => r.value == raw, orElse: () => other);
}

enum ViolationStatus {
  pending('PENDING', 'Chờ xử lý'),
  resolved('RESOLVED', 'Đã xử lý'),
  dismissed('DISMISSED', 'Bỏ qua');

  const ViolationStatus(this.value, this.label);

  final String value;
  final String label;

  static ViolationStatus parse(String? raw) => values.firstWhere((s) => s.value == raw, orElse: () => pending);
}

/// Một báo cáo vi phạm (ADMIN xem; khách nhận lại ngay sau khi gửi).
class ViolationReport {
  const ViolationReport({
    required this.id,
    required this.productId,
    required this.productName,
    required this.reason,
    required this.status,
    this.productImageUrl,
    this.storeId,
    this.storeName,
    this.storeSuspended = false,
    this.reporterName,
    this.note,
    this.adminNote,
    this.createdAt,
    this.handledAt,
    this.pendingForProduct = 0,
  });

  final int id;
  final int productId;
  final String productName;
  final String? productImageUrl;
  final int? storeId;
  final String? storeName;
  final bool storeSuspended;
  final String? reporterName;
  final ViolationReason reason;
  final String? note;
  final ViolationStatus status;
  final String? adminNote;
  final DateTime? createdAt;
  final DateTime? handledAt;

  /// Số báo cáo đang chờ về cùng sản phẩm (nhiều người cùng báo = đáng xem trước).
  final int pendingForProduct;

  bool get isPending => status == ViolationStatus.pending;
}

abstract interface class ViolationRepository {
  Future<ViolationReport> report(int productId, ViolationReason reason, {String? note});

  /// [status] null = mọi trạng thái.
  Future<Paged<ViolationReport>> list({ViolationStatus? status, required int page, required int size});

  Future<ViolationReport> handle(int id, ViolationStatus status, {String? note});
}

@RestApi()
abstract class ViolationApi {
  factory ViolationApi(Dio dio, {String? baseUrl}) = _ViolationApi;

  @POST('/products/{id}/violations')
  Future<ApiResponse> report(@Path('id') int productId, @Body() Map<String, dynamic> body);

  @GET('/violations')
  Future<ApiResponse> list(@Query('status') String? status, @Query('page') int page, @Query('size') int size);

  @PUT('/violations/{id}')
  Future<ApiResponse> handle(@Path('id') int id, @Body() Map<String, dynamic> body);
}

@module
abstract class ViolationApiModule {
  @lazySingleton
  ViolationApi violationApi(Dio dio) => ViolationApi(dio);
}

@LazySingleton(as: ViolationRepository)
class ViolationRepositoryImpl implements ViolationRepository {
  ViolationRepositoryImpl(this._api);

  final ViolationApi _api;

  static ViolationReport fromJson(Json json) => ViolationReport(
        id: json.integer('id'),
        productId: json.integer('productId'),
        productName: json.str('productName', 'Sản phẩm'),
        productImageUrl: json.strOrNull('productImageUrl'),
        storeId: json.intOrNull('storeId'),
        storeName: json.strOrNull('storeName'),
        storeSuspended: json.flag('storeSuspended'),
        reporterName: json.strOrNull('reporterName'),
        reason: ViolationReason.parse(json.strOrNull('reason')),
        note: json.strOrNull('note'),
        status: ViolationStatus.parse(json.strOrNull('status')),
        adminNote: json.strOrNull('adminNote'),
        createdAt: json.dateTime('createdAt'),
        handledAt: json.dateTime('handledAt'),
        pendingForProduct: json.integer('pendingForProduct'),
      );

  static String? _trim(String? value) {
    final text = value?.trim() ?? '';
    return text.isEmpty ? null : text;
  }

  @override
  Future<ViolationReport> report(int productId, ViolationReason reason, {String? note}) async =>
      (await _api.report(productId, {'reason': reason.value, 'note': _trim(note)})).parse(fromJson);

  @override
  Future<Paged<ViolationReport>> list({ViolationStatus? status, required int page, required int size}) async =>
      (await _api.list(status?.value, page, size)).parsePage(fromJson);

  @override
  Future<ViolationReport> handle(int id, ViolationStatus status, {String? note}) async =>
      (await _api.handle(id, {'status': status.value, 'note': _trim(note)})).parse(fromJson);
}
