import '../../../../core/network/json_reader.dart';
import 'order_item_response.dart';
import 'order_timeline_entry.dart';

/// Đơn hàng. Khách thấy đơn của mình; cửa hàng thấy đơn của cửa hàng kèm khách và người lập đơn.
class OrderResponse {
  final int? id;
  final String? code;
  final String? orderDate;

  /// Tổng theo giá gốc.
  final double? totalAmount;

  /// Tổng tiền được giảm (khuyến mãi sản phẩm + giảm cả đơn / mã giảm giá).
  final double? discountAmount;

  /// Số tiền khách trả (đã gồm phí giao).
  final double? finalAmount;

  /// Phí giao hàng; 0 = miễn phí; `null` ở đơn tại quầy / đơn cũ.
  final double? shippingFee;

  /// Số theo nhãn của màn Đơn hàng: 0 mới, 1 đã xác nhận, 2 đang giao, 3 hoàn tất, 4 đã huỷ.
  final int? status;

  /// Tên enum của BE (`CHUA_XAC_NHAN`, `DA_XAC_NHAN`, `DANG_GIAO`, `HOAN_THANH`, `DA_HUY`).
  final String? statusName;

  /// `CHUA_THANH_TOAN`, `CHO_THANH_TOAN`, `DA_THANH_TOAN`, `THAT_BAI`.
  final String? paymentStatus;

  /// `COD` hoặc `VNPAY` (trống ở đơn cũ).
  final String? paymentMethod;
  final String? couponCode;
  final String? discountNote;
  final List<OrderItemResponse> items;
  final int? storeId;
  final String? storeName;
  final int? customerId;
  final String? customerName;
  final String? customerPhone;
  final String? receiverName;
  final String? receiverPhone;
  final String? shippingAddress;
  final String? note;

  /// Nhân viên lập đơn tại quầy; trống với đơn khách tự đặt.
  final String? handledByName;

  /// Trạng thái mà người đang xem được phép chuyển sang (BE tính theo vai trò, trạng thái và thanh toán). `null` khi
  /// BE cũ chưa gửi trường này.
  final List<String>? allowedNextStatuses;

  /// Lý do huỷ (khi đơn đã huỷ và người huỷ có nhập).
  final String? cancelReason;

  /// Đơn vị vận chuyển và mã vận đơn cửa hàng nhập khi giao (có thể trống).
  final String? shippingCarrier;
  final String? trackingCode;

  /// Ghi chú nội bộ của cửa hàng — BE chỉ trả cho người của cửa hàng / ADMIN.
  final String? internalNote;
  final String? internalNoteBy;
  final DateTime? internalNoteAt;

  bool get hasTracking => (shippingCarrier ?? '').isNotEmpty || (trackingCode ?? '').isNotEmpty;

  /// Xu đã dùng cho đơn (đã gồm trong [discountAmount]).
  final int? coinsUsed;

  /// Xu đã nhận khi đơn hoàn thành.
  final int? coinsEarned;

  /// Xu sẽ nhận khi đơn hoàn thành (đơn đang xử lý của khách).
  final int? coinsReward;

  /// Hạn cuối gửi yêu cầu trả hàng (đơn đã hoàn thành); `null` = không trả được.
  final DateTime? returnDeadline;

  /// Dòng thời gian, cũ nhất trước — chỉ có khi xem một đơn (danh sách để trống).
  final List<OrderTimelineEntry> timeline;

  OrderResponse({
    this.id,
    this.code,
    this.orderDate,
    this.totalAmount,
    this.discountAmount,
    this.finalAmount,
    this.shippingFee,
    this.status,
    this.statusName,
    this.paymentStatus,
    this.paymentMethod,
    this.couponCode,
    this.discountNote,
    this.items = const [],
    this.storeId,
    this.storeName,
    this.customerId,
    this.customerName,
    this.customerPhone,
    this.receiverName,
    this.receiverPhone,
    this.shippingAddress,
    this.note,
    this.handledByName,
    this.allowedNextStatuses,
    this.cancelReason,
    this.shippingCarrier,
    this.trackingCode,
    this.internalNote,
    this.internalNoteBy,
    this.internalNoteAt,
    this.coinsUsed,
    this.coinsEarned,
    this.coinsReward,
    this.returnDeadline,
    this.timeline = const [],
  });

