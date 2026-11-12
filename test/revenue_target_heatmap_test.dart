import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_skeleton/core/bloc/load_state.dart';
import 'package:flutter_skeleton/core/di/injector.dart';
import 'package:flutter_skeleton/core/enums/app_enums.dart';
import 'package:flutter_skeleton/core/utils/formatters.dart';
import 'package:flutter_skeleton/features/auth/domain/entities/session.dart';
import 'package:flutter_skeleton/features/auth/presentation/session/session_cubit.dart';
import 'package:flutter_skeleton/features/report/data/models/report_models.dart';
import 'package:flutter_skeleton/features/report/domain/entities/report.dart';
import 'package:flutter_skeleton/features/report/domain/repositories/report_repository.dart';
import 'package:flutter_skeleton/features/report/domain/usecases/report_usecases.dart';
import 'package:flutter_skeleton/features/report/presentation/dashboard_tab.dart';
import 'package:flutter_skeleton/features/report/presentation/reports_cubit.dart';
import 'package:flutter_skeleton/features/report/presentation/reports_screen.dart';
import 'package:flutter_skeleton/features/report/presentation/widgets/month_target_card.dart';
import 'package:flutter_skeleton/features/report/presentation/widgets/sales_heatmap.dart';
import 'package:flutter_test/flutter_test.dart';

/// Mục tiêu doanh thu tháng (tab Tổng quan) và giờ vàng (màn Báo cáo).
const _base = {
  'todayRevenue': 0,
  'yesterdayRevenue': 0,
  'monthRevenue': 12000000,
  'lastMonthSamePeriodRevenue': 0,
  'monthUncostedQuantity': 0,
  'processingOrders': 0,
  'confirmedOrders': 0,
  'shippingOrders': 0,
  'completedOrders': 3,
  'todayOrders': 0,
  'monthForecast': 30000000,
  'daysLeftInMonth': 19,
};

DashboardStats _stats([Map<String, dynamic> extra = const {}]) => ReportModels.dashboard({..._base, ...extra});

final _golden = ReportModels.salesByTime({
  'cells': [
    {'dayOfWeek': 1, 'hour': 12, 'orders': 2, 'revenue': 400000},
    {'dayOfWeek': 6, 'hour': 9, 'orders': 1, 'revenue': 200000},
    {'dayOfWeek': 6, 'hour': 20, 'orders': 3, 'revenue': 600000},
  ],
  'byHour': [for (var h = 0; h < 24; h++) h == 20 ? 3 : h == 12 ? 2 : h == 9 ? 1 : 0],
  'byWeekday': [2, 0, 0, 0, 0, 4, 0],
  'totalOrders': 6,
  'peak': {'dayOfWeek': 6, 'hour': 20, 'orders': 3, 'revenue': 600000},
  'peakHour': 20,
  'peakWeekday': 6,
});

class _Reports implements ReportRepository {
  _Reports(this.current);

  DashboardStats current;
  final targets = <double?>[];

  @override
  Future<DashboardStats> dashboard({int? storeId}) async => current;

  @override
  Future<DashboardStats> setRevenueTarget(double? target) async {
    targets.add(target);
    return current = _stats({
      'monthTarget': target,
      'neededPerDay': target == null ? null : ((target - 12000000).clamp(0, double.infinity) / 19).roundToDouble(),
    });
  }

  @override
  Future<ReportBundle> bundle({
    required DateTime from,
    required DateTime to,
    required ReportGroupBy groupBy,
    int? storeId,
    bool storeRanking = false,
  }) async =>
      ReportBundle(
        summary: ReportModels.summary({'ordersCount': 6, 'averageOrderValue': 200000}),
        series: const [],
        topProducts: const [],
        categories: const [],
        topCustomers: const [],
        staff: const [],
        cancellation: ReportModels.cancellation({'totalOrders': 6, 'cancelledOrders': 0, 'rate': 0}),
        lowStock: const [],
        salesByTime: _golden,
      );

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _Session implements SessionCubit {
  @override
  Session? get session => const Session(userId: 1, role: Role.storeOwner, username: 'chu');

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

Future<void> _narrow(WidgetTester tester, [double height = 900]) async {
  await tester.binding.setSurfaceSize(Size(340, height));
  addTearDown(() => tester.binding.setSurfaceSize(null));
}

Future<_Reports> _pumpTarget(WidgetTester tester, DashboardStats stats) async {
  await _narrow(tester);
  final repo = _Reports(stats);
  final cubit = DashboardCubit(GetDashboard(repo), SetRevenueTarget(repo));
  addTearDown(cubit.close);
  await cubit.load();
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(
      body: BlocProvider.value(
        value: cubit,
        child: BlocBuilder<DashboardCubit, LoadState<DashboardStats>>(
          builder: (_, state) => ListView(
            padding: const EdgeInsets.all(16),
            children: [MonthTargetCard(stats: state.data!)],
          ),
        ),
      ),
    ),
  ));
  await tester.pumpAndSettle();
  return repo;
}

