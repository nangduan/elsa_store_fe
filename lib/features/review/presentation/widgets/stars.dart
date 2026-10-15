import 'package:flutter/material.dart';

import '../../../../core/color/app_colors.dart';
import '../../../../core/style/style.dart';

const Color _starColor = Color(0xFFFFB400);

/// Dãy 5 sao chỉ để xem; hỗ trợ nửa sao (4.5).
class StarRow extends StatelessWidget {
  const StarRow({super.key, required this.rating, this.size = 16});

  final double rating;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 5; i++)
          Icon(
            rating >= i
                ? Icons.star_rounded
                : rating >= i - 0.5
                    ? Icons.star_half_rounded
                    : Icons.star_outline_rounded,
            size: size,
            color: _starColor,
          ),
      ],
    );
  }
}

/// "★ 4.5 (12)" gọn cho thẻ sản phẩm; không hiện gì khi chưa có đánh giá.
class RatingBadge extends StatelessWidget {
  const RatingBadge({super.key, required this.average, required this.count});

  final double? average;
  final int count;

  @override
  Widget build(BuildContext context) {
    if (average == null || count == 0) return const SizedBox.shrink();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.star_rounded, size: 14, color: _starColor),
        const SizedBox(width: 2),
        Text(average!.toStringAsFixed(1), style: AppTextStyles.caption.colored(AppColors.ink)),
        Text(' ($count)', style: AppTextStyles.caption),
      ],
    );
  }
}

/// Chọn số sao (1–5) bằng cách chạm.
class StarPicker extends StatelessWidget {
  const StarPicker({super.key, required this.value, required this.onChanged, this.size = 40});

  final int value;
  final ValueChanged<int> onChanged;
  final double size;

  static const labels = {1: 'Rất tệ', 2: 'Chưa ổn', 3: 'Tạm được', 4: 'Hài lòng', 5: 'Tuyệt vời'};

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 1; i <= 5; i++)
              IconButton(
                tooltip: '$i sao',
                iconSize: size,
                padding: EdgeInsets.zero,
                visualDensity: VisualDensity.compact,
                onPressed: () => onChanged(i),
                icon: Icon(i <= value ? Icons.star_rounded : Icons.star_outline_rounded, color: _starColor),
              ),
          ],
        ),
        Text(value == 0 ? 'Chạm để chấm sao' : labels[value]!, style: AppTextStyles.bodyMedium),
      ],
    );
  }
}