  bool get isNew => statusName == 'CHUA_XAC_NHAN' || (statusName == null && status == 0);
  bool get isConfirmed => statusName == 'DA_XAC_NHAN' || (statusName == null && status == 1);
  bool get isShipping => statusName == 'DANG_GIAO' || (statusName == null && status == 2);
  bool get isCompleted => statusName == 'HOAN_THANH' || (statusName == null && status == 3);
  bool get isCancelled => statusName == 'DA_HUY' || (statusName == null && status == 4);
  bool get isPaid => paymentStatus == 'DA_THANH_TOAN';
  bool get isOnlinePayment => paymentMethod == 'VNPAY';

  /// Thẻ giả lập (demo): trả trước như VNPay nhưng không có trang thanh toán, không trả lại được.
  bool get isMockCard => paymentMethod == 'MOCK';

  /// Trả tiền trước khi giao (VNPay hoặc thẻ giả lập).
  bool get isPrepaid => isOnlinePayment || isMockCard;

  /// Đơn trả qua VNPay chưa thanh toán xong (chờ hoặc thất bại) — khách trả lại được.
  bool get canPayOnline =>
      isOnlinePayment && !isPaid && !isCancelled && !isCompleted && (finalAmount ?? 0) > 0;

  bool get hasDiscount => (discountAmount ?? 0) > 0;

  /// Còn trong hạn gửi yêu cầu trả hàng (BE vẫn kiểm lại số lượng đã trả, yêu cầu đang mở).
  bool canRequestReturn(DateTime now) => isCompleted && returnDeadline != null && now.isBefore(returnDeadline!);

  /// Người xem được chuyển đơn sang [statusName]. Với BE cũ (không gửi danh sách) trả `null` để màn tự quyết.
  bool? allows(String statusName) => allowedNextStatuses?.contains(statusName);

  /// BE trả trạng thái đơn dạng chuỗi enum (`CHUA_XAC_NHAN`…); bản cũ trả số.
  static int? _parseStatus(Object? raw) {
    if (raw is int) return raw;
    return switch (raw) {
      'CHUA_XAC_NHAN' => 0,
      'DA_XAC_NHAN' => 1,
      'DANG_GIAO' => 2,
      'HOAN_THANH' => 3,
      'DA_HUY' => 4,
      _ => null,
    };
  }

  factory OrderResponse.fromJson(Map<String, dynamic> json) {
    final rawStatus = json['status'];
    final rawAllowed = json['allowedNextStatuses'];
    return OrderResponse(
      id: json.intOrNull('id'),
      code: json.strOrNull('code'),
      orderDate: json.strOrNull('orderDate'),
      totalAmount: json.doubleOrNull('totalAmount'),
      discountAmount: json.doubleOrNull('discountAmount'),
      finalAmount: json.doubleOrNull('finalAmount'),
      shippingFee: json.doubleOrNull('shippingFee'),
      status: _parseStatus(rawStatus),
      statusName: rawStatus is String ? rawStatus : null,
      paymentStatus: json.strOrNull('paymentStatus'),
      paymentMethod: json.strOrNull('paymentMethod'),
      couponCode: json.strOrNull('couponCode'),
      discountNote: json.strOrNull('discountNote'),
      items: json.listOf('items', OrderItemResponse.fromJson),
      storeId: json.intOrNull('storeId'),
      storeName: json.strOrNull('storeName'),
      customerId: json.intOrNull('customerId'),
      customerName: json.strOrNull('customerName'),
      customerPhone: json.strOrNull('customerPhone'),
      receiverName: json.strOrNull('receiverName'),
      receiverPhone: json.strOrNull('receiverPhone'),
      shippingAddress: json.strOrNull('shippingAddress'),
      note: json.strOrNull('note'),
      handledByName: json.strOrNull('handledByName'),
      allowedNextStatuses: rawAllowed is List ? rawAllowed.map((e) => e.toString()).toList() : null,
      cancelReason: json.strOrNull('cancelReason'),
      shippingCarrier: json.strOrNull('shippingCarrier'),
      trackingCode: json.strOrNull('trackingCode'),
      internalNote: json.strOrNull('internalNote'),
      internalNoteBy: json.strOrNull('internalNoteBy'),
      internalNoteAt: json.dateTime('internalNoteAt'),
      coinsUsed: json.intOrNull('coinsUsed'),
      coinsEarned: json.intOrNull('coinsEarned'),
      coinsReward: json.intOrNull('coinsReward'),
      returnDeadline: json.dateTime('returnDeadline'),
      timeline: json.listOf('timeline', OrderTimelineEntry.fromJson),
    );
  }
}
