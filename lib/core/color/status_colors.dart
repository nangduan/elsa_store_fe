import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Sắc thái trạng thái — tách khỏi màu thương hiệu để một trạng thái luôn
/// mang cùng một màu ở mọi màn.
enum StatusTone { neutral, brand, info, success, warning, danger, transit }

class ToneColors {
  const ToneColors(this.foreground, this.background);

  final Color foreground;
  final Color background;
}

extension StatusToneColors on StatusTone {
  ToneColors get colors => switch (this) {
        StatusTone.neutral =>
          const ToneColors(AppColors.inkSecondary, AppColors.surfaceSunk),
        StatusTone.brand =>
          const ToneColors(AppColors.primary, AppColors.primarySoft),
        StatusTone.info => const ToneColors(AppColors.info, AppColors.infoSoft),
        StatusTone.success =>
          const ToneColors(AppColors.success, AppColors.successSoft),
        StatusTone.warning =>
          const ToneColors(AppColors.warning, AppColors.warningSoft),
        StatusTone.danger =>
          const ToneColors(AppColors.danger, AppColors.dangerSoft),
        StatusTone.transit =>
          const ToneColors(AppColors.transit, AppColors.transitSoft),
      };
}
