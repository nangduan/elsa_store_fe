import '../../../core/color/status_colors.dart';
import '../../../core/network/paged.dart';

/// Trạng thái yêu cầu trả hàng — khớp `ReturnStatus` của BE.
enum ReturnStatus {
  pending('CHO_DUYET', 'Chờ duyệt', StatusTone.warning),
  approved('DA_DUYET', 'Đã duyệt, chờ nhận hàng', StatusTone.info),
  rejected('TU_CHOI', 'Bị từ chối', StatusTone.danger),
  refunded('DA_HOAN_TIEN', 'Đã hoàn tiền', StatusTone.success),
  cancelled('DA_HUY', 'Đã huỷ', StatusTone.neutral);

  const ReturnStatus(this.value, this.label, this.tone);

  final String value;
  final String label;
  final StatusTone tone;

  static ReturnStatus parse(String? raw) =>
      ReturnStatus.values.firstWhere((s) => s.value == raw, orElse: () => ReturnStatus.pending);
}

/// Việc người đang xem làm được với yêu cầu (BE tính theo vai trò và trạng thái).
abstract final class ReturnAction {
  static const cancel = 'CANCEL';
  static const approve = 'APPROVE';
  static const reject = 'REJECT';
  static const refund = 'REFUND';
}

class ReturnLine {
  const ReturnLine({
    required this.productVariantId,
    this.productId,
    this.productName,
    this.color,
    this.size,
    this.imageUrl,
    this.quantity = 0,
    this.unitRefund,
    this.lineRefund,
  });

  final int productVariantId;
  final int? productId;
  final String? productName;
  final String? color;
  final String? size;
  final String? imageUrl;
  final int quantity;
  final double? unitRefund;
  final double? lineRefund;

  String? get options {
    final parts = [color, size].where((p) => (p ?? '').isNotEmpty).toList();
    return parts.isEmpty ? null : parts.join(' / ');
  }
}

class ReturnRequest {
  const ReturnRequest({
    required this.id,
    required this.code,
    required this.orderId,
    required this.status,
    required this.reason,
    this.orderCode,
    this.storeId,
    this.storeName,
    this.customerName,
    this.customerPhone,
    this.note,
    this.storeNote,
    this.suggestedRefund,
    this.refundAmount,
    this.createdAt,
    this.decidedAt,
    this.decidedByName,
    this.refundedAt,
    this.items = const [],
    this.allowedActions = const [],
  });

  final int id;
  final String code;
  final int orderId;
  final String? orderCode;
  final int? storeId;
  final String? storeName;
  final String? customerName;
  final String? customerPhone;
  final ReturnStatus status;
  final String reason;
  final String? note;

  /// Lời nhắn của cửa hàng: hướng dẫn gửi hàng, lý do từ chối, ghi chú hoàn tiền.
  final String? storeNote;

  /// Số tiền gợi ý hoàn (giá khách đã trả cho các món, không gồm phí giao).
  final double? suggestedRefund;
  final double? refundAmount;
  final DateTime? createdAt;
  final DateTime? decidedAt;

  /// Người duyệt / từ chối — khách không thấy.
  final String? decidedByName;
  final DateTime? refundedAt;
  final List<ReturnLine> items;
  final List<String> allowedActions;

  bool can(String action) => allowedActions.contains(action);

  int get itemCount => items.fold(0, (sum, line) => sum + line.quantity);
}

/// Một món khách chọn trả: biến thể và số lượng.
typedef ReturnPick = ({int productVariantId, int quantity});

abstract interface class ReturnRepository {
  Future<ReturnRequest> create({
    required int orderId,
    required List<ReturnPick> items,
    required String reason,
    String? note,
  });

  Future<Paged<ReturnRequest>> mine({int? orderId, required int page, required int size});

  Future<Paged<ReturnRequest>> forStore({ReturnStatus? status, required int page, required int size});

  Future<ReturnRequest> get(int id);

  Future<ReturnRequest> cancel(int id);

  Future<ReturnRequest> approve(int id, {String? note});

  Future<ReturnRequest> reject(int id, {required String note});

  Future<ReturnRequest> refund(int id, {double? amount, String? note});
}
