import 'package:flutter/material.dart';

import '../../../../core/color/app_colors.dart';
import '../../../../core/component/component.dart';
import '../../../../core/style/style.dart';
import '../../domain/entities/report.dart';

/// Giờ vàng: bản đồ nhiệt 7 thứ × 24 giờ (ô càng đậm càng nhiều đơn) kèm câu tóm tắt giờ / thứ đông khách nhất.
class SalesHeatmap extends StatelessWidget {
  const SalesHeatmap({super.key, required this.data});

  final SalesByTime data;

  static const _labelWidth = 26.0;
  static const _cellHeight = 16.0;

  String _hourRange(int hour) => '${hour.toString().padLeft(2, '0')}:00–${((hour + 1) % 24).toString().padLeft(2, '0')}:00';

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) return Text('Chưa có đơn nào trong kỳ.', style: AppTextStyles.bodySmall);
    var max = 1;
    for (final c in data.cells) {
      if (c.orders > max) max = c.orders;
    }
    final peak = data.peak;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (peak != null)
          Text(
            'Đông khách nhất: ${SalesByTime.weekdayNames[peak.dayOfWeek - 1]}, ${_hourRange(peak.hour)} (${peak.orders} đơn)',
            style: AppTextStyles.bodyMedium,
          ),
        if (data.peakHour != null && data.peakWeekday != null)
          Text(
            'Trong ngày đông nhất lúc ${_hourRange(data.peakHour!)}; trong tuần đông nhất vào '
            '${SalesByTime.weekdayNames[data.peakWeekday! - 1].toLowerCase()}.',
            style: AppTextStyles.bodySmall,
          ),
        const Gap(AppSpacing.sm),
        Semantics(
          label: 'Bản đồ nhiệt số đơn theo thứ và giờ',
          child: LayoutBuilder(
            builder: (context, constraints) {
              final cell = (constraints.maxWidth - _labelWidth) / 24;
              return Column(
                children: [
                  for (var day = 1; day <= 7; day++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 2),
                      child: Row(
                        children: [
                          SizedBox(
                            width: _labelWidth,
                            child: Text(SalesByTime.weekdayLabels[day - 1], style: AppTextStyles.caption),
                          ),
                          for (var hour = 0; hour < 24; hour++)
                            Container(
                              width: cell - 1,
                              height: _cellHeight,
                              margin: const EdgeInsets.only(right: 1),
                              decoration: BoxDecoration(
                                color: _color(data.ordersAt(day, hour), max),
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                        ],
                      ),
                    ),
                  Row(
                    children: [
                      const SizedBox(width: _labelWidth),
                      for (final h in const [0, 6, 12, 18])
                        SizedBox(width: cell * 6, child: Text('${h}h', style: AppTextStyles.caption)),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
        const Gap(AppSpacing.xs),
        Row(
          children: [
            Text('Ít', style: AppTextStyles.caption),
            const Gap(AppSpacing.xxs),
            for (final level in const [0.15, 0.4, 0.7, 1.0])
              Container(
                width: 14,
                height: 10,
                margin: const EdgeInsets.only(right: 2),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: level),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            const Gap(AppSpacing.xxs),
            Text('Nhiều đơn', style: AppTextStyles.caption),
          ],
        ),
      ],
    );
  }

  static Color _color(int orders, int max) =>
      orders == 0 ? AppColors.surfaceSunk : AppColors.primary.withValues(alpha: 0.15 + 0.85 * orders / max);
}
