import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/bloc/load_state.dart';
import '../../../../core/color/app_colors.dart';
import '../../../../core/component/component.dart';
import '../../../../core/di/injector.dart';
import '../../../../core/style/style.dart';
import '../../data/highlights_data.dart';
import '../../../recent/recently_viewed.dart';
import '../../data/models/product_response.dart';
import 'product_mini_card.dart';

@injectable
class HomeHighlightsCubit extends LoadCubit<HomeHighlights> {
  HomeHighlightsCubit(this._repository);

  final HomeHighlightsRepository _repository;

  @override
  Future<void> load() => guard(() => _repository.highlights());
}

/// "Gợi ý cho bạn": dựa trên "Đã xem gần đây" trên máy (và thả tim / đã mua phía BE khi đăng nhập).
@injectable
class ForYouCubit extends LoadCubit<List<ProductResponse>> {
  ForYouCubit(this._repository, this._recent);

  final HomeHighlightsRepository _repository;
  final RecentlyViewedCubit _recent;

  @override
  Future<void> load() => guard(
        () => _repository.forYou([for (final p in _recent.state) if (p.id != null) p.id!]),
      );
}

/// Dải "Gợi ý cho bạn"; xem thêm sản phẩm (đổi "Đã xem gần đây") thì tự tải lại; không có gợi ý thì ẩn.
class ForYouStrip extends StatelessWidget {
  const ForYouStrip({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ForYouCubit>()..load(),
      child: BlocListener<RecentlyViewedCubit, List<ProductResponse>>(
        bloc: getIt<RecentlyViewedCubit>(),
        listener: (context, _) => context.read<ForYouCubit>().load(),
        child: BlocBuilder<ForYouCubit, LoadState<List<ProductResponse>>>(
          builder: (context, state) {
            final products = state.data ?? const <ProductResponse>[];
            if (products.isEmpty) return const SizedBox.shrink();
            return _Strip(title: 'Gợi ý cho bạn', icon: Icons.auto_awesome_rounded, products: products);
          },
        ),
      ),
    );
  }
}

/// "Đang giảm giá" và "Bán chạy" ở trang chủ; dải nào trống (hoặc tải lỗi) thì ẩn, không chặn phần còn lại.
class HomeHighlightsSection extends StatelessWidget {
  const HomeHighlightsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeHighlightsCubit, LoadState<HomeHighlights>>(
      builder: (context, state) {
        final data = state.data;
        if (data == null) return const SizedBox.shrink();
        final maxDiscount = data.maxDiscount;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (data.onSale.isNotEmpty)
              _Strip(
                title: 'Đang giảm giá',
                icon: Icons.local_fire_department_rounded,
                badge: maxDiscount == null ? null : 'Giảm đến $maxDiscount%',
                products: data.onSale,
              ),
            if (data.bestSellers.isNotEmpty)
              _Strip(title: 'Bán chạy', icon: Icons.trending_up_rounded, products: data.bestSellers),
          ],
        );
      },
    );
  }
}

class _Strip extends StatelessWidget {
  const _Strip({required this.title, required this.icon, required this.products, this.badge});

  final String title;
  final IconData icon;
  final String? badge;
  final List<ProductResponse> products;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: AppColors.primary),
              const Gap(AppSpacing.xxs),
              Flexible(
                child: Text(title, style: AppTextStyles.subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
              if (badge != null) ...[
                const Gap(AppSpacing.xs),
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(color: AppColors.dangerSoft, borderRadius: AppRadius.smAll),
                    child: Text(
                      badge!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.captionStrong.colored(AppColors.danger),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const Gap(AppSpacing.xs),
          SizedBox(
            height: 252,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: products.length,
              separatorBuilder: (_, __) => const Gap(AppSpacing.sm),
              itemBuilder: (context, index) => ProductMiniCard(product: products[index], width: 120),
            ),
          ),
        ],
      ),
    );
  }
}
