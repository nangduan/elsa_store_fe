import 'package:flutter/material.dart';
import 'package:flutter_skeleton/core/di/injector.dart';
import 'package:flutter_skeleton/core/enums/app_enums.dart';
import 'package:flutter_skeleton/core/utils/formatters.dart';
import 'package:flutter_skeleton/features/auth/domain/entities/session.dart';
import 'package:flutter_skeleton/features/auth/presentation/session/session_cubit.dart';
import 'package:flutter_skeleton/features/report/data/models/report_models.dart';
import 'package:flutter_skeleton/features/report/domain/entities/report.dart';
import 'package:flutter_skeleton/features/report/domain/repositories/report_repository.dart';
import 'package:flutter_skeleton/features/report/domain/usecases/report_usecases.dart';
import 'package:flutter_skeleton/features/report/presentation/reports_cubit.dart';
import 'package:flutter_skeleton/features/report/presentation/reports_screen.dart';
import 'package:flutter_test/flutter_test.dart';

class _Reports implements ReportRepository {
  final rankingRequests = <bool>[];

  @override
  Future<ReportBundle> bundle({
    required DateTime from,
    required DateTime to,
    required ReportGroupBy groupBy,
    int? storeId,
    bool storeRanking = false,
  }) async {
    rankingRequests.add(storeRanking);
    return ReportBundle(
      summary: ReportModels.summary({'ordersCount': 3, 'averageOrderValue': 0}),
      series: const [],
      topProducts: const [],
      categories: const [],
      topCustomers: const [],
      staff: const [],
      cancellation: ReportModels.cancellation({'totalOrders': 0, 'cancelledOrders': 0, 'rate': 0}),
      lowStock: const [],
      productViews: [
        ReportModels.productView(
            {'productId': 10, 'productName': 'Giày chạy', 'views': 200, 'orders': 8, 'unitsSold': 9, 'conversionRate': 0.04}),
      ],
      stores: storeRanking
          ? [
              ReportModels.storeRanking({
                'rank': 1,
                'storeId': 5,
                'name': 'Elsa Quận 1',
                'revenue': 3000000,
                'revenueShare': 0.75,
                'completedOrders': 5,
                'placedOrders': 6,
                'cancelledOrders': 1,
                'cancelRate': 1 / 6,
                'ratingAverage': 4.7,
                'ratingCount': 3,
              }),
              ReportModels.storeRanking({'rank': 2, 'storeId': 6, 'name': 'Elsa Thủ Đức', 'paused': true}),
            ]
          : const [],
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _Session implements SessionCubit {
  _Session(this.session);

  @override
  final Session? session;

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

Future<_Reports> _pump(WidgetTester tester, Role role) async {
  final repo = _Reports();
  getIt.registerFactory<ReportsCubit>(() => ReportsCubit(GetReportBundle(repo), ExportReport(repo)));
  getIt.registerSingleton<SessionCubit>(_Session(Session(userId: 1, role: role, username: 'u')));
  await tester.binding.setSurfaceSize(const Size(400, 1600));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(const MaterialApp(home: ReportsScreen()));
  await tester.pumpAndSettle();
  return repo;
}

void main() {
  tearDown(getIt.reset);

  test('đọc xếp hạng cửa hàng: tỉ lệ từ phân số sang phần trăm', () {
    final s = ReportModels.storeRanking({'rank': 1, 'storeId': 5, 'name': 'A', 'revenueShare': 0.25, 'cancelRate': 0.5});
    expect((s.revenueShare, s.cancelRate, s.ratingAverage), (25.0, 50.0, null));
  });

  testWidgets('ADMIN thấy bảng xếp hạng cửa hàng toàn sàn', (tester) async {
    final repo = await _pump(tester, Role.admin);
    expect(repo.rankingRequests, [true]);
    expect(find.text('Xếp hạng cửa hàng'), findsOneWidget);
    expect(find.text('Elsa Quận 1'), findsOneWidget);
    expect(find.text('5 đơn xong · huỷ ${Fmt.percent(100 / 6)} · ★ 4.7'), findsOneWidget);
    expect(find.text(Fmt.percent(75)), findsOneWidget);
    expect(find.textContaining('đang tạm nghỉ'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('chủ cửa hàng không tải và không thấy bảng xếp hạng', (tester) async {
    final repo = await _pump(tester, Role.storeOwner);
    expect(repo.rankingRequests, [false]);
    expect(find.text('Xếp hạng cửa hàng'), findsNothing);
    await tester.scrollUntilVisible(find.text('Lượt xem & chuyển đổi'), 300, scrollable: find.byType(Scrollable).first);
    expect(find.text('Giày chạy'), findsOneWidget);
    expect(find.text('8 đơn · chuyển đổi ${Fmt.percent(4)}'), findsOneWidget);
    expect(find.text('200 lượt'), findsOneWidget);
  });
}
