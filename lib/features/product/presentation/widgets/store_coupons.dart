import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/bloc/load_state.dart';
import '../../../../core/color/app_colors.dart';
import '../../../../core/component/component.dart';
import '../../../../core/di/injector.dart';
import '../../../../core/style/style.dart';
import '../../../checkout/domain/entities/checkout.dart';
import '../../../checkout/domain/usecases/checkout_usecases.dart';
import '../../../checkout/presentation/coupon_text.dart';

/// Mã giảm giá đang chạy của cửa hàng; có [productId] thì chỉ giữ mã dùng được cho sản phẩm đó.
@injectable
class StoreCouponsCubit extends LoadCubit<List<Coupon>> {
  StoreCouponsCubit(this._coupons);

  final GetCoupons _coupons;
  late int _storeId;
  int? _productId;

  StoreCouponsCubit init({required int storeId, int? productId}) {
    _storeId = storeId;
    _productId = productId;
    return this;
  }

  @override
  Future<void> load() =>
      guard(() async => (await _coupons(_storeId)).where((c) => _productId == null || c.appliesTo(_productId!)).toList());
}

/// Dải mã giảm giá (trang sản phẩm, trang cửa hàng); chạm một mã để sao chép rồi dán ở bước thanh toán. Ẩn khi không
/// có / lỗi.
class StoreCoupons extends StatelessWidget {
  const StoreCoupons({super.key, required this.storeId, this.productId});

  final int storeId;

  /// Trang sản phẩm: chỉ hiện mã dùng được cho sản phẩm này; trang cửa hàng để trống.
  final int? productId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<StoreCouponsCubit>().init(storeId: storeId, productId: productId)..load(),
      child: BlocBuilder<StoreCouponsCubit, LoadState<List<Coupon>>>(
        builder: (context, state) {
          final coupons = state.data ?? const <Coupon>[];
          if (coupons.isEmpty) return const SizedBox.shrink();
          return Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Mã giảm giá của cửa hàng', style: AppTextStyles.captionStrong),
                const Gap(AppSpacing.xxs),
                SizedBox(
                  height: 60,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: coupons.length,
                    separatorBuilder: (_, __) => const Gap(AppSpacing.xs),
                    itemBuilder: (context, index) => _CouponChip(coupon: coupons[index]),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _CouponChip extends StatelessWidget {
  const _CouponChip({required this.coupon});

  final Coupon coupon;

  Future<void> _copy(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: coupon.code));
    if (context.mounted) AppToast.success(context, 'Đã sao chép mã ${coupon.code} — nhập ở bước thanh toán');
  }

  @override
  Widget build(BuildContext context) {
    final conditions = coupon.conditionsLabel;
    return Tooltip(
      message: 'Sao chép mã ${coupon.code}',
      child: InkWell(
        borderRadius: AppRadius.smAll,
        onTap: () => _copy(context),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 220),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xxs),
          decoration: BoxDecoration(
            color: AppColors.primarySoft,
            borderRadius: AppRadius.smAll,
            border: Border.all(color: AppColors.primaryLight),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${coupon.valueLabel} · ${coupon.code}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodyStrong.colored(AppColors.primary),
                    ),
                    if (conditions.isNotEmpty)
                      Text(conditions, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.caption),
                  ],
                ),
              ),
              const Gap(AppSpacing.xs),
              const Icon(Icons.copy_rounded, size: 16, color: AppColors.primary),
            ],
          ),
        ),
      ),
    );
  }
}
