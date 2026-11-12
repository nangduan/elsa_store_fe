import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:retrofit/retrofit.dart';

import '../../core/network/api_response.dart';
import '../../core/network/json_reader.dart';

part 'referral.g.dart';

/// Giới thiệu bạn bè của khách (BE `ReferralResponse`).
class Referral {
  const Referral({
    required this.code,
    required this.invited,
    required this.rewarded,
    required this.coinsEarned,
    required this.referrerReward,
    required this.friendReward,
    required this.minOrderValue,
    required this.canApply,
    this.referredBy,
  });

  final String code;

  /// Số tài khoản đã nhập mã của mình.
  final int invited;

  /// Số bạn đã có đơn đầu tiên đủ điều kiện (đã thưởng).
  final int rewarded;
  final int coinsEarned;
  final int referrerReward;
  final int friendReward;
  final int minOrderValue;

  /// Tên (đã che) người đã giới thiệu mình.
  final String? referredBy;

  /// Còn nhập được mã của người khác (7 ngày đầu, chưa có đơn hoàn thành).
  final bool canApply;

  factory Referral.fromJson(Json json) => Referral(
        code: json.str('code'),
        invited: json.integer('invited'),
        rewarded: json.integer('rewarded'),
        coinsEarned: json.integer('coinsEarned'),
        referrerReward: json.integer('referrerReward'),
        friendReward: json.integer('friendReward'),
        minOrderValue: json.integer('minOrderValue'),
        referredBy: json.strOrNull('referredBy'),
        canApply: json.flag('canApply'),
      );
}

abstract interface class ReferralRepository {
  Future<Referral> mine();

  /// Nhập mã của bạn bè sau khi đăng ký.
  Future<Referral> apply(String code);
}

@RestApi()
abstract class ReferralApi {
  factory ReferralApi(Dio dio, {String? baseUrl}) = _ReferralApi;

  @GET('/referrals/me')
  Future<ApiResponse> mine();

  @POST('/referrals/apply')
  Future<ApiResponse> apply(@Body() Map<String, dynamic> body);
}

@module
abstract class ReferralApiModule {
  @lazySingleton
  ReferralApi referralApi(Dio dio) => ReferralApi(dio);
}

@LazySingleton(as: ReferralRepository)
class ReferralRepositoryImpl implements ReferralRepository {
  ReferralRepositoryImpl(this._api);

  final ReferralApi _api;

  @override
  Future<Referral> mine() async => (await _api.mine()).parse(Referral.fromJson);

  @override
  Future<Referral> apply(String code) async => (await _api.apply({'code': code.trim()})).parse(Referral.fromJson);
}
