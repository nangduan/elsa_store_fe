import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/bloc/load_state.dart';
import '../../../core/color/app_colors.dart';
import '../../../core/component/component.dart';
import '../../../core/di/injector.dart';
import '../../../core/enums/app_enums.dart';
import '../../../core/navigation/app_router.dart';
import '../../../core/style/style.dart';
import '../../../core/text/text.dart';
import '../../auth/presentation/session/session_cubit.dart';
import '../domain/review.dart';
import 'review_cubits.dart';
import 'widgets/review_digest_card.dart';
import 'widgets/review_form_sheet.dart';
import 'widgets/review_tile.dart';
import 'widgets/stars.dart';

/// Hành động nút "Hữu ích" cho [review], hoặc null khi người xem không bấm được (đánh giá của mình, tài khoản cửa
/// hàng / ADMIN). Khách vãng lai bấm thì mở màn đăng nhập.
VoidCallback? helpfulAction(BuildContext context, Review review, Future<ActionResult<Review>> Function() toggle) {
  final session = getIt<SessionCubit>().session;
  if (review.mine || (session != null && session.role != Role.user)) return null;
  return () async {
    if (getIt<SessionCubit>().session == null) {
      await context.router.push(LoginRoute());
      return;
    }
    await AppAction.run(context, toggle, blocking: false);
  };
}

/// Phần "Đánh giá" ở trang sản phẩm: điểm trung bình, phân bố sao, 3 đánh giá mới nhất, nút viết / sửa đánh giá.
class ProductReviewsSection extends StatelessWidget {
  const ProductReviewsSection({super.key, required this.productId, this.productName});

  final int productId;
  final String? productName;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ProductReviewsCubit>().init(productId)..load(),
      child: _Section(productId: productId, productName: productName),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.productId, this.productName});

  final int productId;
  final String? productName;

  Future<void> _write(BuildContext context, Review? existing) async {
    final cubit = context.read<ProductReviewsCubit>();
    final draft = await ReviewFormSheet.show(
      context,
      productName: productName,
      existing: existing,
      rewardCoins: cubit.state.eligibility.rewardCoins,
    );
    if (draft == null || !context.mounted) return;
    final result = await AppAction.run(context, () => cubit.submit(draft));
    if (result.isSuccess && context.mounted) {
      AppToast.success(context, ReviewFormSheet.thanks(result.value!, edited: existing != null));
    }
  }

  Future<void> _delete(BuildContext context, Review review) async {
    final cubit = context.read<ProductReviewsCubit>();
    final ok = await AppDialogs.confirm(
      context,
      title: 'Xoá đánh giá?',
      message: 'Đánh giá của bạn sẽ bị xoá khỏi sản phẩm.',
      confirmLabel: AppStrings.delete,
      destructive: true,
    );
    if (ok && context.mounted) await AppAction.run(context, () => cubit.delete(review), successMessage: 'Đã xoá đánh giá');
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductReviewsCubit, ProductReviewsState>(
      builder: (context, state) {
        if (state.status == ViewStatus.initial || state.status == ViewStatus.loading && state.summary.count == 0) {
          return const Padding(padding: EdgeInsets.all(AppSpacing.lg), child: Center(child: CircularProgressIndicator(strokeWidth: 2)));
        }
        if (state.status == ViewStatus.failure) {
          return Padding(
            padding: AppSpacing.page,
            child: AppInlineError(
              message: state.error ?? ErrorStrings.unknown,
              onRetry: context.read<ProductReviewsCubit>().load,
            ),
          );
        }
        final summary = state.summary;
        final mine = state.eligibility.mine;
        return Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Divider(height: AppSpacing.xl),
              Row(
                children: [
                  Expanded(child: Text('Đánh giá (${summary.count})', style: AppTextStyles.subtitle)),
                  if (summary.count > 3)
                    AppButton.text(
                      label: 'Xem tất cả',
                      onPressed: () => context.router.push(ProductReviewsRoute(productId: productId, productName: productName)),
                    ),
                ],
              ),
              if (summary.count == 0)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                  child: Text('Chưa có đánh giá nào cho sản phẩm này.', style: AppTextStyles.bodySmall),
                )
              else ...[
                const Gap(AppSpacing.xs),
                _SummaryCard(summary: summary),
                if (summary.count >= 3) ReviewDigestCard(key: ValueKey(summary.count), productId: productId),
                if (summary.withImages > 0)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: () => context.router.push(
                        ProductReviewsRoute(productId: productId, productName: productName, onlyWithImages: true),
                      ),
                      icon: const Icon(Icons.photo_library_outlined, size: 18),
                      label: Text('Xem ${summary.withImages} đánh giá có ảnh'),
                    ),
                  ),
              ],
              const Gap(AppSpacing.sm),
              if (state.eligibility.canReview)
                AppButton.secondary(
                  label: mine == null ? 'Viết đánh giá' : 'Sửa đánh giá của bạn',
                  icon: Icons.rate_review_outlined,
                  expand: true,
                  onPressed: () => _write(context, mine),
                )
              else if (state.eligibility.block == ReviewBlock.notPurchased)
                Text('Bạn có thể đánh giá sau khi nhận được sản phẩm này.', style: AppTextStyles.caption),
              for (final review in state.latest) ...[
                const Divider(height: AppSpacing.lg),
                ReviewTile(
                  review: review,
                  onHelpful: helpfulAction(context, review, () => context.read<ProductReviewsCubit>().toggleHelpful(review)),
                  trailing: review.mine
                      ? IconButton(
                          tooltip: 'Xoá đánh giá',
                          icon: const Icon(Icons.delete_outline_rounded, color: AppColors.inkTertiary),
                          onPressed: () => _delete(context, review),
                        )
                      : null,
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.summary});

  final ReviewSummary summary;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        children: [
          Column(
            children: [
              Text(summary.average?.toStringAsFixed(1) ?? '—', style: AppTextStyles.headline),
              StarRow(rating: summary.average ?? 0),
              Text('${summary.count} đánh giá', style: AppTextStyles.caption),
            ],
          ),
          const Gap(AppSpacing.md),
          Expanded(
            child: Column(
              children: [
                for (var stars = 5; stars >= 1; stars--)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 1.5),
                    child: Row(
                      children: [
                        SizedBox(width: 14, child: Text('$stars', style: AppTextStyles.caption)),
                        const Icon(Icons.star_rounded, size: 12, color: Color(0xFFFFB400)),
                        const Gap(4),
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                            child: LinearProgressIndicator(
                              minHeight: 6,
                              value: summary.share(stars),
                              color: const Color(0xFFFFB400),
                              backgroundColor: AppColors.surfaceSunk,
                            ),
                          ),
                        ),
                        const Gap(6),
                        SizedBox(
                          width: 24,
                          child: Text('${summary.distribution[stars] ?? 0}', style: AppTextStyles.caption, textAlign: TextAlign.end),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
