import 'package:flutter/material.dart';

import '../../../../core/color/app_colors.dart';
import '../../../../core/component/component.dart';
import '../../../../core/di/injector.dart';
import '../../../../core/style/style.dart';
import '../../../ai/domain/entities/ai.dart';
import '../../../ai/domain/usecases/ai_usecases.dart';

/// "Khách nói gì" ở trang sản phẩm: AI tóm tắt các đánh giá thành vài câu, ưu điểm và điểm cần lưu ý. Tự tải; chưa có bản
/// tóm tắt (ít đánh giá, máy chủ chưa bật AI) hay lỗi mạng thì không hiện gì — đây là phần phụ, không chặn trang.
class ReviewDigestCard extends StatefulWidget {
  const ReviewDigestCard({super.key, required this.productId, this.load});

  final int productId;

  /// Thay cách tải (test); mặc định gọi `GetReviewDigest`.
  final Future<ReviewDigest?> Function(int productId)? load;

  @override
  State<ReviewDigestCard> createState() => _ReviewDigestCardState();
}

class _ReviewDigestCardState extends State<ReviewDigestCard> {
  ReviewDigest? _digest;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    try {
      final load = widget.load ?? getIt<GetReviewDigest>().call;
      final digest = await load(widget.productId);
      if (mounted) setState(() => _digest = digest);
    } catch (_) {
      // Phần phụ: lỗi thì thôi không hiện.
    }
  }

  @override
  Widget build(BuildContext context) {
    final digest = _digest;
    if (digest == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.auto_awesome_rounded, size: 18, color: AppColors.primary),
                const Gap(AppSpacing.xs),
                Expanded(child: Text('Khách nói gì', style: AppTextStyles.bodyStrong)),
              ],
            ),
            Text(
              'Tóm tắt bằng AI từ ${digest.basedOn} đánh giá'
              '${digest.upToDate ? '' : ' — chưa tính các đánh giá mới nhất'}',
              style: AppTextStyles.caption,
            ),
            const Gap(AppSpacing.xs),
            Text(digest.summary, style: AppTextStyles.bodySmall),
            for (final p in digest.pros) _Point(icon: Icons.thumb_up_alt_outlined, color: AppColors.success, text: p),
            for (final c in digest.cons) _Point(icon: Icons.info_outline_rounded, color: AppColors.warning, text: c),
          ],
        ),
      ),
    );
  }
}

class _Point extends StatelessWidget {
  const _Point({required this.icon, required this.color, required this.text});

  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xxs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(padding: const EdgeInsets.only(top: 2), child: Icon(icon, size: 15, color: color)),
          const Gap(AppSpacing.xs),
          Expanded(child: Text(text, style: AppTextStyles.bodySmall)),
        ],
      ),
    );
  }
}
