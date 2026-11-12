import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:retrofit/retrofit.dart';

import '../../core/network/api_response.dart';
import '../../core/network/json_reader.dart';
import '../../core/network/paged.dart';

part 'coin_wallet.g.dart';

/// Loại biến động xu (khớp BE).
enum CoinEntryType {
  earn('EARN', 'Nhận xu'),
  redeem('REDEEM', 'Dùng xu'),
  refund('REFUND', 'Hoàn xu'),
  revoke('REVOKE', 'Thu lại xu'),
  reviewReward('REVIEW_REWARD', 'Thưởng đánh giá'),
  photoReward('PHOTO_REWARD', 'Thưởng đánh giá có ảnh'),
  dailyCheckIn('DAILY_CHECK_IN', 'Điểm danh'),
  referralReward('REFERRAL_REWARD', 'Thưởng giới thiệu bạn bè'),
  referralWelcome('REFERRAL_WELCOME', 'Quà chào mừng bạn mới'),
  other('', 'Biến động xu');

  const CoinEntryType(this.value, this.label);

  final String value;
  final String label;

  static CoinEntryType parse(String? raw) =>
      values.firstWhere((t) => t.value == raw && t != other, orElse: () => other);
}

class CoinEntry {
  const CoinEntry({
    required this.id,
    required this.amount,
    required this.balanceAfter,
    required this.type,
    this.orderId,
    this.orderCode,
    this.note,
    this.createdAt,
  });

  final int id;

  /// Dương = cộng, âm = trừ.
  final int amount;
  final int balanceAfter;
  final CoinEntryType type;
  final int? orderId;
  final String? orderCode;
  final String? note;
  final DateTime? createdAt;
}

/// Hạng thành viên theo chi tiêu 365 ngày (khớp BE `MemberTier`; ngưỡng và hệ số chỉ để hiện bảng quyền lợi).
enum MemberTier {
  member('MEMBER', 'Thành viên', 0, 100),
  silver('SILVER', 'Bạc', 2000000, 150),
  gold('GOLD', 'Vàng', 5000000, 200),
  diamond('DIAMOND', 'Kim cương', 15000000, 300);

  const MemberTier(this.value, this.label, this.minSpending, this.coinMultiplier);

  final String value;
  final String label;
  final int minSpending;

  /// Phần trăm so với tỉ lệ nhận xu cơ bản.
  final int coinMultiplier;

  /// "x1,5", "x2"…
  String get multiplierText =>
      coinMultiplier % 100 == 0 ? 'x${coinMultiplier ~/ 100}' : 'x${(coinMultiplier / 100).toString().replaceAll('.', ',')}';

  static MemberTier? tryParse(String? raw) {
    for (final tier in values) {
      if (tier.value == raw) return tier;
    }
    return null;
  }
}

/// Ví xu: số dư, quy tắc, một trang lịch sử và hạng thành viên.
class CoinWallet {
  const CoinWallet({
    required this.balance,
    required this.earnPercent,
    required this.maxRedeemPercent,
    required this.history,
    this.tier,
    this.earnRate,
    this.spending = 0,
    this.nextTier,
    this.nextTierSpending,
  });

  final int balance;
  final int earnPercent;
  final int maxRedeemPercent;
  final Paged<CoinEntry> history;

  /// `null` với tài khoản không phải khách.
  final MemberTier? tier;

  /// Tỉ lệ nhận xu thực tế theo hạng (%), ví dụ 1,5.
  final double? earnRate;

  /// Tiền hàng thực trả 365 ngày gần nhất (đã trừ tiền hoàn).
  final int spending;

  /// Hạng kế tiếp và mức chi tiêu cần đạt; `null` khi đã ở hạng cao nhất.
  final MemberTier? nextTier;
  final int? nextTierSpending;

  /// Tiến độ tới hạng kế tiếp (0–1); 1 khi đã cao nhất.
  double get tierProgress {
    final target = nextTierSpending;
    if (target == null || target <= 0) return 1;
    return (spending / target).clamp(0, 1).toDouble();
  }

  /// Số tiền còn thiếu để lên hạng kế tiếp.
  int get toNextTier => nextTierSpending == null ? 0 : (nextTierSpending! - spending).clamp(0, nextTierSpending!);
}

