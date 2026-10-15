import 'package:flutter/material.dart';

import '../../../../core/color/status_colors.dart';
import '../../../../core/component/status_badge.dart';
import '../../../../core/enums/app_enums.dart';

/// Nhãn trạng thái duyệt hồ sơ cửa hàng.
class ApprovalBadge extends StatelessWidget {
  const ApprovalBadge(this.status, {super.key});

  final ApprovalStatus status;

  @override
  Widget build(BuildContext context) {
    final (tone, icon) = switch (status) {
      ApprovalStatus.pending => (StatusTone.warning, Icons.hourglass_top_rounded),
      ApprovalStatus.approved => (StatusTone.success, Icons.verified_rounded),
      ApprovalStatus.rejected => (StatusTone.danger, Icons.block_rounded),
    };
    return StatusBadge(label: status.label, tone: tone, icon: icon);
  }
}
