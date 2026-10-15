import 'package:auto_route/auto_route.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../../core/bloc/load_state.dart';
import '../../../../core/color/app_colors.dart';
import '../../../../core/component/component.dart';
import '../../../../core/di/injector.dart';
import '../../../../core/navigation/app_router.dart';
import '../../../../core/text/text.dart';
import '../../../../core/utils/external_link.dart';
import '../../domain/entities/checkout.dart';
import '../../domain/usecases/checkout_usecases.dart';

/// Thanh toán một đơn qua VNPay, dùng chung cho lúc đặt hàng và nút "Thanh toán lại".
///
/// Trên điện thoại: trang VNPay mở trong WebView; khi VNPay chuyển về địa chỉ kết quả (`/payment/vn-pay-callback`),
/// app chặn lại và gửi nguyên tham số cho BE — BE kiểm chữ ký rồi mới cập nhật đơn, nên app không thể tự báo "đã trả".
/// Trên web (không có WebView): mở tab mới, khách bấm kiểm tra khi đã trả xong, app đọc trạng thái đơn từ BE.
abstract final class VnPayFlow {
  /// Đường dẫn trả về mà BE khai báo với VNPay ({@code vnpay.returnUrl}).
  static const callbackPath = '/payment/vn-pay-callback';

  /// Kết quả thanh toán; `null` khi khách đóng trang thanh toán giữa chừng.
  static Future<PaymentResult?> pay(BuildContext context, int orderId) async {
    final link = await AppAction.run(context, () => runAction(() => getIt<CreateVnPayLink>()(orderId)));
    final url = link.value?.url;
    if (url == null || url.isEmpty || !context.mounted) return null;

    if (kIsWeb) return _payInBrowserTab(context, orderId, url);

    final params = await context.router.push<Map<String, String>>(VnPayRoute(url: url));
    if (params == null || !context.mounted) return null;
    final result = await AppAction.run(context, () => runAction(() => getIt<ConfirmVnPay>()(params)));
    return result.value;
  }

  static Future<PaymentResult?> _payInBrowserTab(BuildContext context, int orderId, String url) async {
    ExternalLink.openInNewTab(url);
    final check = await AppDialogs.confirm(
      context,
      title: CheckoutStrings.vnpayTitle,
      message: CheckoutStrings.vnpayOpenedInBrowser,
      confirmLabel: CheckoutStrings.checkPayment,
      cancelLabel: CheckoutStrings.cancelPayment,
      icon: Icons.open_in_new_rounded,
    );
    if (!check || !context.mounted) return null;
    final order = await AppAction.run(context, () => runAction(() => getIt<GetPlacedOrder>()(orderId)));
    final value = order.value;
    if (value == null) return null;
    return PaymentResult(
      orderId: orderId,
      orderCode: value.code,
      paid: value.isPaid,
      amount: value.finalAmount,
      message: value.isPaid ? CheckoutStrings.paymentSuccess : null,
    );
  }

  /// URL là địa chỉ VNPay trả kết quả về (theo đường dẫn, không phụ thuộc máy chủ).
  static bool isCallback(Uri uri) => uri.path.contains(callbackPath);
}

/// Trang thanh toán VNPay trong WebView. Trả về tham số VNPay gửi kèm địa chỉ kết quả (chưa tin — BE sẽ kiểm chữ ký).
@RoutePage()
class VnPayScreen extends StatefulWidget {
  const VnPayScreen({super.key, required this.url});

  final String url;

  @override
  State<VnPayScreen> createState() => _VnPayScreenState();
}

class _VnPayScreenState extends State<VnPayScreen> {
  late final WebViewController _controller;
  bool _loading = true;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) {
            if (mounted) setState(() => _loading = true);
          },
          onPageFinished: (_) {
            if (mounted) setState(() => _loading = false);
          },
          onNavigationRequest: (request) {
            final uri = Uri.tryParse(request.url);
            if (uri != null && VnPayFlow.isCallback(uri)) {
              _finish(uri.queryParameters);
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.url));
  }

  void _finish(Map<String, String> params) {
    if (_finished || !mounted) return;
    _finished = true;
    context.router.maybePop(Map<String, String>.from(params));
  }

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: CheckoutStrings.vnpayTitle,
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (_loading) const LinearProgressIndicator(minHeight: 2, color: AppColors.primary),
        ],
      ),
    );
  }
}
