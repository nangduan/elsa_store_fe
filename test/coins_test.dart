import 'package:flutter/material.dart';
import 'package:flutter_skeleton/core/di/injector.dart';
import 'package:flutter_skeleton/core/utils/formatters.dart';
import 'package:flutter_skeleton/features/coins/coin_wallet.dart';
import 'package:flutter_skeleton/features/coins/coins_screen.dart';
import 'package:flutter_skeleton/features/report/data/models/report_models.dart';
import 'package:flutter_test/flutter_test.dart';

class _Coins implements CoinRepository {
  _Coins([this.tier = const {}]);

  final Map<String, dynamic> tier;

  @override
  Future<CoinWallet> wallet({required int page, required int size}) async => CoinRepositoryImpl.walletFromJson({
        ...tier,
        'balance': 12500,
        'earnPercent': 1,
        'maxRedeemPercent': 50,
        'history': {
          'content': [
            {'id': 3, 'amount': -2500, 'balanceAfter': 12500, 'type': 'REVOKE', 'note': 'Thu lại xu do trả hàng đơn ORD-1'},
            {'id': 2, 'amount': 15000, 'balanceAfter': 15000, 'type': 'EARN', 'orderCode': 'ORD-1', 'note': 'Nhận xu từ đơn ORD-1'},
          ],
          'page': 0,
          'size': size,
          'totalElements': 2,
          'totalPages': 1,
        },
      });
}

void main() {
  test('báo cáo tách phần giảm do xu', () {
    final summary = ReportModels.summary({'ordersCount': 2, 'grossRevenue': 100, 'discountTotal': 30, 'netRevenue': 70,
      'averageOrderValue': 35, 'coinsTotal': 20});
    expect(summary.coinsTotal, 20);
    expect(ReportModels.summary({'ordersCount': 0, 'averageOrderValue': 0}).coinsTotal, 0);
  });

  test('đọc ví xu và loại biến động', () {
    expect(CoinEntryType.parse('EARN'), CoinEntryType.earn);
    expect(CoinEntryType.parse('NEW_TYPE'), CoinEntryType.other);
    expect(CoinEntryType.parse('PHOTO_REWARD').label, 'Thưởng đánh giá có ảnh');
    final w = CoinRepositoryImpl.walletFromJson({'balance': 3});
    expect(w.balance, 3);
    expect(w.history.items, isEmpty);
  });

  testWidgets('màn Xu của tôi: số dư, quy tắc, lịch sử cộng / trừ', (tester) async {
    getIt.registerFactory<CoinsCubit>(() => CoinsCubit(_Coins()));
    addTearDown(() async => getIt.reset());
    await tester.binding.setSurfaceSize(const Size(400, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MaterialApp(home: CoinsScreen()));
    await tester.pumpAndSettle();
    expect(find.text('12.500 xu'), findsOneWidget);
    expect(find.textContaining('Nhận 1% tiền hàng'), findsOneWidget);
    expect(find.text('+15.000'), findsOneWidget);
    expect(find.text('-2.500'), findsOneWidget);
    expect(find.text('Thu lại xu'), findsOneWidget);
    expect(find.textContaining('Hạng'), findsNothing, reason: 'BE cũ chưa có hạng thì không hiện thẻ hạng');
    expect(tester.takeException(), isNull);
  });

  test('hạng thành viên: tiến độ và số tiền còn thiếu', () {
    final w = CoinRepositoryImpl.walletFromJson({
      'tier': 'SILVER',
      'earnRate': 1.5,
      'spending': 3200000,
      'nextTier': 'GOLD',
      'nextTierSpending': 5000000,
    });
    expect((w.tier, w.nextTier, w.toNextTier), (MemberTier.silver, MemberTier.gold, 1800000));
    expect(w.tierProgress, closeTo(0.64, 1e-9));
    expect(MemberTier.silver.multiplierText, 'x1,5');
    expect(MemberTier.diamond.multiplierText, 'x3');
    final top = CoinRepositoryImpl.walletFromJson({'tier': 'DIAMOND', 'spending': 20000000});
    expect((top.tierProgress, top.toNextTier), (1.0, 0));
    expect(MemberTier.tryParse('PLATINUM'), isNull);
  });

  testWidgets('thẻ hạng Bạc: hệ số xu, còn bao nhiêu để lên Vàng, bảng quyền lợi', (tester) async {
    getIt.registerFactory<CoinsCubit>(() => CoinsCubit(_Coins({
          'tier': 'SILVER',
          'earnRate': 1.5,
          'spending': 3200000,
          'nextTier': 'GOLD',
          'nextTierSpending': 5000000,
        })));
    addTearDown(() async => getIt.reset());
    await tester.binding.setSurfaceSize(const Size(400, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MaterialApp(home: CoinsScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Hạng Bạc'), findsOneWidget);
    expect(find.text('Nhận xu x1,5 cho mỗi đơn'), findsOneWidget);
    expect(find.textContaining('Nhận 1,5% tiền hàng'), findsOneWidget);
    expect(find.textContaining('còn ${Fmt.money(1800000)} để lên Vàng'), findsOneWidget);
    await tester.tap(find.text('Quyền lợi'));
    await tester.pumpAndSettle();
    expect(find.text('Kim cương'), findsOneWidget);
    expect(find.text('Từ ${Fmt.money(15000000)}'), findsOneWidget);
    expect(find.text('Xu x3'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
