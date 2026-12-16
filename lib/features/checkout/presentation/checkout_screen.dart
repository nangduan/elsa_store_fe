import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/bloc/load_state.dart';
import '../../../core/color/color.dart';
import '../../../core/component/component.dart';
import '../../../core/config/app_config.dart';
import '../../../core/di/injector.dart';
import '../../../core/navigation/app_router.dart';
import '../../../core/style/style.dart';
import '../../../core/text/text.dart';
import '../../../core/utils/formatters.dart';
import '../../notification/services/notification_events.dart';
import '../domain/entities/checkout.dart';
import '../domain/usecases/checkout_usecases.dart';
import 'address/address_book_screen.dart';
import 'checkout_cubit.dart';
import 'coupon_text.dart';
import 'payment/vnpay_flow.dart';

/// Đặt hàng: địa chỉ giao, sản phẩm (giá do BE tính theo khuyến mãi), mã giảm giá, ghi chú, cách trả tiền. Đặt xong:
/// COD → màn kết quả; VNPay → trang thanh toán rồi màn kết quả (đọc kết quả từ BE).
@RoutePage()
class CheckoutScreen extends StatelessWidget {
  const CheckoutScreen({super.key, required this.lines, this.fromCart = false});

  final List<CheckoutLine> lines;

  /// Đặt từ giỏ: các món đã đặt được bỏ khỏi giỏ.
  final bool fromCart;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<CheckoutCubit>().init(lines, fromCart: fromCart)..load(),
      child: const _CheckoutView(),
    );
  }
}

class _CheckoutView extends StatefulWidget {
  const _CheckoutView();

  @override
  State<_CheckoutView> createState() => _CheckoutViewState();
}

