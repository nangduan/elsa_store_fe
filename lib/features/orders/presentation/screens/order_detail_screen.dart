import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/bloc/load_state.dart';
import '../../../../core/color/app_colors.dart';
import '../../../../core/color/status_colors.dart';
import '../../../../core/component/component.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/di/injector.dart';
import '../../../../core/enums/app_enums.dart';
import '../../../../core/navigation/app_router.dart';
import '../../../../core/style/style.dart';
import '../../../../core/text/text.dart';
import '../../../../core/utils/formatters.dart';
import '../../../auth/presentation/session/session_cubit.dart';
import '../../../checkout/domain/entities/checkout.dart';
import '../../../checkout/presentation/payment/vnpay_flow.dart';
import '../../data/models/order_item_response.dart';
import '../../data/models/order_response.dart';
import '../../domain/usecases/order_usecases.dart';
import '../widgets/cancel_reason_sheet.dart';
import '../widgets/order_timeline_view.dart';
import '../widgets/internal_note_card.dart';
import '../widgets/order_widgets.dart';
import '../widgets/reorder_to_cart.dart';
import '../widgets/tracking_sheet.dart';
import '../../../review/domain/review.dart';
import '../../../review/presentation/widgets/review_form_sheet.dart';

@injectable
class OrderDetailCubit extends LoadCubit<OrderResponse> {
  OrderDetailCubit(this._get, this._status, this._payment, this._delete, this._tracking);

  final GetOrderUseCase _get;
  final UpdateOrderStatusUseCase _status;
  final UpdateOrderPaymentUseCase _payment;
  final DeleteOrderUseCase _delete;
  final UpdateOrderTrackingUseCase _tracking;

  int? _id;

  OrderDetailCubit init(int id) {
    _id = id;
    return this;
  }

  @override
  Future<void> load() => guard(() => _get(_id!));

  Future<ActionResult<OrderResponse>> setStatus(String status, {String? reason, String? carrier, String? trackingCode}) =>
      _apply(() => _status(_id!, status, reason: reason, carrier: carrier, trackingCode: trackingCode));

  Future<ActionResult<OrderResponse>> setTracking({String? carrier, String? trackingCode}) =>
      _apply(() => _tracking(_id!, carrier: carrier, trackingCode: trackingCode));

  Future<ActionResult<OrderResponse>> setPayment(String paymentStatus) =>
      _apply(() => _payment(_id!, paymentStatus));

  Future<ActionResult<void>> delete() => runAction(() => _delete(_id!));

  /// Chạy một thao tác trả về đơn mới (vd. ghi chú nội bộ) rồi cập nhật màn.
  Future<ActionResult<OrderResponse>> apply(Future<OrderResponse> Function() task) => _apply(task);

  Future<ActionResult<OrderResponse>> _apply(Future<OrderResponse> Function() task) async {
    final result = await runAction(task);
    if (result.isSuccess && !isClosed) emit(state.toSuccess(result.value!));
    return result;
  }
}

/// Chi tiết đơn hàng và thao tác theo vai trò: khách huỷ đơn chưa xác nhận và xác nhận đã nhận hàng khi đơn đang giao;
/// nhân viên / quản lý / chủ xác nhận, giao cho đơn vị vận chuyển, hoàn thành, huỷ (kèm lý do), ghi nhận thanh toán (xoá
/// đơn chỉ dành cho quản lý / chủ); ADMIN chỉ xem. Trả `true` khi đơn đã đổi.
@RoutePage()
class OrderDetailScreen extends StatelessWidget {
  const OrderDetailScreen({super.key, @PathParam('id') required this.orderId});

  final int orderId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<OrderDetailCubit>().init(orderId)..load(),
      child: const _DetailView(),
    );
  }
}

class _DetailView extends StatefulWidget {
  const _DetailView();

  @override
  State<_DetailView> createState() => _DetailViewState();
}

class _DetailViewState extends State<_DetailView> {
  bool _changed = false;

