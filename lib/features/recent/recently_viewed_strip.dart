import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/component/component.dart';
import '../../core/di/injector.dart';
import '../../core/navigation/app_router.dart';
import '../../core/style/style.dart';
import '../home/data/models/product_response.dart';
import 'recently_viewed.dart';

/// Dải "Đã xem gần đây" ở trang chủ; ẩn khi chưa xem sản phẩm nào.
class RecentlyViewedStrip extends StatelessWidget {
  const RecentlyViewedStrip({super.key, this.padding = EdgeInsets.zero});

  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RecentlyViewedCubit, List<ProductResponse>>(
      bloc: getIt<RecentlyViewedCubit>(),
      builder: (context, products) {
        if (products.isEmpty) return const SizedBox.shrink();
        return Padding(
          padding: padding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: Text('Đã xem gần đây', style: AppTextStyles.subtitle)),
                  AppButton.text(
                    label: 'Xoá',
                    onPressed: () async {
                      final ok = await AppDialogs.confirm(
                        context,
                        title: 'Xoá lịch sử xem?',
                        message: 'Danh sách sản phẩm đã xem trên máy này sẽ bị xoá.',
                      );
                      if (ok) await getIt<RecentlyViewedCubit>().clear();
                    },
                  ),
                ],
              ),
              const Gap(AppSpacing.xs),
              SizedBox(
                height: 252,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: products.length,
                  separatorBuilder: (_, __) => const Gap(AppSpacing.sm),
                  itemBuilder: (context, index) => _RecentCard(product: products[index]),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _RecentCard extends StatelessWidget {
  const _RecentCard({required this.product});

  final ProductResponse product;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.router.push(ProductDetailFullRoute(product: product)),
      child: SizedBox(
        width: 112,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            NetworkThumb(path: product.imageUrl, size: 112),
            const Gap(AppSpacing.xxs),
            Text(product.name ?? '-', maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTextStyles.bodySmall),
            PriceText(
              price: product.effectivePrice,
              originalPrice: product.hasDiscount ? product.basePrice : null,
              size: PriceSize.small,
              axis: Axis.vertical,
            ),
          ],
        ),
      ),
    );
  }
}
