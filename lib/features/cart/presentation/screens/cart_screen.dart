import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/color/color.dart';
import '../../../../core/component/component.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/di/injector.dart';
import '../../../../core/navigation/app_router.dart';
import '../../../../core/style/style.dart';
import '../../../../core/text/text.dart';
import '../../../../core/utils/formatters.dart';
import '../../../checkout/domain/entities/checkout.dart';
import '../../data/models/cart_item_response.dart';
import '../../data/models/cart_response.dart';
import '../cubit/cart_cubit.dart';

/// Giỏ hàng mở như một trang riêng (chạm thông báo "Nhắc giỏ hàng"): tự tạo [CartCubit] và tải giỏ.
@RoutePage()
class CartPageScreen extends StatelessWidget {
  const CartPageScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocProvider(create: (_) => getIt<CartCubit>()..load(), child: const CartScreen(standalone: true));
}

/// Giỏ hàng: giá luôn là giá hiện tại (BE tính lại theo khuyến mãi), báo món hết hàng / vượt tồn kho / ngừng bán, đặt
/// hàng chuyển sang màn Đặt hàng (chọn địa chỉ, mã giảm giá, cách trả tiền).
class CartScreen extends StatelessWidget {
  const CartScreen({super.key, this.standalone = false});

  /// Mở như một trang riêng (có nút quay lại) thay vì tab Giỏ hàng.
  final bool standalone;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CartCubit, CartState>(
      listenWhen: (previous, current) =>
          current.actionTick != previous.actionTick && current.actionError != null,
      listener: (context, state) => AppToast.error(context, state.actionError!),
      builder: (context, state) {
        final cubit = context.read<CartCubit>();
        final cart = state.cart;
        return AppPage(
          title: CheckoutStrings.cartTitle,
          automaticallyImplyLeading: standalone,
          bottomBar: cart == null || cart.isEmpty ? null : _CheckoutBar(cart: cart, busy: state.busy),
          body: _body(context, state, cubit),
        );
      },
    );
  }

  Widget _body(BuildContext context, CartState state, CartCubit cubit) {
    final cart = state.cart;
    if (cart == null) {
      if (state.status == CartStatus.failure) {
        return AppFailureView(
          message: state.errorMessage ?? ErrorStrings.unknown,
          kind: state.errorKind,
          onRetry: cubit.load,
        );
      }
      if (state.status == CartStatus.initial) {
        // Tab giỏ hàng chưa được mở lần nào: tải khi màn xuất hiện.
        WidgetsBinding.instance.addPostFrameCallback((_) => cubit.load());
      }
      return const AppLoadingView();
    }
    if (cart.isEmpty) {
      return RefreshIndicator(
        onRefresh: cubit.load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            Gap(AppSpacing.xxl),
            AppEmptyView(
              icon: Icons.shopping_bag_outlined,
              title: CheckoutStrings.cartEmpty,
              message: CheckoutStrings.cartEmptyHint,
            ),
          ],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: cubit.load,
      child: ListView(
        padding: AppSpacing.page,
        children: [
          if (cart.storeName != null)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: Row(
                children: [
                  const Icon(Icons.storefront_outlined, size: 18, color: AppColors.inkSecondary),
                  const Gap(AppSpacing.xxs),
                  Text(CheckoutStrings.fromStore(cart.storeName!), style: AppTextStyles.bodyStrong),
                ],
              ),
            ),
          if (cart.hasProblems) ...[
            const NoticeBanner(
              tone: StatusTone.warning,
              icon: Icons.warning_amber_rounded,
              text: CheckoutStrings.cartProblems,
            ),
            const Gap(AppSpacing.sm),
          ],
          for (final item in cart.items) ...[
            _CartItemTile(item: item, busy: state.busy),
            const Gap(AppSpacing.sm),
          ],
        ],
      ),
    );
  }
}

class _CartItemTile extends StatelessWidget {
  const _CartItemTile({required this.item, required this.busy});

  final CartItemResponse item;
  final bool busy;

