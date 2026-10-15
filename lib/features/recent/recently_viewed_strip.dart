import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/component/component.dart';
import '../../core/di/injector.dart';
import '../../core/style/style.dart';
import '../home/data/models/product_response.dart';
import '../home/presentation/widgets/product_mini_card.dart';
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
                  itemBuilder: (context, index) => ProductMiniCard(product: products[index]),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
