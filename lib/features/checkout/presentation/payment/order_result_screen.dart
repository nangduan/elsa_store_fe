import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../../core/color/app_colors.dart';
import '../../../../core/component/component.dart';
import '../../../../core/navigation/app_router.dart';
import '../../../../core/style/style.dart';
import '../../../../core/text/text.dart';
import '../../../../core/utils/formatters.dart';
import '../../../orders/data/models/order_response.dart';
import '../../domain/entities/checkout.dart';
import 'vnpay_flow.dart';

/// Kết quả sau khi đặt hàng: COD → đặt thành công; VNPay → đã trả / chưa trả (kèm nút trả lại). Bấm quay lại về trang
/// chủ, không trở lại màn đặt hàng (tránh đặt trùng).
@RoutePage()
class OrderResultScreen extends StatefulWidget {
  const OrderResultScreen({super.key, required this.order, this.payment});

  final OrderResponse order;
  final PaymentResult? payment;

  @override
  State<OrderResultScreen> createState() => _OrderResultScreenState();
}

class _OrderResultScreenState extends State<OrderResultScreen> {
  late PaymentResult? _payment = widget.payment;

  OrderResponse get _order => widget.order;

  bool get _online => _order.isOnlinePayment;

  bool get _mock => _order.isMockCard;

  bool get _paid => _payment?.paid ?? _order.isPaid;

  Future<void> _payAgain() async {
    final id = _order.id;
    if (id == null) return;
    final result = await VnPayFlow.pay(context, id);
    if (result != null && mounted) setState(() => _payment = result);
  }

  void _home() => context.router.replaceAll([const MainBottomNavRoute()]);

  @override
  Widget build(BuildContext context) {
    final (icon, color, title, hint) = _mock
        ? (_order.isPaid
              ? (Icons.verified_rounded, AppColors.success, CheckoutStrings.paymentSuccess, CheckoutStrings.paidHint)
              : _order.isCancelled
              ? (Icons.cancel_rounded, AppColors.danger, CheckoutStrings.paymentFailed, CheckoutStrings.mockFailedHint)
              : (
                  Icons.schedule_rounded,
                  AppColors.warning,
                  CheckoutStrings.paymentPending,
                  CheckoutStrings.mockPendingHint,
                ))
        : !_online
        ? (Icons.check_circle_rounded, AppColors.success, CheckoutStrings.orderPlaced, CheckoutStrings.codPlacedHint)
        : _paid
        ? (Icons.verified_rounded, AppColors.success, CheckoutStrings.paymentSuccess, CheckoutStrings.paidHint)
        : (
            Icons.schedule_rounded,
            AppColors.warning,
            _payment == null ? CheckoutStrings.paymentPending : CheckoutStrings.paymentFailed,
            CheckoutStrings.unpaidHint,
          );
    final reason = _mock
        ? (_order.isCancelled ? _order.cancelReason : null)
        : _online && !_paid
        ? _payment?.message
        : null;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _home();
      },
      child: AppPage(
        title: CheckoutStrings.checkoutTitle,
        automaticallyImplyLeading: false,
        body: ListView(
          padding: AppSpacing.page,
          children: [
            const Gap(AppSpacing.xl),
            Icon(icon, size: 72, color: color),
            const Gap(AppSpacing.md),
            Text(title, textAlign: TextAlign.center, style: AppTextStyles.title),
            if (reason != null && reason.isNotEmpty) ...[
              const Gap(AppSpacing.xxs),
              Text(reason, textAlign: TextAlign.center, style: AppTextStyles.bodyMedium.colored(AppColors.danger)),
            ],
            const Gap(AppSpacing.xs),
            Text(hint, textAlign: TextAlign.center, style: AppTextStyles.bodySmall),
            const Gap(AppSpacing.lg),
            AppCard(
              child: Column(
                children: [
                  InfoRow(label: CheckoutStrings.orderCode, value: _order.code, icon: Icons.tag_rounded),
                  InfoRow(
                    label: CheckoutStrings.amount,
                    value: Fmt.money(_order.finalAmount),
                    icon: Icons.payments_outlined,
                  ),
                  InfoRow(
                    label: CheckoutStrings.paymentMethod,
                    value: CheckoutStrings.methodLabel(_order.paymentMethod),
                    icon: Icons.account_balance_wallet_outlined,
                  ),
                  if (_order.receiverName != null)
                    InfoRow(
                      label: CheckoutStrings.shippingTo,
                      value: '${_order.receiverName} · ${_order.receiverPhone ?? ''}\n${_order.shippingAddress ?? ''}',
                      icon: Icons.place_outlined,
                    ),
                ],
              ),
            ),
            const Gap(AppSpacing.lg),
            if (_online && !_paid) ...[
              AppButton(
                label: CheckoutStrings.payAgain,
                icon: Icons.account_balance_rounded,
                expand: true,
                onPressed: _payAgain,
              ),
              const Gap(AppSpacing.xs),
            ],
            AppButton.secondary(
              label: CheckoutStrings.viewOrder,
              icon: Icons.receipt_long_outlined,
              expand: true,
              onPressed: _order.id == null
                  ? null
                  : () =>
                        context.router.replaceAll([const MainBottomNavRoute(), OrderDetailRoute(orderId: _order.id!)]),
            ),
            const Gap(AppSpacing.xs),
            AppButton.text(label: CheckoutStrings.continueShopping, expand: true, onPressed: _home),
          ],
        ),
      ),
    );
  }
}
