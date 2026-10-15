import '../../../core/utils/formatters.dart';
import '../domain/entities/checkout.dart';

/// Chữ hiển thị của một mã giảm giá, dùng chung cho màn thanh toán và trang sản phẩm.
extension CouponText on Coupon {
  /// "-50.000 ₫" hoặc "-10%".
  String get valueLabel => isPercent ? '-${Fmt.number(value)}%' : '-${Fmt.money(value)}';

  /// "Đơn từ 500.000 ₫ · HSD 30/10/2026".
  String get conditionsLabel => [
        if ((minOrderValue ?? 0) > 0) 'Đơn từ ${Fmt.money(minOrderValue)}',
        if (endDate != null) 'HSD ${Fmt.date(endDate)}',
      ].join(' · ');
}
