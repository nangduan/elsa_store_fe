import 'package:equatable/equatable.dart';

/// Một dòng hàng muốn đặt (từ giỏ hoặc "Mua ngay").
class CheckoutLine extends Equatable {
  const CheckoutLine({required this.variantId, required this.quantity});

  final int variantId;
  final int quantity;

  Map<String, dynamic> toJson() => {'productVariantId': variantId, 'quantity': quantity};

  @override
  List<Object?> get props => [variantId, quantity];
}

enum PaymentMethod {
  cod(0),
  vnpay(1),

  /// Thẻ giả lập (demo): BE trừ tiền qua ngân hàng mô phỏng ngay khi đặt đơn.
  mockCard(2);

  const PaymentMethod(this.code);

  /// Mã gửi lên BE (`paymentMethod`).
  final int code;
}

/// Một dòng của báo giá (giá do BE tính theo khuyến mãi hiện hành).
class QuoteLine extends Equatable {
  const QuoteLine({
    required this.variantId,
    required this.productId,
    required this.productName,
    this.color,
    this.size,
    this.imageUrl,
    required this.quantity,
    required this.originalUnitPrice,
    required this.unitPrice,
    required this.discount,
    required this.lineTotal,
    this.promotionName,
    this.availableStock,
    this.insufficientStock = false,
  });

  final int variantId;
  final int productId;
  final String productName;
  final String? color;
  final String? size;
  final String? imageUrl;
  final int quantity;
  final double originalUnitPrice;
  final double unitPrice;
  final double discount;
  final double lineTotal;
  final String? promotionName;

  /// Tồn kho hiện tại; `null` = không theo dõi kho.
  final int? availableStock;
  final bool insufficientStock;

  bool get hasDiscount => unitPrice < originalUnitPrice;

  String? get options {
    final parts = [color, size].where((p) => p != null && p.trim().isNotEmpty).toList();
    return parts.isEmpty ? null : parts.join(' / ');
  }

  @override
  List<Object?> get props => [variantId, quantity, unitPrice, lineTotal, availableStock, insufficientStock];
}

/// Báo giá cho bước đặt hàng.
class Quote extends Equatable {
  const Quote({
    required this.storeId,
    required this.storeName,
    required this.lines,
    required this.originalSubtotal,
    required this.subtotal,
    required this.productDiscount,
    required this.orderDiscount,
    this.couponCode,
    this.orderPromotionName,
    required this.totalDiscount,
    required this.total,
    this.discountNote,
    this.stockProblem = false,
    this.shippingFee = 0,
    this.freeShippingThreshold,
    this.amountToFreeShipping,
    this.coinBalance = 0,
    this.coinsUsable = 0,
    this.coinsUsed = 0,
    this.coinsReward = 0,
  });

  final int storeId;
  final String storeName;
  final List<QuoteLine> lines;
  final double originalSubtotal;
  final double subtotal;
  final double productDiscount;
  final double orderDiscount;

  /// Mã giảm giá đã áp được.
  final String? couponCode;

  /// Khuyến mãi tự động áp cho cả đơn (khi không dùng mã).
  final String? orderPromotionName;
  final double totalDiscount;

  /// Khách phải trả: tiền hàng sau giảm + phí giao.
  final double total;
  final String? discountNote;
  final bool stockProblem;

  /// Phí giao hàng; 0 = miễn phí.
  final double shippingFee;

  /// Mức tiền hàng được miễn phí giao của cửa hàng; `null` = không có.
  final double? freeShippingThreshold;

  /// Còn thiếu bao nhiêu tiền hàng để được miễn phí giao; `null` khi đã miễn phí.
  final double? amountToFreeShipping;

  /// Số dư xu của khách.
  final int coinBalance;

  /// Xu tối đa dùng được cho đơn này (1 xu = 1đ, tối đa một nửa tiền hàng).
  final int coinsUsable;

  /// Xu đang dùng (đã trừ vào [total]).
  final int coinsUsed;

  /// Xu sẽ nhận khi đơn hoàn thành.
  final int coinsReward;

  int get itemCount => lines.fold(0, (sum, line) => sum + line.quantity);

  @override
  List<Object?> get props =>
      [storeId, lines, subtotal, orderDiscount, couponCode, total, stockProblem, shippingFee, amountToFreeShipping, coinsUsed];
}

/// Địa chỉ trong sổ địa chỉ của khách.
class ShippingAddress extends Equatable {
  const ShippingAddress({
    this.id,
    required this.fullName,
    required this.phone,
    this.province,
    this.district,
    this.ward,
    required this.detail,
    this.isDefault = false,
  });

  final int? id;
  final String fullName;
  final String phone;
  final String? province;
  final String? district;
  final String? ward;
  final String detail;
  final bool isDefault;

  /// "Số nhà, phường, quận, tỉnh".
  String get fullAddress => [detail, ward, district, province]
      .where((part) => part != null && part.trim().isNotEmpty)
      .map((part) => part!.trim())
      .join(', ');

  ShippingAddress copyWith({bool? isDefault}) => ShippingAddress(
        id: id,
        fullName: fullName,
        phone: phone,
        province: province,
        district: district,
        ward: ward,
        detail: detail,
        isDefault: isDefault ?? this.isDefault,
      );

  @override
  List<Object?> get props => [id, fullName, phone, province, district, ward, detail, isDefault];
}

/// Mã giảm giá đang chạy của cửa hàng.
class Coupon extends Equatable {
  const Coupon({
    required this.code,
    required this.name,
    this.description,
    required this.isPercent,
    required this.value,
    this.minOrderValue,
    this.endDate,
    this.productIds = const [],
  });

  final String code;
  final String name;
  final String? description;
  final bool isPercent;
  final double value;
  final double? minOrderValue;
  final DateTime? endDate;

  /// Sản phẩm được dùng mã; rỗng = mọi sản phẩm của cửa hàng.
  final List<int> productIds;

  bool appliesTo(int productId) => productIds.isEmpty || productIds.contains(productId);

  @override
  List<Object?> get props => [code, value, isPercent, minOrderValue, endDate, productIds];
}

/// Link thanh toán VNPay của một đơn.
class PaymentLink extends Equatable {
  const PaymentLink({required this.orderId, required this.url});

  final int orderId;
  final String url;

  @override
  List<Object?> get props => [orderId, url];
}

/// Kết quả thanh toán sau khi BE đã kiểm chữ ký VNPay.
class PaymentResult extends Equatable {
  const PaymentResult({
    required this.orderId,
    this.orderCode,
    required this.paid,
    this.amount,
    this.message,
  });

  final int orderId;
  final String? orderCode;
  final bool paid;
  final double? amount;
  final String? message;

  @override
  List<Object?> get props => [orderId, paid, message];
}
