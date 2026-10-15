import 'package:flutter/material.dart';

/// Bảng màu duy nhất của app. Widget mới không tự đặt mã màu — lấy từ đây
/// (hoặc từ `Theme`, vốn cũng được dựng từ đây).
///
/// Tông chủ đạo: cam Elsa (`primary`) đi cùng xanh dương đậm (`accent`) như màn
/// chào và trang quản lý; nền và chữ trung tính.
abstract final class AppColors {
  // Thương hiệu
  static const primary = Color(0xFFE64A19);
  static const primaryDark = Color(0xFFBF360C);
  static const primaryLight = Color(0xFFFF8A65);
  static const primarySoft = Color(0xFFFFEDE7);
  static const accent = Color(0xFF1565C0);
  static const accentSoft = Color(0xFFE3EDF9);

  /// Màu gốc dựng `ColorScheme` của theme (giữ nguyên tông xanh dương trước đây).
  static const themeSeed = Colors.blue;

  // Nền, bề mặt, chữ
  static const ground = Color(0xFFF8F9FA);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceSunk = Color(0xFFF1F3F4);
  static const ink = Color(0xFF212121);
  static const inkSecondary = Color(0xFF616161);
  static const inkTertiary = Color(0xFF9E9E9E);
  static const line = Color(0xFFE0E0E0);
  static const lineSoft = Color(0xFFEEEEEE);
  static const onPrimary = Color(0xFFFFFFFF);
  static const scrim = Color(0x99212121);

  // Ngữ nghĩa
  static const success = Color(0xFF2E7D32);
  static const successSoft = Color(0xFFE3F3E4);
  static const warning = Color(0xFFB26A00);
  static const warningSoft = Color(0xFFFFF1D6);
  static const danger = Color(0xFFC62828);
  static const dangerSoft = Color(0xFFFBE4E2);
  static const info = Color(0xFF1565C0);
  static const infoSoft = Color(0xFFE3EDF9);

  /// Đang vận chuyển (đơn đang giao) — tách hẳn khỏi cam thương hiệu và đỏ "đã huỷ".
  static const transit = Color(0xFF6A1B9A);
  static const transitSoft = Color(0xFFF1E4F7);

  /// Biến thể sáng để đặt trên nền tối (toast, tooltip).
  static const successOnDark = Color(0xFF81C995);
  static const dangerOnDark = Color(0xFFF2A29B);
  static const infoOnDark = Color(0xFF90B8F0);
}
