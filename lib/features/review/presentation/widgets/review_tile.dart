import 'package:flutter/material.dart';

import '../../../../core/color/app_colors.dart';
import '../../../../core/component/component.dart';
import '../../../../core/style/style.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/review.dart';
import 'stars.dart';

/// Một đánh giá: người viết (đã che tên), số sao, phân loại đã mua, nội dung, câu trả lời của cửa hàng.
class ReviewTile extends StatelessWidget {
  const ReviewTile({super.key, required this.review, this.showProduct = false, this.trailing, this.onHelpful});

  final Review review;

  /// Bấm / bỏ "Hữu ích"; null = chỉ hiện số lượt (đánh giá của chính mình, phía cửa hàng).
  final VoidCallback? onHelpful;

  /// Màn của cửa hàng: hiện tên sản phẩm được đánh giá.
  final bool showProduct;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final r = review;
    final meta = [
      if (r.createdAt != null) Fmt.date(r.createdAt),
      if ((r.variantLabel ?? '').isNotEmpty) 'Phân loại: ${r.variantLabel}',
      if (r.edited) 'đã sửa',
    ].join(' · ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showProduct && r.productName != null) ...[
          Row(
            children: [
              NetworkThumb(path: r.productImageUrl, size: 32),
              const Gap(AppSpacing.xs),
              Expanded(child: Text(r.productName!, style: AppTextStyles.bodyStrong, maxLines: 1, overflow: TextOverflow.ellipsis)),
            ],
          ),
          const Gap(AppSpacing.xs),
        ],
        Row(
          children: [
            AppAvatar(name: r.authorName ?? '?', size: 30, imageUrl: r.authorAvatarUrl),
            const Gap(AppSpacing.xs),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(r.mine ? 'Bạn' : (r.authorName ?? 'Khách hàng'), style: AppTextStyles.bodyMedium),
                  StarRow(rating: r.rating.toDouble(), size: 14),
                ],
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
        if (meta.isNotEmpty) ...[
          const Gap(2),
          Text(meta, style: AppTextStyles.caption),
        ],
        if ((r.comment ?? '').isNotEmpty) ...[
          const Gap(AppSpacing.xxs),
          Text(r.comment!, style: AppTextStyles.body),
        ],
        if (r.images.isNotEmpty) ...[
          const Gap(AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (var i = 0; i < r.images.length; i++)
                Semantics(
                  button: true,
                  label: 'Ảnh đánh giá ${i + 1}',
                  child: InkWell(
                    borderRadius: AppRadius.smAll,
                    onTap: () => ImageViewer.show(context, r.images, initial: i),
                    child: NetworkThumb(path: r.images[i], size: 64),
                  ),
                ),
            ],
          ),
        ],
        if (onHelpful != null || r.helpfulCount > 0)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: onHelpful,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                minimumSize: const Size(0, 32),
                foregroundColor: r.votedHelpful ? AppColors.primary : AppColors.inkSecondary,
              ),
              icon: Icon(r.votedHelpful ? Icons.thumb_up_alt_rounded : Icons.thumb_up_alt_outlined, size: 16),
              label: Text(r.helpfulCount > 0 ? 'Hữu ích (${r.helpfulCount})' : 'Hữu ích'),
            ),
          ),
        if (r.replied) ...[
          const Gap(AppSpacing.xs),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(color: AppColors.surfaceSunk, borderRadius: AppRadius.smAll),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Phản hồi của cửa hàng', style: AppTextStyles.caption.colored(AppColors.primary)),
                const Gap(2),
                Text(r.storeReply!, style: AppTextStyles.bodySmall),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
