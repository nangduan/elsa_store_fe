import 'package:flutter_skeleton/core/enums/app_enums.dart';
import 'package:flutter_skeleton/features/report/data/models/report_models.dart';
import 'package:flutter_test/flutter_test.dart';

/// Đơn chờ xác nhận quá lâu: tổng quan đọc số đơn / mốc giờ; thông báo nhắc cửa hàng có loại riêng.
void main() {
  const base = {
    'todayRevenue': 0,
    'yesterdayRevenue': 0,
    'monthRevenue': 0,
    'lastMonthSamePeriodRevenue': 0,
    'monthUncostedQuantity': 0,
    'processingOrders': 3,
    'confirmedOrders': 0,
    'shippingOrders': 0,
    'completedOrders': 0,
    'todayOrders': 0,
  };

  test('đọc đơn chờ quá hạn', () {
    final stats = ReportModels.dashboard({...base, 'overdueOrders': 2, 'overdueHours': 12});
    expect((stats.processingOrders, stats.overdueOrders, stats.overdueHours), (3, 2, 12));
    final off = ReportModels.dashboard(base);
    expect((off.overdueOrders, off.overdueHours), (null, null));
  });

  test('loại thông báo nhắc cửa hàng', () {
    expect(NotificationType.values.byName('orderPendingReminder').value, 'ORDER_PENDING_REMINDER');
  });
}
