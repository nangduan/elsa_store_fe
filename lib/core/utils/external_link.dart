import 'external_link_stub.dart' if (dart.library.js_interop) 'external_link_web.dart' as platform;

/// Mở một trang web bên ngoài app. Chỉ dùng trên web (tab mới); trên điện thoại app mở trang trong WebView.
abstract final class ExternalLink {
  /// `true` nếu đã mở được.
  static bool openInNewTab(String url) => platform.openInNewTab(url);
}
