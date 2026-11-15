import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_skeleton/core/di/injector.dart';
import 'package:flutter_skeleton/core/network/api_response.dart';
import 'package:flutter_skeleton/core/utils/formatters.dart';
import 'package:flutter_skeleton/features/customer/data/datasources/customer_api.dart';
import 'package:flutter_skeleton/features/customer/presentation/customer_segments_screen.dart';
import 'package:flutter_skeleton/features/promotion/domain/entities/promotion.dart';
import 'package:flutter_skeleton/features/promotion/domain/repositories/promotion_repository.dart';
import 'package:flutter_test/flutter_test.dart';

/// Phân nhóm khách: đọc dữ liệu, chip có số khách mỗi nhóm, lọc kèm gợi ý chăm sóc, thẻ khách ở máy hẹp.
const _counts = {'VIP': 1, 'LOYAL': 0, 'NEW': 2, 'AT_RISK': 1, 'LOST': 1};

Map<String, dynamic> _customer(int id, String name, String segment, {int orders = 1, num spent = 300000, int days = 3}) => {
      'customerId': id,
      'userId': id == 1 ? 11 : null,
      'fullName': name,
      'phone': '09000000$id',
      'orders': orders,
      'spent': spent,
      'daysSinceLastOrder': days,
      'segment': segment,
    };

class _Api implements CustomerApi {
  final asked = <String?>[];

  @override
  Future<ApiResponse> segments(String? segment) async {
    asked.add(segment);
    final all = [
      _customer(1, 'Nguyễn Thị Phương Anh có tên rất là dài để thử tràn', 'VIP', orders: 6, spent: 8000000),
      _customer(3, 'Chi', 'AT_RISK', orders: 2, spent: 1200000, days: 75),
      _customer(2, 'Bình', 'NEW', days: 0),
    ];
    return ApiResponse(success: true, code: 1000, data: {
      'counts': _counts,
      'customers': [for (final c in all) if (segment == null || c['segment'] == segment) c],
    });
  }

  final offers = <(String, Map<String, dynamic>)>[];

  @override
  Future<ApiResponse> sendOffer(String segment, Map<String, dynamic> body) async {
    offers.add((segment, body));
    return ApiResponse(success: true, code: 1000, data: {
      'segment': segment,
      'message': body['message'],
      'couponCode': body['promotionId'] == null ? null : 'QUAYLAI',
      'recipients': 1,
      'sentAt': '2026-11-15T10:00:00',
    });
  }

  final exported = <String?>[];

  @override
  Future<HttpResponse<List<int>>> exportSegments(String? segment) async {
    exported.add(segment);
    return HttpResponse(const <int>[], Response(requestOptions: RequestOptions(path: '/customers/segments/export')));
  }

