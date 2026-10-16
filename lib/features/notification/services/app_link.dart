import 'package:equatable/equatable.dart';

/// Deep link `elsastore://…` — mở app từ email (qua trang `/app-links` của BE)
/// hoặc khi chạm vào thông báo đẩy.
sealed class AppLink extends Equatable {
  const AppLink();

  static const scheme = 'elsastore';

  static AppLink? parse(String? raw) {
    final text = raw?.trim() ?? '';
    if (text.isEmpty) return null;
    final uri = Uri.tryParse(text);
    if (uri == null || uri.scheme != scheme) return null;
    // elsastore://orders → host "orders"; elsastore://notifications → host "notifications".
    final segments = [uri.host, ...uri.pathSegments].where((s) => s.isNotEmpty).toList();
    return switch (segments) {
      ['orders'] => const OrdersLink(),
      ['notifications'] => const NotificationsLink(),
      ['store-status'] => const StoreStatusLink(),
      ['inventory'] => const InventoryLink(),
      ['returns'] => const ReturnsLink(),
      ['reviews'] => const StoreReviewsLink(),
      ['questions'] => const StoreQuestionsLink(),
      ['coins'] => const CoinsLink(),
      ['cart'] => const CartLink(),
      ['violations'] => const ViolationsLink(),
      ['products', final id] when int.tryParse(id) != null => ProductLink(int.parse(id)),
      ['stores', final id] when int.tryParse(id) != null => StoreLink(int.parse(id)),
      ['chat', final id] when int.tryParse(id) != null => ChatLink(int.parse(id)),
      ['store-registrations', final id] when int.tryParse(id) != null =>
        StoreRegistrationLink(int.parse(id)),
      _ => null,
    };
  }

  @override
  List<Object?> get props => const [];
}

/// Danh sách đơn hàng: đơn của khách, hoặc toàn bộ đơn với admin.
final class OrdersLink extends AppLink {
  const OrdersLink();
}

final class NotificationsLink extends AppLink {
  const NotificationsLink();
}

/// Yêu cầu trả hàng: của khách hoặc gửi tới cửa hàng, tuỳ người mở.
final class ReturnsLink extends AppLink {
  const ReturnsLink();
}

/// Đánh giá của khách về sản phẩm của cửa hàng (màn trả lời đánh giá).
final class StoreReviewsLink extends AppLink {
  const StoreReviewsLink();
}

/// Báo cáo vi phạm chờ ADMIN xử lý.
final class ViolationsLink extends AppLink {
  const ViolationsLink();
}

/// Giỏ hàng của khách (nhắc giỏ hàng bị bỏ quên).
final class CartLink extends AppLink {
  const CartLink();
}

/// Ví xu và hạng thành viên của khách.
final class CoinsLink extends AppLink {
  const CoinsLink();
}

/// Câu hỏi của khách về sản phẩm của cửa hàng (màn trả lời câu hỏi).
final class StoreQuestionsLink extends AppLink {
  const StoreQuestionsLink();
}

/// Trang một sản phẩm (ví dụ: cửa hàng vừa trả lời đánh giá của khách).
final class ProductLink extends AppLink {
  const ProductLink(this.productId);

  final int productId;

  @override
  List<Object?> get props => [productId];
}

/// Trang công khai của một cửa hàng (liên kết chia sẻ).
final class StoreLink extends AppLink {
  const StoreLink(this.storeId);

  final int storeId;

  @override
  List<Object?> get props => [storeId];
}

/// Kho hàng của cửa hàng, lọc sẵn sản phẩm sắp hết (cảnh báo tồn kho).
final class InventoryLink extends AppLink {
  const InventoryLink();
}

/// Trạng thái xét duyệt cửa hàng của chủ cửa hàng đang đăng nhập.
final class StoreStatusLink extends AppLink {
  const StoreStatusLink();
}

/// Hồ sơ mở cửa hàng cần ADMIN xét duyệt.
final class StoreRegistrationLink extends AppLink {
  const StoreRegistrationLink(this.storeId);

  final int storeId;

  @override
  List<Object?> get props => [storeId];
}

/// Một cuộc trò chuyện giữa khách và cửa hàng.
final class ChatLink extends AppLink {
  const ChatLink(this.conversationId);

  final int conversationId;

  @override
  List<Object?> get props => [conversationId];
}
