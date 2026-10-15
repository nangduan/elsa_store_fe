/// Chuỗi cho các tính năng AI: trợ lý trong chat với cửa hàng và trợ lý mua sắm Elsa.
abstract final class AiStrings {
  static const assistantName = 'Trợ lý AI';

  // Trợ lý mua sắm Elsa
  static const entry = 'Hỏi trợ lý AI gợi ý sản phẩm';
  static const entryHint = '"Giày chạy bộ dưới 1 triệu", "áo đi biển màu sáng"';
  static const shoppingTitle = 'Trợ lý mua sắm Elsa';
  static const shoppingIntro =
      'Mô tả thứ bạn đang tìm: loại sản phẩm, màu, ngân sách, dịp dùng. Trợ lý gợi ý vài sản phẩm phù hợp từ các cửa hàng, '
      'giá và tồn kho lấy trực tiếp từ hệ thống.';
  static const shoppingHint = 'Ví dụ: giày chạy bộ dưới 1,5 triệu';
  static const thinking = 'Trợ lý đang tìm sản phẩm…';
  static const newChat = 'Cuộc trò chuyện mới';
  static const examples = [
    'Gợi ý giày thể thao dưới 1,5 triệu',
    'Mình cần áo thun màu đen, cỡ M',
    'Có sản phẩm nào hợp đi biển không?',
  ];
  static const examplesTitle = 'Thử hỏi';
  static const disclaimer = 'Gợi ý do AI tạo ra từ dữ liệu sản phẩm. Hãy kiểm tra lại trước khi đặt hàng.';

  // Trợ lý trong chat
  static const suggest = 'Gợi ý trả lời bằng AI';
  static const askAssistant = 'Hỏi trợ lý AI';
  static const askAssistantOn = 'Trợ lý AI sẽ trả lời tin này';
  static const suggestionNote = 'Bản nháp AI soạn từ dữ liệu của cửa hàng — kiểm tra trước khi gửi.';
  static String suggestionHandoff(String reason) => 'AI đề nghị nhân viên xử lý: $reason';
  static const needsStaff = 'Cần nhân viên';
  static String handedOff(String? reason) =>
      'Trợ lý AI đã chuyển cho nhân viên${reason == null || reason.isEmpty ? '' : ': $reason'}';
  static const autoReplyTitle = 'Trợ lý AI tự trả lời';
  static String autoReplyHint(int seconds) =>
      'Khách nhắn mà sau ${_duration(seconds)} chưa ai trả lời thì trợ lý AI trả lời thay (gợi ý sản phẩm, giá, tồn kho). '
      'Việc cần người như huỷ đơn, đổi trả, khiếu nại được chuyển cho nhân viên.';
  static const autoReplyActiveForStaff =
      'Trợ lý AI đang bật: tin khách chưa ai trả lời sẽ được AI trả lời thay.';
  static const autoReplyOn = 'Đã bật trợ lý AI tự trả lời';
  static const autoReplyOff = 'Đã tắt trợ lý AI tự trả lời';

  static String _duration(int seconds) =>
      seconds < 60 ? '$seconds giây' : '${(seconds / 60).round()} phút';
}