  Role get _role => getIt<SessionCubit>().session?.role ?? Role.user;

  Future<void> _run(
    Future<ActionResult<OrderResponse>> Function() task, {
    required String success,
    String? confirmTitle,
    String? confirmMessage,
    bool destructive = false,
  }) async {
    if (confirmTitle != null) {
      final ok = await AppDialogs.confirm(
        context,
        title: confirmTitle,
        message: confirmMessage ?? '',
        destructive: destructive,
      );
      if (!ok || !mounted) return;
    }
    final result = await AppAction.run(context, task, successMessage: success);
    if (result.isSuccess) _changed = true;
  }

  Future<void> _delete() async {
    final ok = await AppDialogs.confirm(
      context,
      title: 'Xoá đơn hàng?',
      message: 'Đơn hàng sẽ bị xoá vĩnh viễn và không khôi phục được.',
      confirmLabel: AppStrings.delete,
      destructive: true,
      icon: Icons.delete_outline_rounded,
    );
    if (!ok || !mounted) return;
    final result = await AppAction.run(
      context,
      () => context.read<OrderDetailCubit>().delete(),
      successMessage: 'Đã xoá đơn hàng',
    );
    if (result.isSuccess && mounted) Navigator.of(context).pop(true);
  }

  Future<void> _cancel({required bool customer}) async {
    final reason = await CancelReasonSheet.show(context, customer: customer);
    if (reason == null || !mounted) return;
    await _run(() => context.read<OrderDetailCubit>().setStatus('DA_HUY', reason: reason), success: 'Đã huỷ đơn hàng');
  }

  /// Sheet nhập đơn vị + mã vận đơn cũng là bước xác nhận "bắt đầu giao".
  Future<void> _ship() async {
    final input = await TrackingSheet.show(context, shipping: true);
    if (input == null || !mounted) return;
    await _run(
      () => context.read<OrderDetailCubit>().setStatus('DANG_GIAO', carrier: input.carrier, trackingCode: input.code),
      success: 'Đơn đang được giao',
    );
  }

  Future<void> _editTracking(OrderResponse order) async {
    final input = await TrackingSheet.show(
      context,
      shipping: false,
      carrier: order.shippingCarrier,
      code: order.trackingCode,
    );
    if (input == null || !mounted) return;
    await _run(
      () => context.read<OrderDetailCubit>().setTracking(carrier: input.carrier, trackingCode: input.code),
      success: 'Đã lưu mã vận đơn',
    );
  }

  Future<void> _editNote(OrderResponse order) async {
    final note = await InternalNoteCard.edit(context, order.internalNote);
    if (note == null || !mounted) return;
    await _run(
      () => context.read<OrderDetailCubit>().apply(() => getIt<UpdateInternalNote>()(order.id!, note.isEmpty ? null : note)),
      success: note.isEmpty ? 'Đã xoá ghi chú' : 'Đã lưu ghi chú',
    );
  }

  Future<void> _payAgain(OrderResponse order) async {
    final result = await VnPayFlow.pay(context, order.id!);
    if (!mounted || result == null) return;
    _changed = true;
    if (result.paid) {
      AppToast.success(context, CheckoutStrings.paymentSuccess);
    } else {
      AppToast.error(context, result.message ?? CheckoutStrings.paymentFailed);
    }
    await context.read<OrderDetailCubit>().load();
  }