class _CheckoutViewState extends State<_CheckoutView> {
  final _note = TextEditingController();
  final _coupon = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    _coupon.dispose();
    super.dispose();
  }

  CheckoutCubit get _cubit => context.read<CheckoutCubit>();

  Future<void> _chooseAddress(ShippingAddress? current) async {
    final picked = await context.router.push<ShippingAddress>(
      AddressBookRoute(selecting: true, selectedId: current?.id),
    );
    if (!mounted) return;
    // Sổ địa chỉ có thể vừa được sửa: tải lại và giữ địa chỉ vừa chọn.
    await _cubit.loadAddresses(preferId: picked?.id ?? current?.id);
  }

  Future<void> _addAddress() async {
    final saved = await context.router.push<ShippingAddress>(AddressFormRoute());
    if (saved != null && mounted) await _cubit.loadAddresses(preferId: saved.id);
  }

  Future<void> _applyCoupon([String? code]) async {
    final value = (code ?? _coupon.text).trim();
    if (value.isEmpty) return;
    FocusScope.of(context).unfocus();
    final ok = await _cubit.applyCoupon(value);
    if (ok && mounted) {
      _coupon.clear();
      AppToast.success(context, CheckoutStrings.couponApplied(_cubit.state.couponCode ?? value));
    }
  }

  Future<void> _pickCoupon(int storeId) async {
    final result = await AppAction.run(
      context,
      () => runAction(() => getIt<GetCoupons>()(storeId)),
      blocking: false,
    );
    final coupons = result.value;
    if (coupons == null || !mounted) return;
    final quote = _cubit.state.quote.data;
    // Mã dùng được lên trước; mã chưa dùng được vẫn hiện kèm lý do để khách biết cần mua thêm gì.
    final reasons = {for (final c in coupons) c.code: quote == null ? null : c.blockReason(quote)};
    final sorted = [...coupons]..sort((a, b) => (reasons[a.code] == null ? 0 : 1) - (reasons[b.code] == null ? 0 : 1));
    final picked = await AppDialogs.sheet<String>(
      context,
      title: CheckoutStrings.chooseCoupon,
      builder: (sheetContext) => coupons.isEmpty
          ? Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
              child: Text(CheckoutStrings.noCoupons, style: AppTextStyles.bodySmall),
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final coupon in sorted)
                  _CouponTile(
                    coupon: coupon,
                    blockedReason: reasons[coupon.code],
                    onTap: () => Navigator.of(sheetContext).pop(coupon.code),
                  ),
              ],
            ),
    );
    if (picked != null && mounted) await _applyCoupon(picked);
  }

  Future<void> _place() async {
    final cubit = _cubit;
    final method = cubit.state.method;
    final result = await AppAction.run(context, () => cubit.place(note: _note.text));
    final order = result.value;
    if (order == null) {
      // Thường là tồn kho / khuyến mãi vừa đổi: báo giá lại để khách thấy số mới.
      if (mounted) await cubit.refreshQuote();
      return;
    }
    getIt<NotificationEvents>().notifyChanged();
    PaymentResult? payment;
    if (method == PaymentMethod.vnpay && order.id != null && mounted) {
      payment = await VnPayFlow.pay(context, order.id!);
    }
    if (!mounted) return;
    await context.router.replace(OrderResultRoute(order: order, payment: payment));
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CheckoutCubit, CheckoutState>(
      builder: (context, state) {
        final quote = state.quote.data;
        return AppPage(
          title: CheckoutStrings.checkoutTitle,
          bottomBar: quote == null ? null : _PlaceBar(state: state, onPlace: _place),
          body: LoadStateView<Quote>(
            state: state.quote,
            onRetry: _cubit.refreshQuote,
            builder: (context, quote) => ListView(
              padding: AppSpacing.page,
              children: [
                _Section(
                  title: CheckoutStrings.shippingTo,
                  child: !state.addressesLoaded
                      ? const Padding(
                          padding: EdgeInsets.all(AppSpacing.md),
                          child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
                        )
                      : state.address == null
                          ? AppCard(
                              child: Row(
                                children: [
                                  const Icon(Icons.location_off_outlined, color: AppColors.inkTertiary),
                                  const Gap(AppSpacing.sm),
                                  const Expanded(child: Text(CheckoutStrings.noAddress)),
                                  AppButton.tonal(
                                    label: CheckoutStrings.addAddress,
                                    size: AppButtonSize.small,
                                    onPressed: _addAddress,
                                  ),
                                ],
                              ),
                            )
                          : AddressTile(
                              address: state.address!,
                              onTap: () => _chooseAddress(state.address),
                              onMore: () => _chooseAddress(state.address),
                            ),
                ),
                _Section(
                  title: CheckoutStrings.fromStore(quote.storeName),
                  child: AppCard(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
                    child: Column(
                      children: [
                        for (var i = 0; i < quote.lines.length; i++) ...[
                          if (i > 0) const Divider(height: 1),
                          _QuoteLineRow(line: quote.lines[i]),
                        ],
                      ],
                    ),
                  ),
                ),
                if (quote.stockProblem)
                  const Padding(
                    padding: EdgeInsets.only(bottom: AppSpacing.md),
                    child: NoticeBanner(
                      tone: StatusTone.danger,
                      icon: Icons.inventory_2_outlined,
                      text: CheckoutStrings.stockProblem,
                    ),
                  ),
                _Section(
                  title: CheckoutStrings.coupon,
                  trailing: TextButton(
                    onPressed: () => _pickCoupon(quote.storeId),
                    child: const Text(CheckoutStrings.chooseCoupon),
                  ),
                  child: state.couponCode != null
                      ? AppCard(
                          child: Row(
                            children: [
                              const Icon(Icons.local_offer_outlined, color: AppColors.primary),
                              const Gap(AppSpacing.sm),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(state.couponCode!, style: AppTextStyles.bodyStrong),
                                    Text('-${Fmt.money(quote.orderDiscount)}', style: AppTextStyles.bodySmall),
                                  ],
                                ),
                              ),
                              AppButton.text(
                                label: CheckoutStrings.remove,
                                onPressed: state.applyingCoupon ? null : _cubit.removeCoupon,
                              ),
                            ],
                          ),
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: AppTextField(
                                    label: CheckoutStrings.couponHint,
                                    controller: _coupon,
                                    textInputAction: TextInputAction.done,
                                    prefixIcon: Icons.confirmation_number_outlined,
                                    onSubmitted: (_) => _applyCoupon(),
                                  ),
                                ),
                                const Gap(AppSpacing.xs),
                                Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: AppButton.tonal(
                                    label: CheckoutStrings.apply,
                                    loading: state.applyingCoupon,
                                    onPressed: state.applyingCoupon ? null : () => _applyCoupon(),
                                  ),
                                ),
                              ],
                            ),
                            if (quote.orderPromotionName != null && quote.orderDiscount > 0) ...[
                              const Gap(AppSpacing.xxs),
                              Text(
                                '${quote.orderPromotionName}: -${Fmt.money(quote.orderDiscount)}',
                                style: AppTextStyles.bodySmall.colored(AppColors.success),
                              ),
                            ],
                            if (state.couponError != null) ...[
                              const Gap(AppSpacing.xxs),
                              Text(state.couponError!, style: AppTextStyles.bodySmall.colored(AppColors.danger)),
                            ],
                          ],
                        ),
                ),
                _Section(
                  title: CheckoutStrings.note,
                  child: AppTextField(
                    label: CheckoutStrings.noteHint,
                    controller: _note,
                    maxLines: 2,
                    maxLength: 255,
                    prefixIcon: Icons.edit_note_rounded,
                  ),
                ),
                _Section(
                  title: CheckoutStrings.paymentMethod,
                  child: Column(
                    children: [
                      _MethodTile(
                        method: PaymentMethod.cod,
                        selected: state.method == PaymentMethod.cod,
                        icon: Icons.local_shipping_outlined,
                        title: CheckoutStrings.cod,
                        subtitle: CheckoutStrings.codHint,
                      ),
                      const Gap(AppSpacing.xs),
                      _MethodTile(
                        method: PaymentMethod.vnpay,
                        selected: state.method == PaymentMethod.vnpay,
                        icon: Icons.account_balance_rounded,
                        title: CheckoutStrings.vnpay,
                        subtitle: CheckoutStrings.vnpayHint,
                      ),
                      const Gap(AppSpacing.xs),
                      _MethodTile(
                        method: PaymentMethod.mockCard,
                        selected: state.method == PaymentMethod.mockCard,
                        icon: Icons.credit_card_rounded,
                        title: CheckoutStrings.mockCard,
                        subtitle: CheckoutStrings.mockCardHint,
                      ),
                    ],
                  ),
                ),
                if (quote.coinBalance > 0)
                  _CoinsTile(
                    quote: quote,
                    value: state.useCoins,
                    onChanged: quote.coinsUsable > 0 ? _cubit.setUseCoins : null,
                  ),
                _Summary(quote: quote),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child, this.trailing});

  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: AppTextStyles.subtitle)),
              if (trailing != null) trailing!,
            ],
          ),
          const Gap(AppSpacing.xs),
          child,
        ],
      ),
    );
  }
}

