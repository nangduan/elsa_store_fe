import 'package:flutter/material.dart';

import '../../../../core/bloc/load_state.dart';
import '../../../../core/color/app_colors.dart';
import '../../../../core/color/status_colors.dart';
import '../../../../core/component/component.dart';
import '../../../../core/di/injector.dart';
import '../../../../core/network/app_exception.dart';
import '../../../../core/style/style.dart';
import '../../../ai/domain/entities/ai.dart';
import '../../../ai/domain/usecases/ai_usecases.dart';

/// "Nhận xét kỳ này": nhờ trợ lý đọc số liệu của kỳ đang chọn rồi tóm tắt, nêu điểm nổi bật và việc nên làm. Máy chủ chưa
/// bật AI thì vẫn có nhận xét tự động theo số liệu (kèm lời báo). Đổi kỳ thì thẻ về trạng thái ban đầu (đặt `key` theo kỳ).
class ReportInsightCard extends StatefulWidget {
  const ReportInsightCard({super.key, required this.from, required this.to, this.storeId});

  final DateTime from;
  final DateTime to;
  final int? storeId;

  @override
  State<ReportInsightCard> createState() => _ReportInsightCardState();
}

class _ReportInsightCardState extends State<ReportInsightCard> {
  LoadState<ReportInsight> _state = const LoadState();

  Future<void> _generate() async {
    setState(() => _state = _state.toLoading());
    try {
      final insight = await getIt<GetReportInsights>()(from: widget.from, to: widget.to, storeId: widget.storeId);
      if (mounted) setState(() => _state = _state.toSuccess(insight));
    } catch (error) {
      if (mounted) setState(() => _state = _state.toError(error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final insight = _state.data;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_awesome_rounded, color: AppColors.primary),
              const Gap(AppSpacing.xs),
              Expanded(child: Text('Nhận xét kỳ này', style: AppTextStyles.subtitle)),
              if (insight != null && !_state.isLoading)
                StatusBadge(
                  label: insight.ai ? 'AI' : 'Tự động',
                  tone: insight.ai ? StatusTone.brand : StatusTone.neutral,
                ),
            ],
          ),
          const Gap(AppSpacing.xs),
          if (_state.isLoading)
            const Row(
              children: [
                SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
                Gap(AppSpacing.sm),
                Expanded(child: Text('Đang đọc số liệu của kỳ…')),
              ],
            )
          else if (insight != null)
            _InsightBody(insight: insight, onRefresh: _generate)
          else ...[
            if (_state.isFailure) ...[
              AppInlineError(message: _state.error ?? AppException.from(Object()).message, onRetry: _generate),
            ] else ...[
              Text(
                'Tóm tắt số liệu của kỳ đang chọn, điểm nổi bật và việc nên làm tiếp theo.',
                style: AppTextStyles.bodySmall,
              ),
              const Gap(AppSpacing.sm),
              Align(
                alignment: Alignment.centerLeft,
                child: AppButton.tonal(
                  label: 'Nhận xét',
                  icon: Icons.auto_awesome_outlined,
                  size: AppButtonSize.small,
                  onPressed: _generate,
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _InsightBody extends StatelessWidget {
  const _InsightBody({required this.insight, required this.onRefresh});

  final ReportInsight insight;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (insight.notice != null) ...[
          Text(insight.notice!, style: AppTextStyles.caption),
          const Gap(AppSpacing.xs),
        ],
        Text(insight.summary, style: AppTextStyles.bodyMedium),
        if (insight.highlights.isNotEmpty) ...[
          const Gap(AppSpacing.sm),
          Text('Điểm nổi bật', style: AppTextStyles.captionStrong),
          for (final h in insight.highlights) _Line(icon: Icons.star_outline_rounded, text: h),
        ],
        if (insight.actions.isNotEmpty) ...[
          const Gap(AppSpacing.sm),
          Text('Nên làm', style: AppTextStyles.captionStrong),
          for (final a in insight.actions) _Line(icon: Icons.check_circle_outline_rounded, text: a, color: AppColors.success),
        ],
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: onRefresh,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('Nhận xét lại'),
          ),
        ),
      ],
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.icon, required this.text, this.color});

  final IconData icon;
  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xxs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(icon, size: 16, color: color ?? AppColors.primary),
          ),
          const Gap(AppSpacing.xs),
          Expanded(child: Text(text, style: AppTextStyles.bodySmall)),
        ],
      ),
    );
  }
}
