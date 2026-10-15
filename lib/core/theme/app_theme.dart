import 'package:flutter/material.dart';

import '../color/app_colors.dart';

/// Theme sáng của app (Material 3), dựng từ [AppColors].
abstract final class AppTheme {
  static ThemeData get light => ThemeData(
        useMaterial3: true,
        colorSchemeSeed: AppColors.themeSeed,
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(centerTitle: true),
      );
}