  Future<void> _remove(BuildContext context) async {
    final ok = await AppDialogs.confirm(
      context,
      title: CheckoutStrings.removeItem,
      message: item.productName ?? '',
      confirmLabel: AppStrings.delete,
      destructive: true,
      icon: Icons.delete_outline_rounded,
    );
    if (ok && context.mounted && item.id != null) {
      await context.read<CartCubit>().deleteItem(item.id!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CartCubit>();
    final quantity = item.quantity ?? 0;
    final image = AppConfig.resolveImageUrl(item.imageUrl);
    final options = [item.color, item.size].where((p) => p != null && p.trim().isNotEmpty).join(' / ');
    final stock = item.availableStock;
    final canIncrease = !busy && !item.unavailable && (stock == null || quantity < stock);
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.sm),
      borderColor: item.orderable ? null : AppColors.warning,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: AppRadius.smAll,
            child: Container(
              width: 76,
              height: 76,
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
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        item.productName ?? '-',
                        style: AppTextStyles.bodyStrong,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    InkWell(
                      onTap: busy ? null : () => _remove(context),
                      borderRadius: AppRadius.smAll,
                      child: const Padding(
                        padding: EdgeInsets.all(4),
                        child: Icon(Icons.close_rounded, size: 18, color: AppColors.inkTertiary),
                      ),
                    ),
                  ],
                ),
                if (options.isNotEmpty) Text(options, style: AppTextStyles.caption),
                const Gap(AppSpacing.xxs),
                PriceText(
                  price: item.unitPrice,
                  originalPrice: item.originalUnitPrice,
                  size: PriceSize.small,
                ),
                if (item.unavailable)
                  const Padding(
                    padding: EdgeInsets.only(top: 4),
                    child: StockTag(label: CheckoutStrings.unavailable),
                  )
                else if (item.soldOut || item.exceedsStock)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: StockTag(label: CheckoutStrings.onlyLeft(stock ?? 0)),
                  )
                else if (stock != null && stock <= 5)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: StockTag(label: CheckoutStrings.onlyLeft(stock), danger: false),
                  ),
                const Gap(AppSpacing.xs),
                Row(
                  children: [
                    _QuantityStepper(
                      value: quantity,
                      onDecrease: busy || item.id == null
                          ? null
                          : () => quantity <= 1
                              ? _remove(context)
                              : cubit.updateItemQuantity(item.id!, quantity - 1),
                      onIncrease: canIncrease && item.id != null
                          ? () => cubit.updateItemQuantity(item.id!, quantity + 1)
                          : null,
                    ),
                    const Spacer(),
                    Text(Fmt.money(item.lineTotal), style: AppTextStyles.bodyStrong),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuantityStepper extends StatelessWidget {
  const _QuantityStepper({required this.value, this.onDecrease, this.onIncrease});

  final int value;
  final VoidCallback? onDecrease;
  final VoidCallback? onIncrease;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.line),
        borderRadius: AppRadius.smAll,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _button(Icons.remove_rounded, onDecrease),
          SizedBox(
            width: 32,
            child: Text('$value', textAlign: TextAlign.center, style: AppTextStyles.bodyStrong),
          ),
          _button(Icons.add_rounded, onIncrease),
        ],
      ),
    );
  }

  Widget _button(IconData icon, VoidCallback? onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.smAll,
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Icon(icon, size: 18, color: onTap == null ? AppColors.inkTertiary : AppColors.ink),
      ),
    );
  }
}

class _CheckoutBar extends StatelessWidget {
  const _CheckoutBar({required this.cart, required this.busy});

  final CartResponse cart;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final lines = cart.items
        .where((item) => item.productVariantId != null && (item.quantity ?? 0) > 0)
        .map((item) => CheckoutLine(variantId: item.productVariantId!, quantity: item.quantity!))
        .toList();
    final enabled = !busy && !cart.hasProblems && lines.isNotEmpty;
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
                  Text(Fmt.money(cart.totalAmount), style: AppTextStyles.money.colored(AppColors.primary)),
                ],
              ),
            ),
            AppButton(
              label: CheckoutStrings.checkoutAll,
              icon: Icons.shopping_cart_checkout_rounded,
              onPressed: enabled
                  ? () => context.router.push(CheckoutRoute(lines: lines, fromCart: true))
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
