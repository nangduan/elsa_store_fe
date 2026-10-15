import '../../../../core/color/status_colors.dart';
import '../../../../core/utils/formatters.dart';

/// Cách giảm — khớp `type` của BE (1 giảm tiền, 2 giảm phần trăm).
enum PromotionKind {
  amount(1, 'Giảm tiền'),
  percent(2, 'Giảm %');

  const PromotionKind(this.value, this.label);

  final int value;
  final String label;

  static PromotionKind fromValue(int? value) => value == 2 ? percent : amount;
}

/// Khuyến mãi áp vào đâu. BE suy ra từ dữ liệu: có mã → mã giảm giá; không mã mà có sản phẩm → giảm giá sản phẩm;
/// không mã, không sản phẩm → giảm cả đơn.
enum PromotionScope {
  products('Giảm giá sản phẩm', 'Tự hạ giá các sản phẩm được chọn, khách thấy ngay giá khuyến mãi'),
  order('Giảm cả đơn', 'Tự trừ vào tổng đơn khi đạt giá trị tối thiểu'),
  coupon('Mã giảm giá', 'Khách nhập mã ở bước thanh toán; thay cho khoản giảm cả đơn tự động');

  const PromotionScope(this.label, this.description);

  final String label;
  final String description;
}

/// Tình trạng theo ngày và công tắc bật / tắt.
enum PromotionPhase {
  running('Đang chạy', StatusTone.success),
  upcoming('Sắp diễn ra', StatusTone.info),
  ended('Đã kết thúc', StatusTone.neutral),
  paused('Tạm dừng', StatusTone.warning);

  const PromotionPhase(this.label, this.tone);

  final String label;
  final StatusTone tone;
}

class Promotion {
  const Promotion({
    required this.id,
    required this.name,
    required this.kind,
    required this.value,
    required this.enabled,
    this.description,
    this.startDate,
    this.endDate,
    this.couponCode,
    this.minOrderValue,
    this.productIds = const [],
    this.activeNow,
  });

  final int id;
  final String name;
  final String? description;
  final PromotionKind kind;
  final double value;
  final DateTime? startDate;
  final DateTime? endDate;

  /// `status = 1` ở BE.
  final bool enabled;
  final String? couponCode;
  final double? minOrderValue;
  final List<int> productIds;

  /// BE tính theo ngày giờ Việt Nam; `null` khi BE cũ chưa trả.
  final bool? activeNow;

  bool get hasCoupon => (couponCode ?? '').trim().isNotEmpty;

  PromotionScope get scope => hasCoupon
      ? PromotionScope.coupon
      : productIds.isNotEmpty
          ? PromotionScope.products
          : PromotionScope.order;

  String get valueLabel => kind == PromotionKind.percent ? 'Giảm ${Fmt.percent(value)}' : 'Giảm ${Fmt.money(value)}';

  /// "14/10/2026 – 31/10/2026", "Từ 14/10/2026", "Đến 31/10/2026" hoặc "Không giới hạn".
  String get periodLabel {
    if (startDate == null && endDate == null) return 'Không giới hạn thời gian';
    if (startDate == null) return 'Đến ${Fmt.date(endDate)}';
    if (endDate == null) return 'Từ ${Fmt.date(startDate)}';
    return '${Fmt.date(startDate)} – ${Fmt.date(endDate)}';
  }

  PromotionPhase phase(DateTime now) {
    if (!enabled) return PromotionPhase.paused;
    final today = DateTime(now.year, now.month, now.day);
    if (startDate != null && startDate!.isAfter(today)) return PromotionPhase.upcoming;
    if (endDate != null && endDate!.isBefore(today)) return PromotionPhase.ended;
    return PromotionPhase.running;
  }
}

/// Nội dung form tạo / sửa khuyến mãi.
class PromotionDraft {
  const PromotionDraft({
    required this.name,
    required this.kind,
    required this.value,
    required this.scope,
    this.description = '',
    this.startDate,
    this.endDate,
    this.enabled = true,
    this.couponCode = '',
    this.minOrderValue,
    this.productIds = const {},
  });

  factory PromotionDraft.from(Promotion p) => PromotionDraft(
        name: p.name,
        description: p.description ?? '',
        kind: p.kind,
        value: p.value,
        scope: p.scope,
        startDate: p.startDate,
        endDate: p.endDate,
        enabled: p.enabled,
        couponCode: p.couponCode ?? '',
        minOrderValue: p.minOrderValue,
        productIds: p.productIds.toSet(),
      );

  static final _couponPattern = RegExp(r'^[A-Z0-9_-]{3,30}$');

  final String name;
  final String description;
  final PromotionKind kind;
  final double value;
  final PromotionScope scope;
  final DateTime? startDate;
  final DateTime? endDate;
  final bool enabled;
  final String couponCode;
  final double? minOrderValue;
  final Set<int> productIds;

  String get normalizedCoupon => couponCode.trim().toUpperCase();

  PromotionDraft copyWith({bool? enabled}) => PromotionDraft(
        name: name,
        description: description,
        kind: kind,
        value: value,
        scope: scope,
        startDate: startDate,
        endDate: endDate,
        enabled: enabled ?? this.enabled,
        couponCode: couponCode,
        minOrderValue: minOrderValue,
        productIds: productIds,
      );

  /// Lỗi đầu tiên của form (tiếng Việt), `null` khi hợp lệ — kiểm cùng các quy tắc với BE để báo sớm.
  String? get error {
    if (name.trim().isEmpty) return 'Nhập tên khuyến mãi';
    if (value <= 0) return 'Mức giảm phải lớn hơn 0';
    if (kind == PromotionKind.percent && value > 100) return 'Giảm theo phần trăm tối đa 100%';
    if ((minOrderValue ?? 0) < 0) return 'Giá trị đơn tối thiểu không được âm';
    if (startDate != null && endDate != null && endDate!.isBefore(startDate!)) {
      return 'Ngày kết thúc phải sau ngày bắt đầu';
    }
    if (scope == PromotionScope.products && productIds.isEmpty) return 'Chọn ít nhất một sản phẩm được giảm giá';
    if (scope == PromotionScope.coupon && !_couponPattern.hasMatch(normalizedCoupon)) {
      return 'Mã giảm giá gồm 3–30 ký tự: chữ không dấu, số, "-" hoặc "_"';
    }
    return null;
  }

  /// Giảm cả đơn không gắn sản phẩm; mã giảm giá không chọn sản phẩm = áp cho mọi sản phẩm.
  Map<String, dynamic> toJson() {
    final description = this.description.trim();
    return {
      'name': name.trim(),
      'description': description.isEmpty ? null : description,
      'type': kind.value,
      'value': value,
      'startDate': startDate == null ? null : Fmt.apiDate(startDate!),
      'endDate': endDate == null ? null : Fmt.apiDate(endDate!),
      'status': enabled ? 1 : 0,
      'couponCode': scope == PromotionScope.coupon ? normalizedCoupon : null,
      'minOrderValue': scope == PromotionScope.products ? null : minOrderValue,
      'productIds': scope == PromotionScope.order ? <int>[] : (productIds.toList()..sort()),
    };
  }
}

/// Sản phẩm của cửa hàng để chọn áp khuyến mãi.
class ProductOption {
  const ProductOption({required this.id, required this.name, this.imageUrl, this.price, this.visible = true});

  final int id;
  final String name;
  final String? imageUrl;
  final double? price;

  /// Sản phẩm đang ẩn vẫn chọn được (khi hiện lại sẽ được giảm giá).
  final bool visible;
}
