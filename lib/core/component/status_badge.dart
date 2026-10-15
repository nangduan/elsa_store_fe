import 'package:flutter/material.dart';

import '../color/status_colors.dart';
import '../style/app_dimens.dart';
import '../style/app_text_styles.dart';

/// Nhãn trạng thái dạng viên thuốc: cùng một trạng thái luôn cùng một màu ở mọi màn.
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    this.tone = StatusTone.neutral,
    this.icon,
  });

  final String label;
  final StatusTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = tone.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: colors.foreground),
            const SizedBox(width: 4),
          ],
          // Chỗ hẹp (thẻ đơn, chữ to) thì cắt bớt thay vì tràn ra ngoài.
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.chip.copyWith(color: colors.foreground),
            ),
          ),
        ],
      ),
    );
  }
}

/// Một dòng "nhãn — giá trị" trong khối thông tin chi tiết.
class InfoRow extends StatelessWidget {
  const InfoRow({super.key, required this.label, required this.value, this.icon});

  final String label;
  final String? value;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final text = (value ?? '').trim();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18, color: AppTextStyles.caption.color),
            const SizedBox(width: AppSpacing.xs),
          ],
          SizedBox(width: 108, child: Text(label, style: AppTextStyles.caption)),
          Expanded(
            child: Text(text.isEmpty ? '—' : text, style: AppTextStyles.bodyMedium),
          ),
        ],
      ),
    );
  }
}