  List<Widget> _actions(OrderResponse order) {
    final cubit = context.read<OrderDetailCubit>();
    final role = _role;
    if (role.isAdmin) return const [];
    // BE gửi sẵn các bước được phép theo vai trò / trạng thái / thanh toán; BE cũ thì tự suy như trước.
    bool can(String status, bool fallback) => order.allows(status) ?? fallback;
    if (role.isCustomer) {
      final reorder = [
        for (final item in order.items)
          if (item.productVariantId != null && (item.quantity ?? 0) > 0)
            CheckoutLine(variantId: item.productVariantId!, quantity: item.quantity!),
      ];
      return [
        // Mua lại: mở màn thanh toán với đúng các món cũ; giá, khuyến mãi, tồn kho được báo giá lại từ BE.
        if ((order.isCompleted || order.isCancelled) && reorder.isNotEmpty)
          AppButton(
            label: 'Mua lại',
            icon: Icons.replay_rounded,
            expand: true,
            onPressed: () => context.router.push(CheckoutRoute(lines: reorder)),
          ),
        // Thêm lại vào giỏ: gộp với món khác trước khi đặt; BE báo món hết hàng / ngừng bán.
        if ((order.isCompleted || order.isCancelled) && reorder.isNotEmpty && order.id != null)
          AppButton.secondary(
            label: 'Thêm lại vào giỏ',
            icon: Icons.add_shopping_cart_rounded,
            expand: true,
            onPressed: () => addOrderToCart(context, order.id!),
          ),
        if (order.canRequestReturn(DateTime.now()) && order.id != null)
          AppButton.secondary(
            label: 'Yêu cầu trả hàng',
            icon: Icons.assignment_return_outlined,
            expand: true,
            onPressed: () => context.router.push(ReturnFormRoute(order: order)),
          ),
        if (order.isCompleted)
          AppButton.text(
            label: 'Xem các yêu cầu trả hàng',
            icon: Icons.history_rounded,
            onPressed: () => context.router.push(const ReturnsRoute()),
          ),
        if (order.canPayOnline && order.id != null)
          AppButton(
            label: CheckoutStrings.payAgain,
            icon: Icons.account_balance_rounded,
            expand: true,
            onPressed: () => _payAgain(order),
          ),
        if (can('HOAN_THANH', order.isShipping))
          AppButton(
            label: 'Đã nhận được hàng',
            icon: Icons.inventory_2_outlined,
            expand: true,
            onPressed: () => _run(
              () => cubit.setStatus('HOAN_THANH'),
              success: 'Cảm ơn bạn! Đơn hàng đã hoàn thành',
              confirmTitle: 'Bạn đã nhận được hàng?',
              confirmMessage: order.isOnlinePayment
                  ? 'Đơn sẽ được hoàn thành. Hãy kiểm tra hàng trước khi xác nhận.'
                  : 'Đơn sẽ được hoàn thành và ghi nhận bạn đã trả tiền cho người giao hàng.',
            ),
          ),
        if (can('DA_HUY', order.isNew))
          AppButton(
            label: 'Huỷ đơn',
            variant: AppButtonVariant.dangerOutline,
            expand: true,
            onPressed: () => _cancel(customer: true),
          ),
      ];
    }
    if (order.isCancelled) return const [];
    return [
      if (can('DA_XAC_NHAN', order.isNew))
        AppButton(
          label: 'Xác nhận đơn',
          icon: Icons.check_rounded,
          expand: true,
          onPressed: () => _run(() => cubit.setStatus('DA_XAC_NHAN'), success: 'Đã xác nhận đơn hàng'),
        ),
      if (can('DANG_GIAO', order.isConfirmed && order.shippingAddress != null))
        AppButton(
          label: 'Giao cho đơn vị vận chuyển',
          icon: Icons.local_shipping_outlined,
          expand: true,
          onPressed: _ship,
        ),
      if (can('HOAN_THANH', order.isConfirmed || order.isShipping))
        AppButton(
          label: order.isShipping ? 'Đã giao xong' : 'Hoàn thành đơn',
          icon: Icons.task_alt_rounded,
          expand: true,
          variant: order.isShipping ? AppButtonVariant.primary : AppButtonVariant.secondary,
          onPressed: () => _run(() => cubit.setStatus('HOAN_THANH'), success: 'Đã hoàn thành đơn hàng'),
        ),
      if (!order.isPaid && !order.isCompleted)
        AppButton.secondary(
          label: 'Ghi nhận đã thanh toán',
          icon: Icons.payments_outlined,
          expand: true,
          onPressed: () => _run(
            () => cubit.setPayment('DA_THANH_TOAN'),
            success: 'Đã ghi nhận thanh toán',
            confirmTitle: 'Xác nhận đã thu tiền?',
            confirmMessage: 'Đơn đã thanh toán sẽ không thể huỷ.',
          ),
        ),
      if (can('DA_HUY', !order.isCompleted && !order.isPaid))
        AppButton(
          label: order.isShipping ? 'Giao không thành, huỷ đơn' : 'Huỷ đơn',
          variant: AppButtonVariant.dangerOutline,
          expand: true,
          onPressed: () => _cancel(customer: false),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<OrderDetailCubit>();
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        // Navigator.pop đóng thẳng màn; maybePop sẽ hỏi lại PopScope (canPop: false) → gọi lại chính hàm này mãi (treo app).
        if (!didPop) Navigator.of(context).pop(_changed);
      },
      child: BlocBuilder<OrderDetailCubit, LoadState<OrderResponse>>(
        builder: (context, state) {
          final order = state.data;
          final canDelete = order != null && _role.canDelete;
          return AppPage(
            title: order?.code ?? 'Đơn hàng',
            actions: [
              if (canDelete)
                IconButton(
                  tooltip: AppStrings.delete,
                  onPressed: _delete,
                  icon: const Icon(Icons.delete_outline_rounded),
                ),
            ],
            body: LoadStateView<OrderResponse>(
              state: state,
              onRetry: cubit.load,
              builder: (context, order) {
                final actions = _actions(order);
                final date = DateTime.tryParse(order.orderDate ?? '');
                final storeSide = _role.isStoreRole || _role.isAdmin;
                return RefreshIndicator(
                  onRefresh: cubit.load,
                  child: ListView(
                    padding: AppSpacing.page,
                    children: [
                      Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: [OrderStatusBadge(order), PaymentBadge(order)],
                      ),
                      if (order.isCancelled && order.cancelReason != null) ...[
                        const Gap(AppSpacing.sm),
                        NoticeBanner(
                          text: 'Lý do huỷ: ${order.cancelReason}',
                          icon: Icons.cancel_outlined,
                          tone: StatusTone.danger,
                        ),
                      ],
                      if (_role.isCustomer && order.isShipping) ...[
                        const Gap(AppSpacing.sm),
                        const NoticeBanner(
                          text: 'Đơn đang trên đường giao. Nhận được hàng rồi thì bấm "Đã nhận được hàng" ở cuối trang.',
                          icon: Icons.local_shipping_outlined,
                        ),
                      ],
                      // Vận chuyển: có mã thì ai cũng thấy; đang giao thì cửa hàng nhập / sửa được.
                      if (order.hasTracking || (order.isShipping && storeSide && !_role.isAdmin)) ...[
                        const Gap(AppSpacing.sm),
                        TrackingCard(
                          carrier: order.shippingCarrier,
                          code: order.trackingCode,
                          onEdit: order.isShipping && _role.isStoreRole ? () => _editTracking(order) : null,
                        ),
                      ],
                      // Ghi chú nội bộ: chỉ phía cửa hàng (ADMIN chỉ xem nếu có).
                      if (storeSide && order.id != null && (!_role.isAdmin || order.internalNote != null)) ...[
                        const Gap(AppSpacing.sm),
                        InternalNoteCard(order: order, onEdit: _role.isStoreRole ? () => _editNote(order) : null),
                      ],
                      const Gap(AppSpacing.md),
                      AppCard(
                        child: Column(
                          children: [
                            InfoRow(label: 'Mã đơn', value: order.code, icon: Icons.tag_rounded),
                            InfoRow(
                              label: 'Thời gian',
                              value: date == null ? null : Fmt.dateTime(date),
                              icon: Icons.schedule_rounded,
                            ),
                            InfoRow(label: 'Cửa hàng', value: order.storeName, icon: Icons.storefront_outlined),
                            if (order.paymentMethod != null)
                              InfoRow(
                                label: CheckoutStrings.paymentMethod,
                                value: order.isOnlinePayment ? CheckoutStrings.vnpay : CheckoutStrings.cod,
                                icon: Icons.account_balance_wallet_outlined,
                              ),
                            if (storeSide) ...[
                              InfoRow(
                                label: 'Khách hàng',
                                value: (order.customerName ?? '').isEmpty ? 'Khách lẻ' : order.customerName,
                                icon: Icons.person_outline_rounded,
                              ),
                              InfoRow(label: 'Điện thoại', value: order.customerPhone, icon: Icons.phone_outlined),
                              InfoRow(label: 'Lập bởi', value: order.handledByName, icon: Icons.badge_outlined),
                            ],
                          ],
                        ),
                      ),
                      if (order.timeline.isNotEmpty) ...[
                        const Gap(AppSpacing.md),
                        AppCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Hành trình đơn hàng', style: AppTextStyles.subtitle),
                              const Gap(AppSpacing.sm),
                              OrderTimelineView(entries: order.timeline, customerView: _role.isCustomer),
                            ],
                          ),
                        ),
                      ],
                      if (order.receiverName != null || order.shippingAddress != null) ...[
                        const Gap(AppSpacing.md),
                        AppCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(CheckoutStrings.shippingTo, style: AppTextStyles.subtitle),
                              const Gap(AppSpacing.xxs),
                              InfoRow(
                                label: CheckoutStrings.receiverName,
                                value: order.receiverName,
                                icon: Icons.person_outline_rounded,
                              ),
                              InfoRow(
                                label: CheckoutStrings.receiverPhone,
                                value: order.receiverPhone,
                                icon: Icons.phone_outlined,
                              ),
                              InfoRow(label: 'Địa chỉ', value: order.shippingAddress, icon: Icons.place_outlined),
                              if (order.note != null)
                                InfoRow(label: 'Ghi chú', value: order.note, icon: Icons.edit_note_rounded),
                            ],
                          ),
                        ),
                      ],
                      const Gap(AppSpacing.md),
                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Sản phẩm', style: AppTextStyles.subtitle),
                            const Gap(AppSpacing.xs),
                            for (final item in order.items)
                              _ItemRow(
                                item: item,
                                // Khách đã nhận hàng: đánh giá từng sản phẩm ngay trong đơn.
                                canReview: _role.isCustomer && order.isCompleted && item.productId != null,
                              ),
                            const Divider(height: 24),
                            if (order.hasDiscount || order.shippingFee != null)
                              _MoneyRow(label: CheckoutStrings.subtotalOriginal, value: Fmt.money(order.totalAmount)),
                            // Xu được tính chung vào khoản giảm của đơn: tách ra một dòng riêng cho rõ.
                            if ((order.discountAmount ?? 0) - (order.coinsUsed ?? 0) > 0)
                              _MoneyRow(
                                label: order.couponCode != null
                                    ? 'Giảm giá (mã ${order.couponCode})'
                                    : 'Giảm giá',
                                value: '-${Fmt.money((order.discountAmount ?? 0) - (order.coinsUsed ?? 0))}',
                                color: AppColors.success,
                              ),
                            if ((order.coinsUsed ?? 0) > 0)
                              _MoneyRow(
                                label: 'Dùng ${Fmt.number(order.coinsUsed)} xu',
                                value: '-${Fmt.money(order.coinsUsed)}',
                                color: AppColors.success,
                              ),
                            if (order.shippingFee != null)
                              _MoneyRow(
                                label: CheckoutStrings.shippingFee,
                                value: order.shippingFee! > 0
                                    ? Fmt.money(order.shippingFee)
                                    : CheckoutStrings.freeShipping,
                                color: order.shippingFee! > 0 ? null : AppColors.success,
                              ),
                            if (order.hasDiscount || order.shippingFee != null) const Gap(AppSpacing.xxs),
                            Row(
                              children: [
                                Expanded(child: Text(CheckoutStrings.total, style: AppTextStyles.bodyMedium)),
                                Text(Fmt.money(order.finalAmount), style: AppTextStyles.money),
                              ],
                            ),
                            if ((order.coinsEarned ?? 0) > 0 || (order.coinsReward ?? 0) > 0) ...[
                              const Gap(AppSpacing.xxs),
                              Align(
                                alignment: Alignment.centerRight,
                                child: Text(
                                  (order.coinsEarned ?? 0) > 0
                                      ? 'Đã nhận +${Fmt.number(order.coinsEarned)} xu'
                                      : 'Nhận +${Fmt.number(order.coinsReward)} xu khi hoàn thành',
                                  style: AppTextStyles.caption.colored(AppColors.warning),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (actions.isNotEmpty) ...[
                        const Gap(AppSpacing.lg),
                        for (final action in actions) ...[action, const Gap(AppSpacing.xs)],
                      ],
                    ],
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _ItemRow extends StatelessWidget {
  const _ItemRow({required this.item, this.canReview = false});

  final OrderItemResponse item;
  final bool canReview;

  Future<void> _review(BuildContext context) async {
    final repository = getIt<ReviewRepository>();
    final productId = item.productId!;
    // Đã đánh giá thì mở sẵn đánh giá cũ để sửa.
    final eligibility = await runAction(() => repository.eligibility(productId));
    if (!context.mounted) return;
    final draft = await ReviewFormSheet.show(
      context,
      productName: item.productName,
      existing: eligibility.value?.mine,
      rewardCoins: eligibility.value?.rewardCoins ?? 0,
    );
    if (draft == null || !context.mounted) return;
    final result = await AppAction.run(context, () => runAction(() => draft.submitTo(repository, productId)));
    if (result.isSuccess && context.mounted) {
      AppToast.success(context, ReviewFormSheet.thanks(result.value!, edited: eligibility.value?.mine != null));
    }
  }

  @override
  Widget build(BuildContext context) {
    final image = AppConfig.resolveImageUrl(item.pathImage);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: AppRadius.smAll,
            child: Container(
              width: 48,
              height: 48,
              color: AppColors.surfaceSunk,
              child: image == null
                  ? const Icon(Icons.image_not_supported_outlined, size: 20, color: AppColors.inkTertiary)
                  : Image.network(
                      image,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          const Icon(Icons.broken_image_outlined, size: 20, color: AppColors.inkTertiary),
                    ),
            ),
          ),
          const Gap(AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.productName ?? '-',
                  style: AppTextStyles.bodyMedium,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (item.options != null) Text(item.options!, style: AppTextStyles.caption),
                Wrap(
                  spacing: AppSpacing.xxs,
                  children: [
                    Text('${Fmt.money(item.unitPrice)} × ${item.quantity ?? 0}', style: AppTextStyles.caption),
                    if (item.hasDiscount)
                      Text(
                        Fmt.money(item.originalUnitPrice),
                        style: AppTextStyles.caption.copyWith(decoration: TextDecoration.lineThrough),
                      ),
                  ],
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(Fmt.money(item.lineTotal), style: AppTextStyles.bodyStrong),
              if (canReview)
                AppButton.text(label: 'Đánh giá', icon: Icons.star_outline_rounded, onPressed: () => _review(context)),
            ],
          ),
        ],
      ),
    );
  }
}

class _MoneyRow extends StatelessWidget {
  const _MoneyRow({required this.label, required this.value, this.color});

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(child: Text(label, style: AppTextStyles.bodySmall)),
          Text(value, style: color == null ? AppTextStyles.bodyMedium : AppTextStyles.bodyMedium.colored(color!)),
        ],
      ),
    );
  }
}
