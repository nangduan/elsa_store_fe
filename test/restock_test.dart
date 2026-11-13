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

/// "Nên nhập thêm" ở màn Báo cáo: tồn, tốc độ bán, còn bao lâu thì hết, số nên nhập, tiền nhập ước tính.
class _Reports implements ReportRepository {
  _Reports(this.restock);

  final List<RestockSuggestion> restock;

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
        restock: restock,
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

RestockSuggestion _item(Map<String, dynamic> json) => ReportModels.restock({
      'productVariantId': 7,
      'productName': 'Giày chạy bộ',
      'quantity': 10,
      'soldInWindow': 30,
      'perDay': 1.0,
      'daysLeft': 10,
      'suggestedQuantity': 20,
      ...json,
    });

Future<void> _pump(WidgetTester tester, List<RestockSuggestion> restock) async {
  getIt.registerFactory<ReportsCubit>(() => ReportsCubit(GetReportBundle(_Reports(restock)), ExportReport(_Reports(restock))));
  getIt.registerSingleton<SessionCubit>(_Session());
  addTearDown(getIt.reset);
  await tester.binding.setSurfaceSize(const Size(340, 1600));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(const MaterialApp(home: ReportsScreen()));
  await tester.pumpAndSettle();
  await tester.scrollUntilVisible(find.text('Nên nhập thêm'), 300, scrollable: find.byType(Scrollable).first);
  await tester.pumpAndSettle();
}

void main() {
  test('đọc gợi ý nhập hàng', () {
    final item = _item({'color': 'Đen', 'size': '42', 'perDay': 1.5, 'estimatedCost': 2400000, 'daysLeft': 0});
    expect(item.variantLabel, 'Đen · 42');
    expect(item.perDayText, '1,5');
    expect(item.runOutText, 'Đã hết hàng');
    expect(item.estimatedCost, 2400000.0);
    expect(_item({}).perDayText, '1');
    expect(_item({}).runOutText, 'Hết sau khoảng 10 ngày');
    expect(_item({}).estimatedCost, isNull);
  });

  testWidgets('mục Nên nhập thêm: số nên nhập, tiền ước tính; máy hẹp không tràn', (tester) async {
    await _pump(tester, [
      _item({
        'productName': 'Giày chạy bộ Nike Air Zoom Pegasus 40 bản giới hạn màu cực dài',
        'color': 'Đen trắng',
        'size': '42',
        'daysLeft': 0,
        'quantity': 0,
        'perDay': 2.3,
        'suggestedQuantity': 69,
        'estimatedCost': 41400000,
      }),
      _item({'productName': 'Túi tote'}),
    ]);
    expect(find.text('Đen trắng · 42 · Tồn 0 · bán ~2,3/ngày'), findsOneWidget);
    expect(find.text('Đã hết hàng'), findsOneWidget);
    expect(find.text('+69'), findsOneWidget);
    expect(find.text('≈ ${Fmt.money(41400000)}'), findsOneWidget);
    expect(find.text('Hết sau khoảng 10 ngày'), findsOneWidget);
    expect(find.text('chưa có giá vốn'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('không có gì cần nhập thì báo ổn', (tester) async {
    await _pump(tester, const []);
    expect(find.text('Chưa có mặt hàng nào cần nhập thêm.'), findsOneWidget);
  });
}
