import 'package:flutter/material.dart';

import '../../../../core/color/app_colors.dart';
import '../../../../core/color/status_colors.dart';
import '../../../../core/component/component.dart';
import '../../../../core/style/style.dart';
import '../../../../core/utils/formatters.dart';
import '../../data/models/order_timeline_entry.dart';
import 'order_widgets.dart';

/// "Hành trình đơn hàng": các mốc trạng thái, mới nhất ở trên.
class OrderTimelineView extends StatelessWidget {
  const OrderTimelineView({super.key, required this.entries, required this.customerView});

  /// Cũ nhất trước (đúng thứ tự BE trả).
  final List<OrderTimelineEntry> entries;

  /// Khách đang xem: việc khách làm ghi "Bạn", việc cửa hàng làm ghi "Cửa hàng".
  final bool customerView;

  static String label(OrderTimelineEntry entry) => switch (entry.status) {
        'CHUA_XAC_NHAN' => 'Đặt hàng',
        'DA_XAC_NHAN' => 'Cửa hàng xác nhận đơn',
        'DANG_GIAO' => 'Đã giao cho đơn vị vận chuyển',
        'HOAN_THANH' => entry.byCustomer ? 'Khách đã nhận hàng' : 'Hoàn thành',
        'DA_HUY' => 'Đơn bị huỷ',
        _ => orderStatusStyle(entry.status).$1,
      };

  String? _actor(OrderTimelineEntry entry) {
    if (entry.byCustomer) return customerView ? 'Bạn' : (entry.byName ?? 'Khách hàng');
    if (entry.byStore) return entry.byName ?? 'Cửa hàng';
    if (entry.bySystem) return 'Tự động';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final rows = entries.reversed.toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < rows.length; i++)
          _Step(
            entry: rows[i],
            title: label(rows[i]),
            actor: _actor(rows[i]),
            latest: i == 0,
            last: i == rows.length - 1,
          ),
      ],
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.entry, required this.title, this.actor, required this.latest, required this.last});

  final OrderTimelineEntry entry;
  final String title;
  final String? actor;
  final bool latest;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final tone = orderStatusStyle(entry.status).$2;
    final color = latest ? tone.colors.foreground : AppColors.inkTertiary;
    final meta = [
      if (entry.at != null) Fmt.dateTime(entry.at!),
      if (actor != null) actor!,
    ].join(' · ');
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 20,
            child: Column(
              children: [
                const Gap(4),
                Container(
                  width: latest ? 12 : 10,
                  height: latest ? 12 : 10,
                  decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                ),
                if (!last) Expanded(child: Container(width: 2, color: AppColors.surfaceSunk)),
              ],
            ),
          ),
          const Gap(AppSpacing.xs),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: last ? 0 : AppSpacing.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: latest ? AppTextStyles.bodyStrong : AppTextStyles.bodyMedium.colored(AppColors.inkSecondary),
                  ),
                  if (meta.isNotEmpty) Text(meta, style: AppTextStyles.caption),
                  if (entry.note != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        entry.status == 'DA_HUY' ? 'Lý do: ${entry.note}' : entry.note!,
                        style: AppTextStyles.bodySmall,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