class _QuoteLineRow extends StatelessWidget {
  const _QuoteLineRow({required this.line});

  final QuoteLine line;

  @override
  Widget build(BuildContext context) {
    final image = AppConfig.resolveImageUrl(line.imageUrl);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: AppRadius.smAll,
            child: Container(
              width: 56,
              height: 56,
              color: AppColors.surfaceSunk,
              child: image == null
                  ? const Icon(Icons.image_outlined, color: AppColors.inkTertiary)
                  : Image.network(
                      image,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          const Icon(Icons.broken_image_outlined, color: AppColors.inkTertiary),
                    ),
            ),
          ),
          const Gap(AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(line.productName, style: AppTextStyles.bodyMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
                if (line.options != null) Text(line.options!, style: AppTextStyles.caption),
                const Gap(2),
                Row(
                  children: [
                    Expanded(
                      child: PriceText(
                        price: line.unitPrice,
                        originalPrice: line.originalUnitPrice,
                        size: PriceSize.small,
                      ),
                    ),
                    Text('× ${line.quantity}', style: AppTextStyles.bodySmall),
                  ],
                ),
                if (line.insufficientStock)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: StockTag(label: CheckoutStrings.onlyLeft(line.availableStock ?? 0)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CouponTile extends StatelessWidget {
  const _CouponTile({required this.coupon, required this.onTap, this.blockedReason});

  final Coupon coupon;
  final VoidCallback onTap;

  /// Chưa dùng được cho đơn này: làm mờ, không chọn được, ghi lý do.
  final String? blockedReason;

  @override
  Widget build(BuildContext context) {
    final value = coupon.valueLabel;
    final conditions = coupon.conditionsLabel;
    final blocked = blockedReason != null;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Opacity(
        opacity: blocked ? 0.55 : 1,
        child: AppCard(
          onTap: blocked ? null : onTap,
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(color: AppColors.primarySoft, borderRadius: AppRadius.smAll),
                child: Text(value, style: AppTextStyles.bodyStrong.colored(AppColors.primary)),
              ),
              const Gap(AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(coupon.code, style: AppTextStyles.bodyStrong),
                    Text(coupon.name, style: AppTextStyles.bodySmall),
                    if (conditions.isNotEmpty) Text(conditions, style: AppTextStyles.caption),
                    if (blocked) Text(blockedReason!, style: AppTextStyles.caption.colored(AppColors.danger)),
                  ],
                ),
              ),
              if (!blocked) const Icon(Icons.chevron_right_rounded, color: AppColors.inkTertiary),
            ],
          ),
        ),
      ),
    );
  }
}

