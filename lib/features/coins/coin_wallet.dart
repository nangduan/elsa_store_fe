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

abstract interface class CoinRepository {
  Future<CoinWallet> wallet({required int page, required int size});
}

@RestApi()
abstract class CoinApi {
  factory CoinApi(Dio dio, {String? baseUrl}) = _CoinApi;

  @GET('/coins/me')
  Future<ApiResponse> mine(@Query('page') int page, @Query('size') int size);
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
}
