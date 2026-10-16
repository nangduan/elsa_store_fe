import '../../../../core/enums/app_enums.dart';
import '../../../../core/network/json_reader.dart';
import '../../domain/entities/member.dart';

abstract final class MemberModel {
  static Member fromJson(Json json) => Member(
        id: json.integer('id'),
        username: json.str('username'),
        role: Role.fromString(json.strOrNull('role')),
        fullName: json.strOrNull('fullName'),
        email: json.strOrNull('email'),
        phone: json.strOrNull('phone'),
        // BE bỏ trống trường null; tài khoản cũ chưa có cờ thì coi như đang hoạt động.
        enabled: json.flag('enabled', true),
        storeId: json.intOrNull('storeId'),
        storeName: json.strOrNull('storeName'),
        avatarUrl: json.strOrNull('avatarUrl'),
      );
}
