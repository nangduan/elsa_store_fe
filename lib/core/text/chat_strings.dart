/// Chuỗi cho tính năng nhắn tin giữa khách hàng và cửa hàng.
abstract final class ChatStrings {
  static const title = 'Tin nhắn';
  static const storeInbox = 'Tin nhắn khách hàng';

  // Hộp thư
  static const emptyCustomer = 'Chưa có cuộc trò chuyện nào';
  static const emptyCustomerHint =
      'Mở một sản phẩm và chạm "Nhắn tin" để hỏi cửa hàng về mẫu mã, giá hay tồn kho.';
  static const emptyStore = 'Chưa có khách nào nhắn tin';
  static const emptyStoreHint = 'Tin nhắn khách gửi tới cửa hàng sẽ hiện ở đây.';
  static const loginPrompt = 'Đăng nhập để nhắn tin với cửa hàng và xem lại các cuộc trò chuyện.';
  static const you = 'Bạn';
  static const guest = 'Khách hàng';
  static String unreadCount(int n) => n > 99 ? '99+' : '$n';

  // Cuộc trò chuyện
  static const messageStore = 'Nhắn tin với cửa hàng';
  static const inputHint = 'Nhập tin nhắn…';
  static const askAiHint = 'Hỏi trợ lý AI về sản phẩm…';
  static const send = 'Gửi';
  static const sending = 'Đang gửi…';
  static const failed = 'Chưa gửi được · Chạm để gửi lại';
  static const retry = 'Gửi lại';
  static const discard = 'Xoá tin';
  static const reconnecting = 'Đang kết nối lại — tin nhắn vẫn được gửi';
  static const loadOlderFailed = 'Không tải được tin cũ hơn';
  static const today = 'Hôm nay';
  static const yesterday = 'Hôm qua';
  static String greeting(String storeName) => 'Gửi lời chào tới $storeName';
  static const greetingHint =
      'Hỏi về mẫu mã, màu sắc, cỡ, tồn kho… Chủ cửa hàng, quản lý và nhân viên đều nhận được tin. '
      'Muốn được gợi ý nhanh, hãy bấm biểu tượng trợ lý AI.';
  static const storeEmptyHint = 'Khách chưa gửi tin nào.';
  static const tooLong = 'Tin nhắn tối đa 2.000 ký tự';
  static const productQuestion = 'Mình muốn hỏi về sản phẩm này';
  static const attachedProduct = 'Đính kèm sản phẩm';
  static const removeAttachment = 'Bỏ đính kèm';
  static const openProduct = 'Xem sản phẩm';
  static const productUnavailable = 'Ngừng bán';
  static const assistantThinking = 'Trợ lý AI đang soạn câu trả lời…';
  static const quickAsks = [
    'Gợi ý cho mình vài sản phẩm bán chạy',
    'Cửa hàng có giày thể thao dưới 1 triệu không?',
    'Mình cần một chiếc áo đi làm, màu nhạt',
  ];
}