class _MethodTile extends StatelessWidget {
  const _MethodTile({
    required this.method,
    required this.selected,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final PaymentMethod method;
  final bool selected;
  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: () => context.read<CheckoutCubit>().selectMethod(method),
      borderColor: selected ? AppColors.primary : null,
      child: Row(
        children: [
          Icon(icon, color: selected ? AppColors.primary : AppColors.inkSecondary),
          const Gap(AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.bodyStrong),
                Text(subtitle, style: AppTextStyles.caption),
              ],
            ),
          ),
          Icon(
            selected ? Icons.radio_button_checked_rounded : Icons.radio_button_unchecked_rounded,
            color: selected ? AppColors.primary : AppColors.inkTertiary,
          ),
        ],
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.quote});

  final Quote quote;

  @override
  Widget build(BuildContext context) {
    Widget row(String label, String value, {TextStyle? style}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(
            children: [
              Expanded(child: Text(label, style: AppTextStyles.bodySmall)),
              Text(value, style: style ?? AppTextStyles.bodyMedium),
            ],
          ),
        );
    return AppCard(
      child: Column(
        children: [
          row(CheckoutStrings.subtotalOriginal, Fmt.money(quote.originalSubtotal)),
          if (quote.productDiscount > 0)
            row(
              CheckoutStrings.productDiscount,
              '-${Fmt.money(quote.productDiscount)}',
              style: AppTextStyles.bodyMedium.colored(AppColors.success),
            ),
          if (quote.orderDiscount > 0)
            row(
              quote.couponCode != null ? '${CheckoutStrings.coupon} ${quote.couponCode}' : CheckoutStrings.orderDiscount,
              '-${Fmt.money(quote.orderDiscount)}',
              style: AppTextStyles.bodyMedium.colored(AppColors.success),
            ),
          if (quote.coinsUsed > 0)
            row(
              'Dùng ${Fmt.number(quote.coinsUsed)} xu',
              '-${Fmt.money(quote.coinsUsed)}',
              style: AppTextStyles.bodyMedium.colored(AppColors.success),
            ),
          row(
            CheckoutStrings.shippingFee,
            quote.shippingFee > 0 ? Fmt.money(quote.shippingFee) : CheckoutStrings.freeShipping,
            style: quote.shippingFee > 0 ? null : AppTextStyles.bodyMedium.colored(AppColors.success),
          ),
          if (quote.amountToFreeShipping != null) ...[
            const Gap(AppSpacing.xxs),
            NoticeBanner(
              text: CheckoutStrings.moreForFreeShipping(Fmt.money(quote.amountToFreeShipping)),
              icon: Icons.local_shipping_outlined,
            ),
          ],
          const Divider(height: 20),
          row(
            CheckoutStrings.total,
            Fmt.money(quote.total),
            style: AppTextStyles.money.colored(AppColors.primary),
          ),
          if (quote.coinsReward > 0) ...[
            const Gap(AppSpacing.xxs),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                'Nhận +${Fmt.number(quote.coinsReward)} xu khi đơn hoàn thành',
                style: AppTextStyles.caption.colored(AppColors.warning),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Bật dùng xu thưởng: ghi số xu dùng được, hoặc vì sao đơn này chưa dùng được.
class _CoinsTile extends StatelessWidget {
  const _CoinsTile({required this.quote, required this.value, required this.onChanged});

  final Quote quote;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final usable = quote.coinsUsable;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: AppCard(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xxs),
        child: SwitchListTile(
          contentPadding: EdgeInsets.zero,
          secondary: const Icon(Icons.monetization_on_outlined, color: AppColors.warning),
          title: Text('Dùng xu (có ${Fmt.number(quote.coinBalance)} xu)'),
          subtitle: Text(
            usable > 0
                ? 'Giảm ${Fmt.money(usable)} — dùng tối đa một nửa tiền hàng'
                : 'Đơn này chưa dùng được xu',
          ),
          value: value && usable > 0,
          onChanged: onChanged,
        ),
      ),
    );
  }
}

class _PlaceBar extends StatelessWidget {
  const _PlaceBar({required this.state, required this.onPlace});

  final CheckoutState state;
  final VoidCallback onPlace;

  @override
  Widget build(BuildContext context) {
    final quote = state.quote.data!;
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.sm),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.lineSoft)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(CheckoutStrings.total, style: AppTextStyles.caption),
                  Text(Fmt.money(quote.total), style: AppTextStyles.money.colored(AppColors.primary)),
                  if (quote.totalDiscount > 0)
                    Text('Tiết kiệm ${Fmt.money(quote.totalDiscount)}', style: AppTextStyles.caption.colored(AppColors.success)),
                ],
              ),
            ),
            AppButton(
              label: CheckoutStrings.placeOrder,
              icon: Icons.check_circle_outline_rounded,
              onPressed: state.canPlace ? onPlace : null,
            ),
          ],
        ),
      ),
    );
  }
}
