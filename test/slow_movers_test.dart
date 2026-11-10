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

/// Hàng chậm bán ở màn Báo cáo: vốn tồn, lần bán cuối / chưa bán lần nào, sản phẩm đang ẩn.
class _Reports implements ReportRepository {
  _Reports(this.slow);

  final List<SlowMover> slow;

  @override
  Future<ReportBundle> bundle({
    required DateTime from,
    required DateTime to,
    required ReportGroupBy groupBy,
    int? storeId,
    bool storeRanking = false,
  }) async =>
      ReportBundle(
        summary: ReportModels.summary({'ordersCount': 0, 'averageOrderValue': 0}),
        series: const [],
        topProducts: const [],
        categories: const [],
        topCustomers: const [],
        staff: const [],
        cancellation: ReportModels.cancellation({'totalOrders': 0, 'cancelledOrders': 0, 'rate': 0}),
        lowStock: const [],
        slowMovers: slow,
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

Future<void> _pump(WidgetTester tester, List<SlowMover> slow) async {
  getIt.registerFactory<ReportsCubit>(() => ReportsCubit(GetReportBundle(_Reports(slow)), ExportReport(_Reports(slow))));
  getIt.registerSingleton<SessionCubit>(_Session());
  addTearDown(getIt.reset);
  await tester.binding.setSurfaceSize(const Size(360, 1600));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(const MaterialApp(home: ReportsScreen()));
  await tester.pumpAndSettle();
  await tester.scrollUntilVisible(find.text('Hàng chậm bán'), 300, scrollable: find.byType(Scrollable).first);
  await tester.pumpAndSettle();
}

void main() {
  test('đọc hàng chậm bán', () {
    final never = ReportModels.slowMover({
      'productId': 1,
      'productVariantId': 7,
      'productName': 'Giày A',
      'color': 'Đen',
      'size': '42',
      'quantity': 10,
      'stockValue': 6000000,
      'lastSoldAt': null,
      'daysSinceLastSale': null,
      'hidden': false,
    });
    expect((never.variantLabel, never.lastSaleText, never.stockValue), ('Đen · 42', 'Chưa bán lần nào', 6000000.0));
    final old = ReportModels.slowMover(
        {'productVariantId': 8, 'productName': 'Túi B', 'quantity': 3, 'stockValue': 0, 'daysSinceLastSale': 40, 'hidden': true});
    expect((old.lastSaleText, old.hidden), ('Bán lần cuối 40 ngày trước', true));
  });

  testWidgets('mục Hàng chậm bán: vốn tồn, lần bán cuối, đang ẩn; máy hẹp không tràn', (tester) async {
    await _pump(tester, [
      ReportModels.slowMover({
        'productVariantId': 7,
        'productName': 'Giày chạy bộ Nike Air Zoom Pegasus 40 bản giới hạn màu cực dài',
        'color': 'Đen trắng',
        'size': '42',
        'quantity': 10,
        'stockValue': 6000000,
      }),
      ReportModels.slowMover({
        'productVariantId': 8,
        'productName': 'Túi B',
        'quantity': 3,
        'stockValue': 0,
        'daysSinceLastSale': 40,
        'hidden': true,
      }),
    ]);
    expect(find.text(Fmt.money(6000000)), findsOneWidget);
    expect(find.text('Đen trắng · 42 · Tồn 10 · Chưa bán lần nào'), findsOneWidget);
    expect(find.text('Tồn 3 · Bán lần cuối 40 ngày trước'), findsOneWidget);
    expect(find.text('chưa có giá vốn'), findsOneWidget);
    expect(find.text('Đang ẩn với khách'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('không có hàng tồn lâu thì báo ổn', (tester) async {
    await _pump(tester, const []);
    expect(find.text('Không có hàng tồn lâu không bán.'), findsOneWidget);
  });
}
