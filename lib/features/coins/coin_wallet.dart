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

/// Ví xu: số dư, quy tắc và một trang lịch sử.
class CoinWallet {
  const CoinWallet({
    required this.balance,
    required this.earnPercent,
    required this.maxRedeemPercent,
    required this.history,
  });

  final int balance;
  final int earnPercent;
  final int maxRedeemPercent;
  final Paged<CoinEntry> history;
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