  @override
  Future<ApiResponse> offerHistory() async => const ApiResponse(success: true, code: 1000, data: [
        {'segment': 'AT_RISK', 'message': 'Lâu rồi chưa gặp', 'couponCode': 'QUAYLAI', 'recipients': 3, 'sentAt': '2026-11-14T09:30:00'},
      ]);

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _Promotions implements PromotionRepository {
  @override
  Future<List<Promotion>> promotions() async => const [
        Promotion(id: 9, name: 'Quay lại', kind: PromotionKind.amount, value: 30000, enabled: true, couponCode: 'QUAYLAI'),
        Promotion(id: 10, name: 'Đã tắt', kind: PromotionKind.amount, value: 10000, enabled: false, couponCode: 'TAT'),
        Promotion(id: 11, name: 'Giảm sản phẩm', kind: PromotionKind.percent, value: 10, enabled: true),
      ];

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

Future<_Api> _pump(WidgetTester tester) async {
  final api = _Api();
  getIt.registerFactory<CustomerSegmentsCubit>(() => CustomerSegmentsCubit(api));
  getIt.registerSingleton<PromotionRepository>(_Promotions());
  addTearDown(getIt.reset);
  await tester.binding.setSurfaceSize(const Size(340, 800));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(const MaterialApp(home: CustomerSegmentsScreen()));
  await tester.pumpAndSettle();
  return api;
}

void main() {
  test('đọc phân nhóm', () {
    final data = CustomerSegments.fromJson({
      'counts': _counts,
      'customers': [_customer(1, 'An', 'VIP', orders: 6, spent: 8000000), _customer(2, 'Bình', 'LẠ', days: 0)],
    });
    expect(data.counts[CustomerSegment.vip], 1);
    expect(data.counts[CustomerSegment.fresh], 2);
    expect(data.total, 5);
    expect(data.customers.first.hasAccount, isTrue);
    expect(data.customers.first.lastOrderText, 'mua lần cuối 3 ngày trước');
    expect(data.customers.last.segment, CustomerSegment.fresh, reason: 'nhóm lạ thì coi như Mới');
    expect(data.customers.last.lastOrderText, 'mua hôm nay');
  });

  testWidgets('chip có số khách mỗi nhóm; thẻ khách không tràn ở máy hẹp', (tester) async {
    final api = await _pump(tester);
    expect(api.asked, [null]);
    expect(find.text('Tất cả (5)'), findsOneWidget);
    expect(find.text('VIP (1)'), findsOneWidget);
    expect(find.text('6 đơn · ${Fmt.money(8000000)} · mua lần cuối 3 ngày trước'), findsOneWidget);
    expect(find.text('1 đơn · ${Fmt.money(300000)} · mua hôm nay'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('lọc Sắp rời bỏ: gọi đúng nhóm, hiện điều kiện và gợi ý chăm sóc', (tester) async {
    final api = await _pump(tester);
    await tester.dragUntilVisible(find.text('Sắp rời bỏ (1)'), find.byType(ListView).first, const Offset(-100, 0));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Sắp rời bỏ (1)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sắp rời bỏ (1)'));
    await tester.pumpAndSettle();
    expect(api.asked, [null, 'AT_RISK']);
    expect(find.text('Hơn 60 ngày chưa mua lại. Gợi ý: Nhắn hỏi thăm hoặc tặng mã giảm giá.'), findsOneWidget);
    expect(find.text('Chi'), findsOneWidget);
    expect(find.text('Bình'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('gửi ưu đãi cho nhóm: chỉ mã đang chạy, gửi kèm mã, báo số khách đã nhận', (tester) async {
    final api = await _pump(tester);
    await tester.dragUntilVisible(find.text('Sắp rời bỏ (1)'), find.byType(ListView).first, const Offset(-100, 0));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Sắp rời bỏ (1)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sắp rời bỏ (1)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gửi ưu đãi cho nhóm này'));
    await tester.pumpAndSettle();
    expect(find.text('Lâu rồi shop chưa gặp bạn! Shop có ưu đãi chờ bạn quay lại.'), findsOneWidget);
    await tester.tap(find.text('Không kèm mã'));
    await tester.pumpAndSettle();
    expect(find.textContaining('TAT'), findsNothing, reason: 'mã đã tắt không được chọn');
    await tester.tap(find.textContaining('QUAYLAI').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gửi ưu đãi'));
    await tester.pumpAndSettle();
    expect(api.offers.single.$1, 'AT_RISK');
    expect(api.offers.single.$2, {'message': 'Lâu rồi shop chưa gặp bạn! Shop có ưu đãi chờ bạn quay lại.', 'promotionId': 9});
    expect(find.text('Đã gửi ưu đãi cho 1 khách'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('lịch sử ưu đãi đã gửi', (tester) async {
    await _pump(tester);
    await tester.tap(find.byTooltip('Ưu đãi đã gửi'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Sắp rời bỏ · 3 khách'), findsOneWidget);
    expect(find.text('Mã QUAYLAI'), findsOneWidget);
  });

  test('tải Excel: gửi đúng nhóm đang chọn, tệp rỗng thì báo lỗi', () async {
    final api = _Api();
    final cubit = CustomerSegmentsCubit(api)..segment = CustomerSegment.atRisk;
    await expectLater(cubit.exportExcel(), throwsA(isA<Exception>()));
    expect(api.exported, ['AT_RISK']);
    await cubit.close();
  });
}
