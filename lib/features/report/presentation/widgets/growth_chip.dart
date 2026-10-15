import 'package:flutter/material.dart';

import '../../../../core/color/app_colors.dart';
import '../../../../core/style/style.dart';
import '../../../../core/utils/formatters.dart';

/// Mức tăng / giảm so với kỳ trước: "▲ 12,5% so với hôm qua". Kỳ trước bằng 0 thì ghi số kỳ trước thay vì phần trăm.
class GrowthChip extends StatelessWidget {
  const GrowthChip({super.key, required this.percent, required this.against, this.previous, this.money = true});

  /// Phần trăm thay đổi; `null` = không so được (kỳ trước bằng 0).
  final double? percent;

  /// Kỳ đem ra so: "hôm qua", "kỳ trước"…
  final String against;

  /// Số liệu kỳ trước — hiện khi không tính được phần trăm.
  final double? previous;

  /// [previous] là tiền (không thì là số đếm).
  final bool money;

  @override
  Widget build(BuildContext context) {
    final value = percent;
    if (value == null) {
      final before = previous ?? 0;
      return Text(
        '$against: ${money ? Fmt.money(before) : Fmt.number(before)}',
        style: AppTextStyles.caption,
        maxLines: 2,
      );
    }
    final up = value > 0;
    final flat = value.abs() < 0.05;
    final color = flat ? AppColors.inkSecondary : (up ? AppColors.success : AppColors.danger);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          flat ? Icons.trending_flat_rounded : (up ? Icons.trending_up_rounded : Icons.trending_down_rounded),
          size: 16,
          color: color,
        ),
        const SizedBox(width: 2),
        Flexible(
          child: Text(
            '${Fmt.percent(value.abs())} so với $against',
            style: AppTextStyles.caption.colored(color),
            maxLines: 2,
          ),
        ),
      ],
    );
  }
}
