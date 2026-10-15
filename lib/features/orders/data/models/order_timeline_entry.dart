import '../../../../core/network/json_reader.dart';

/// Một mốc trên dòng thời gian của đơn (BE: `order_status_history`).
class OrderTimelineEntry {
  const OrderTimelineEntry({required this.status, this.at, this.byName, this.byRole, this.note});

  /// Tên enum trạng thái của BE (`CHUA_XAC_NHAN`, `DANG_GIAO`…).
  final String status;

  /// Lúc đổi; `null` khi không biết (đơn cũ bị huỷ trước khi có lịch sử).
  final DateTime? at;

  /// Tên người đổi; khách không thấy tên nhân viên nên `null` với mốc do cửa hàng làm.
  final String? byName;

  /// `CUSTOMER`, `STORE`, `SYSTEM`; `null` ở đơn cũ.
  final String? byRole;

  /// Lý do huỷ hoặc ghi chú ("Đã thanh toán qua VNPay").
  final String? note;

  bool get byCustomer => byRole == 'CUSTOMER';

  bool get byStore => byRole == 'STORE';

  bool get bySystem => byRole == 'SYSTEM';

  factory OrderTimelineEntry.fromJson(Map<String, dynamic> json) => OrderTimelineEntry(
        status: json.str('status'),
        at: json.dateTime('at'),
        byName: json.strOrNull('byName'),
        byRole: json.strOrNull('byRole'),
        note: json.strOrNull('note'),
      );
}
