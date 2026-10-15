import '../../../../core/network/json_reader.dart';
import '../../domain/entities/checkout.dart';

abstract final class QuoteModel {
  static Quote fromJson(Json json) => Quote(
        storeId: json.integer('storeId'),
        storeName: json.str('storeName'),
        lines: json.listOf('items', _line),
        originalSubtotal: json.decimal('originalSubtotal'),
        subtotal: json.decimal('subtotal'),
        productDiscount: json.decimal('productDiscount'),
        orderDiscount: json.decimal('orderDiscount'),
        couponCode: json.strOrNull('couponCode'),
        orderPromotionName: json.strOrNull('orderPromotionName'),
        totalDiscount: json.decimal('totalDiscount'),
        total: json.decimal('total'),
        discountNote: json.strOrNull('discountNote'),
        stockProblem: json.flag('stockProblem'),
        shippingFee: json.decimal('shippingFee'),
        freeShippingThreshold: json.doubleOrNull('freeShippingThreshold'),
        amountToFreeShipping: json.doubleOrNull('amountToFreeShipping'),
        coinBalance: json.integer('coinBalance'),
        coinsUsable: json.integer('coinsUsable'),
        coinsUsed: json.integer('coinsUsed'),
        coinsReward: json.integer('coinsReward'),
      );

  static QuoteLine _line(Json json) => QuoteLine(
        variantId: json.integer('productVariantId'),
        productId: json.integer('productId'),
        productName: json.str('productName'),
        color: json.strOrNull('color'),
        size: json.strOrNull('size'),
        imageUrl: json.strOrNull('imageUrl'),
        quantity: json.integer('quantity'),
        originalUnitPrice: json.decimal('originalUnitPrice'),
        unitPrice: json.decimal('unitPrice'),
        discount: json.decimal('discount'),
        lineTotal: json.decimal('lineTotal'),
        promotionName: json.strOrNull('promotionName'),
        availableStock: json.intOrNull('availableStock'),
        insufficientStock: json.flag('insufficientStock'),
      );
}

abstract final class AddressModel {
  static ShippingAddress fromJson(Json json) => ShippingAddress(
        id: json.intOrNull('id'),
        fullName: json.str('fullName'),
        phone: json.str('phone'),
        province: json.strOrNull('province'),
        district: json.strOrNull('district'),
        ward: json.strOrNull('ward'),
        detail: json.str('detail'),
        isDefault: json.flag('isDefault'),
      );

  static Json toJson(ShippingAddress address) => {
        'fullName': address.fullName.trim(),
        'phone': address.phone.trim(),
        if (address.province != null) 'province': address.province,
        if (address.district != null) 'district': address.district,
        if (address.ward != null) 'ward': address.ward,
        'detail': address.detail.trim(),
        'isDefault': address.isDefault,
      };
}

abstract final class CouponModel {
  static Coupon fromJson(Json json) => Coupon(
        code: json.str('couponCode'),
        name: json.str('name'),
        description: json.strOrNull('description'),
        isPercent: json.integer('type') == 2,
        value: json.decimal('value'),
        minOrderValue: json.doubleOrNull('minOrderValue'),
        endDate: json.date('endDate'),
        productIds: [
          for (final id in (json['productIds'] as List?) ?? const []) if (id is num) id.toInt(),
        ],
      );
}

abstract final class PaymentModels {
  static PaymentLink link(Json json) => PaymentLink(
        orderId: json.integer('orderId'),
        url: json.str('paymentUrl'),
      );

  static PaymentResult result(Json json) => PaymentResult(
        orderId: json.integer('orderId'),
        orderCode: json.strOrNull('orderCode'),
        paid: json.flag('paid'),
        amount: json.doubleOrNull('amount'),
        message: json.strOrNull('message'),
      );
}