void main() {
  test('đọc mục tiêu, dự báo và giờ vàng', () {
    final stats = _stats({'monthTarget': 48000000, 'neededPerDay': 1894737});
    expect((stats.monthTarget, stats.monthForecast, stats.daysLeftInMonth, stats.neededPerDay),
        (48000000.0, 30000000.0, 19, 1894737.0));
    expect(stats.targetProgress, 0.25);
    expect(_stats().targetProgress, isNull);
    expect((_golden.totalOrders, _golden.peak!.dayOfWeek, _golden.peak!.hour, _golden.peakHour, _golden.peakWeekday),
        (6, 6, 20, 20, 6));
    expect((_golden.ordersAt(6, 20), _golden.ordersAt(1, 12), _golden.ordersAt(3, 3)), (3, 2, 0));
    expect(ReportModels.salesByTime({'totalOrders': 0}).isEmpty, isTrue);
  });

  testWidgets('chưa đặt mục tiêu: có dự báo, đặt mục tiêu qua sheet', (tester) async {
    final repo = await _pumpTarget(tester, _stats());
    expect(find.text('Đặt mục tiêu'), findsOneWidget);
    expect(find.text('Dự báo cả tháng: ${Fmt.money(30000000)}'), findsOneWidget);

    await tester.tap(find.text('Đặt mục tiêu'));
    await tester.pumpAndSettle();
    expect(find.text('Theo tốc độ hiện tại, tháng này dự kiến đạt ${Fmt.money(30000000)}.'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '48000000');
    await tester.pumpAndSettle();
    expect(find.text(Fmt.money(48000000)), findsOneWidget);
    await tester.tap(find.text('Lưu mục tiêu'));
    await tester.pumpAndSettle();

    expect(repo.targets, [48000000.0]);
    expect(find.text('Đạt ${Fmt.percent(25)} · ${Fmt.money(12000000)} / ${Fmt.money(48000000)}'), findsOneWidget);
    expect(find.text('Cần khoảng ${Fmt.money(1894737)} mỗi ngày trong 19 ngày còn lại.'), findsOneWidget);
    expect(find.text('Dự báo cả tháng: ${Fmt.money(30000000)} — thiếu ${Fmt.money(18000000)}'), findsOneWidget);
    expect(find.text('Sửa'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('đã đạt mục tiêu thì báo đạt; bỏ mục tiêu gửi trống', (tester) async {
    final repo = await _pumpTarget(tester, _stats({'monthTarget': 10000000, 'neededPerDay': 0}));
    expect(find.text('Đã đạt mục tiêu tháng này.'), findsOneWidget);
    expect(find.text('Dự báo cả tháng: ${Fmt.money(30000000)} — kịp mục tiêu'), findsOneWidget);

    await tester.tap(find.text('Sửa'));
    await tester.pumpAndSettle();
    expect(find.text('10000000'), findsOneWidget);
    await tester.tap(find.text('Bỏ mục tiêu'));
    await tester.pumpAndSettle();
    expect(repo.targets, [null]);
    expect(find.text('Đặt mục tiêu'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('bản đồ giờ vàng: câu tóm tắt cao điểm, máy hẹp không tràn', (tester) async {
    await _narrow(tester, 600);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: Padding(padding: const EdgeInsets.all(16), child: SalesHeatmap(data: _golden))),
    ));
    expect(find.text('Đông khách nhất: Thứ bảy, 20:00–21:00 (3 đơn)'), findsOneWidget);
    expect(find.text('Trong ngày đông nhất lúc 20:00–21:00; trong tuần đông nhất vào thứ bảy.'), findsOneWidget);
    for (final label in SalesByTime.weekdayLabels) {
      expect(find.text(label), findsOneWidget);
    }
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: SalesHeatmap(data: SalesByTime()))));
    expect(find.text('Chưa có đơn nào trong kỳ.'), findsOneWidget);
  });

  testWidgets('màn Báo cáo có mục Giờ vàng', (tester) async {
    final repo = _Reports(_stats());
    getIt.registerFactory<ReportsCubit>(() => ReportsCubit(GetReportBundle(repo), ExportReport(repo)));
    getIt.registerSingleton<SessionCubit>(_Session());
    addTearDown(getIt.reset);
    await _narrow(tester, 1600);
    await tester.pumpWidget(const MaterialApp(home: ReportsScreen()));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Giờ vàng'), 300, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    expect(find.text('Đông khách nhất: Thứ bảy, 20:00–21:00 (3 đơn)'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
