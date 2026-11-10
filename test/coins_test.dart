import 'package:flutter/material.dart';
import 'package:flutter_skeleton/core/di/injector.dart';
import 'package:flutter_skeleton/core/network/app_exception.dart';
import 'package:flutter_skeleton/core/utils/formatters.dart';
import 'package:flutter_skeleton/features/coins/check_in_card.dart';
import 'package:flutter_skeleton/features/coins/coin_wallet.dart';
import 'package:flutter_skeleton/features/coins/coins_screen.dart';
import 'package:flutter_skeleton/features/report/data/models/report_models.dart';
import 'package:flutter_test/flutter_test.dart';

class _Coins implements CoinRepository {
  _Coins([this.tier = const {}]);

  final Map<String, dynamic> tier;
  int walletLoads = 0;
  int checkIns = 0;

  /// Trạng thái điểm danh BE trả; `null` = BE lỗi (mất mạng…).
  Map<String, dynamic>? checkIn$ = {
    'checkedInToday': false,
    'streak': 2,
    'nextDay': 3,
    'nextReward': 100,
    'rewards': [50, 50, 100, 100, 150, 150, 500],
    'balance': 12500,
  };

  @override
  Future<CheckInStatus> checkInStatus() async {
    if (checkIn$ == null) throw const AppException('Không kết nối được máy chủ', kind: AppErrorKind.server);
    return CheckInStatus.fromJson(checkIn$!);
  }

  @override
  Future<CheckInStatus> checkIn() async {
    checkIns++;
    checkIn$ = {...checkIn$!, 'checkedInToday': true, 'streak': 3, 'nextDay': 4, 'nextReward': 100, 'awarded': 100};
    return CheckInStatus.fromJson(checkIn$!);
  }

  @override
  Future<CoinWallet> wallet({required int page, required int size}) async {
    walletLoads++;
    return CoinRepositoryImpl.walletFromJson({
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
}

void _register(_Coins repo) {
  getIt.registerFactory<CoinsCubit>(() => CoinsCubit(repo));
  getIt.registerFactory<CheckInCubit>(() => CheckInCubit(repo));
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
    _register(_Coins());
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
    _register(_Coins({
      'tier': 'SILVER',
      'earnRate': 1.5,
      'spending': 3200000,
      'nextTier': 'GOLD',
      'nextTierSpending': 5000000,
    }));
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

  test('điểm danh: ô đã nhận / ô hôm nay theo chuỗi', () {
    CheckInStatus status(bool today, int streak, int next) => CheckInStatus.fromJson({
          'checkedInToday': today,
          'streak': streak,
          'nextDay': next,
          'nextReward': 0,
          'rewards': [50, 50, 100, 100, 150, 150, 500],
          'balance': 0,
        });
    final done = status(true, 3, 4);
    expect((done.doneDays, done.todayDay), (3, null));
    final waiting = status(false, 2, 3);
    expect((waiting.doneDays, waiting.todayDay), (2, 3));
    final newRound = status(false, 7, 1);
    expect((newRound.doneDays, newRound.todayDay), (0, 1), reason: 'hôm qua xong ngày 7 thì hôm nay là vòng mới');
    final broken = status(false, 0, 1);
    expect((broken.doneDays, broken.todayDay), (0, 1));
    expect(CoinEntryType.parse('DAILY_CHECK_IN').label, 'Điểm danh');
  });

  testWidgets('điểm danh ở Xu của tôi: bấm nhận xu, báo số xu, tải lại số dư; máy hẹp không tràn', (tester) async {
    final repo = _Coins();
    _register(repo);
    addTearDown(() async => getIt.reset());
    await tester.binding.setSurfaceSize(const Size(340, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MaterialApp(home: CoinsScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Điểm danh nhận xu'), findsOneWidget);
    expect(find.text('Chuỗi 2 ngày'), findsOneWidget);
    expect(find.text('Hôm nay'), findsOneWidget);
    expect(find.text('+500'), findsOneWidget);
    expect(repo.walletLoads, 1);

    await tester.tap(find.text('Điểm danh +100 xu'));
    await tester.pumpAndSettle();
    expect(repo.checkIns, 1);
    expect(find.text('Điểm danh thành công, +100 xu'), findsOneWidget);
    expect(find.textContaining('Hôm nay đã điểm danh'), findsOneWidget);
    expect(find.text('Điểm danh +100 xu'), findsNothing);
    expect(find.text('Chuỗi 3 ngày'), findsOneWidget);
    expect(repo.walletLoads, 2, reason: 'nhận xu xong tải lại số dư và lịch sử');
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  testWidgets('BE điểm danh lỗi thì ẩn khối điểm danh, phần còn lại vẫn dùng được', (tester) async {
    final repo = _Coins()..checkIn$ = null;
    _register(repo);
    addTearDown(() async => getIt.reset());
    await tester.binding.setSurfaceSize(const Size(400, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MaterialApp(home: CoinsScreen()));
    await tester.pumpAndSettle();
    expect(find.byType(CheckInCard), findsOneWidget);
    expect(find.text('Điểm danh nhận xu'), findsNothing);
    expect(find.text('12.500 xu'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