/// Điểm danh nhận xu: chuỗi 7 ngày (khớp BE `CheckInResponse`).
class CheckInStatus {
  const CheckInStatus({
    required this.checkedInToday,
    required this.streak,
    required this.nextDay,
    required this.nextReward,
    required this.rewards,
    required this.balance,
    this.awarded,
  });

  final bool checkedInToday;

  /// Số ngày liên tiếp (tính cả hôm nay nếu đã điểm danh); 0 khi chuỗi đã đứt.
  final int streak;

  /// Ngày thứ mấy của chuỗi ở lần điểm danh kế tiếp (hôm nay, hoặc ngày mai nếu đã điểm danh).
  final int nextDay;
  final int nextReward;

  /// Xu của ngày 1 → 7.
  final List<int> rewards;
  final int balance;

  /// Xu vừa nhận (chỉ có ngay sau khi điểm danh).
  final int? awarded;

  /// Số ô đã tô trong dải 7 ngày của vòng hiện tại. Hôm qua xong ngày 7 thì hôm nay là vòng mới (chưa tô ô nào).
  int get doneDays => checkedInToday ? streak : (nextDay == 1 ? 0 : streak);

  /// Ô "hôm nay" cần điểm danh (1–7), `null` khi hôm nay đã điểm danh.
  int? get todayDay => checkedInToday ? null : nextDay;

  factory CheckInStatus.fromJson(Json json) => CheckInStatus(
        checkedInToday: json['checkedInToday'] == true,
        streak: json.integer('streak'),
        nextDay: json.integer('nextDay'),
        nextReward: json.integer('nextReward'),
        rewards: [for (final r in (json['rewards'] as List? ?? const [])) (r as num).toInt()],
        balance: json.integer('balance'),
        awarded: json.intOrNull('awarded'),
      );
}

abstract interface class CoinRepository {
  Future<CoinWallet> wallet({required int page, required int size});

  Future<CheckInStatus> checkInStatus();

  /// Điểm danh hôm nay; đã điểm danh rồi thì BE báo lỗi 1030.
  Future<CheckInStatus> checkIn();
}

@RestApi()
abstract class CoinApi {
  factory CoinApi(Dio dio, {String? baseUrl}) = _CoinApi;

  @GET('/coins/me')
  Future<ApiResponse> mine(@Query('page') int page, @Query('size') int size);

  @GET('/coins/check-in')
  Future<ApiResponse> checkInStatus();

  @POST('/coins/check-in')
  Future<ApiResponse> checkIn();
}

@module
abstract class CoinApiModule {
  @lazySingleton
  CoinApi coinApi(Dio dio) => CoinApi(dio);
}

@LazySingleton(as: CoinRepository)
class CoinRepositoryImpl implements CoinRepository {
  CoinRepositoryImpl(this._api);

  final CoinApi _api;

  static CoinWallet walletFromJson(Json json) => CoinWallet(
        balance: json.integer('balance'),
        earnPercent: json.integer('earnPercent'),
        maxRedeemPercent: json.integer('maxRedeemPercent'),
        history: Paged.fromJson(json.obj('history') ?? const {}, _entry),
        tier: MemberTier.tryParse(json.strOrNull('tier')),
        earnRate: json.doubleOrNull('earnRate'),
        spending: json.integer('spending'),
        nextTier: MemberTier.tryParse(json.strOrNull('nextTier')),
        nextTierSpending: json.intOrNull('nextTierSpending'),
      );

  static CoinEntry _entry(Json json) => CoinEntry(
        id: json.integer('id'),
        amount: json.integer('amount'),
        balanceAfter: json.integer('balanceAfter'),
        type: CoinEntryType.parse(json.strOrNull('type')),
        orderId: json.intOrNull('orderId'),
        orderCode: json.strOrNull('orderCode'),
        note: json.strOrNull('note'),
        createdAt: json.dateTime('createdAt'),
      );

  @override
  Future<CoinWallet> wallet({required int page, required int size}) async =>
      (await _api.mine(page, size)).parse(walletFromJson);

  @override
  Future<CheckInStatus> checkInStatus() async => (await _api.checkInStatus()).parse(CheckInStatus.fromJson);

  @override
  Future<CheckInStatus> checkIn() async => (await _api.checkIn()).parse(CheckInStatus.fromJson);
}
