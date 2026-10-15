import '../../../core/utils/formatters.dart';
import '../domain/entities/checkout.dart';

/// Chữ hiển thị của một mã giảm giá, dùng chung cho màn thanh toán và trang sản phẩm.
extension CouponText on Coupon {
  /// "-50.000 ₫" hoặc "-10%".
  String get valueLabel => isPercent ? '-${Fmt.number(value)}%' : '-${Fmt.money(value)}';

  /// Lý do chưa dùng được mã cho đơn đang báo giá (cùng quy tắc với BE); `null` = dùng được.
  String? blockReason(Quote quote) {
    if (productIds.isNotEmpty && !quote.lines.any((line) => productIds.contains(line.productId))) {
      return 'Không áp dụng cho sản phẩm trong đơn';
    }
    final min = minOrderValue ?? 0;
    if (quote.subtotal < min) return 'Mua thêm ${Fmt.money(min - quote.subtotal)} để dùng mã';
    return null;
  }

  /// "Đơn từ 500.000 ₫ · HSD 30/10/2026".
  String get conditionsLabel => [
        if ((minOrderValue ?? 0) > 0) 'Đơn từ ${Fmt.money(minOrderValue)}',
        if (endDate != null) 'HSD ${Fmt.date(endDate)}',
      ].join(' · ');
}
