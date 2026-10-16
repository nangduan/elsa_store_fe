import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../component/component.dart';
import '../config/app_config.dart';

/// Liên kết http mở app (qua trang `/app-links` của BE) để chia sẻ sản phẩm / cửa hàng — gửi qua Zalo, Messenger… đều
/// bấm được, khác với `elsastore://` mà nhiều ứng dụng không cho bấm.
abstract final class ShareLinks {
  static String product(int id) => '${AppConfig.baseUrl}/app-links/products/$id';

  static String store(int id) => '${AppConfig.baseUrl}/app-links/stores/$id';

  /// Sao chép [url] vào bộ nhớ tạm và báo cho người dùng.
  static Future<void> copy(BuildContext context, String url, {required String what}) async {
    await Clipboard.setData(ClipboardData(text: url));
    if (context.mounted) AppToast.success(context, 'Đã sao chép liên kết $what — dán vào tin nhắn để gửi bạn bè');
  }
}
