import 'package:equatable/equatable.dart';

/// Nhóm thông báo người dùng tự tắt được (BE `NotificationGroup`). Tin về đơn hàng, thanh toán, trả hàng luôn được gửi.
enum NotificationGroup {
  priceDrop('PRICE_DROP', 'Sản phẩm yêu thích giảm giá', 'Khi sản phẩm bạn đã thả tim được khuyến mãi'),
  newProduct('NEW_PRODUCT', 'Sản phẩm mới', 'Khi cửa hàng bạn theo dõi mở bán sản phẩm mới'),
  backInStock('BACK_IN_STOCK', 'Có hàng trở lại', 'Khi sản phẩm bạn đã thả tim có hàng lại'),
  storeReplies('STORE_REPLIES', 'Cửa hàng trả lời', 'Phản hồi cho đánh giá và câu hỏi của bạn'),
  cartReminder('CART_REMINDER', 'Nhắc giỏ hàng', 'Khi giỏ hàng còn sản phẩm mà bạn chưa đặt sau một ngày'),
  storeOffers('STORE_OFFERS', 'Ưu đãi từ cửa hàng', 'Khi cửa hàng bạn đã mua gửi ưu đãi hoặc mã giảm giá'),
  customerFeedback('CUSTOMER_FEEDBACK', 'Đánh giá và câu hỏi mới', 'Khi khách đánh giá hoặc hỏi về sản phẩm của cửa hàng');

  const NotificationGroup(this.value, this.label, this.description);

  final String value;
  final String label;
  final String description;

  /// `null` với nhóm app chưa biết (BE thêm nhóm mới) — bỏ qua thay vì hiện sai.
  static NotificationGroup? tryParse(String? raw) {
    for (final group in values) {
      if (group.value == raw) return group;
    }
    return null;
  }
}

class NotificationSetting extends Equatable {
  const NotificationSetting(this.group, {required this.enabled});

  final NotificationGroup group;
  final bool enabled;

  NotificationSetting withEnabled(bool value) => NotificationSetting(group, enabled: value);

  @override
  List<Object?> get props => [group, enabled];
}
