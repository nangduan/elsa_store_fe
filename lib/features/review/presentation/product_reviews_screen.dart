import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/bloc/paged_cubit.dart';
import '../../../core/component/component.dart';
import '../../../core/di/injector.dart';
import '../../../core/style/style.dart';
import '../domain/review.dart';
import 'review_cubits.dart';
import 'widgets/review_tile.dart';

/// Mọi đánh giá của một sản phẩm, lọc theo số sao.
@RoutePage()
class ProductReviewsScreen extends StatelessWidget {
  const ProductReviewsScreen({super.key, required this.productId, this.productName});

  final int productId;
  final String? productName;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ReviewListCubit>().init(productId)..load(),
      child: Builder(
        builder: (context) {
          final cubit = context.read<ReviewListCubit>();
          return AppPage(
            title: 'Đánh giá',
            subtitle: productName,
            body: Column(
              children: [
                BlocBuilder<ReviewListCubit, PagedState<Review>>(
                  buildWhen: (a, b) => a.status != b.status,
                  builder: (context, _) => SizedBox(
                    height: 52,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                      children: [
                        for (final stars in <int?>[null, 5, 4, 3, 2, 1])
                          Padding(
                            padding: const EdgeInsets.only(right: AppSpacing.xs),
                            child: ChoiceChip(
                              label: Text(stars == null ? 'Tất cả' : '$stars sao'),
                              selected: cubit.rating == stars,
                              onSelected: (_) => cubit.filter(stars),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: BlocBuilder<ReviewListCubit, PagedState<Review>>(
                    builder: (context, state) => PagedListView<Review>(
                      state: state,
                      onRefresh: cubit.load,
                      onLoadMore: cubit.loadMore,
                      empty: const AppEmptyView(title: 'Chưa có đánh giá phù hợp', showButton: false),
                      itemBuilder: (context, review) => AppCard(child: ReviewTile(review: review)),
                    ),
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
