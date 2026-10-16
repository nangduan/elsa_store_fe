import 'package:equatable/equatable.dart';

import '../../../../core/enums/app_enums.dart';

/// Tài khoản trong danh sách nhân sự của cửa hàng hoặc danh sách tài khoản của ADMIN.
class Member extends Equatable {
  const Member({
    required this.id,
    required this.username,
    required this.role,
    this.fullName,
    this.email,
    this.phone,
    this.enabled = true,
    this.storeId,
    this.storeName,
    this.avatarUrl,
  });

  final int id;
  final String username;
  final Role role;
  final String? fullName;
  final String? email;
  final String? phone;

  /// `false` = tài khoản đã bị khoá, không đăng nhập được.
  final bool enabled;
  final int? storeId;
  final String? storeName;

  /// Ảnh đại diện; `null` = hiện chữ cái đầu.
  final String? avatarUrl;

  String get displayName => (fullName ?? '').trim().isEmpty ? username : fullName!.trim();

  Member copyWith({bool? enabled}) => Member(
        id: id,
        username: username,
        role: role,
        fullName: fullName,
        email: email,
        phone: phone,
        enabled: enabled ?? this.enabled,
        storeId: storeId,
        storeName: storeName,
        avatarUrl: avatarUrl,
      );

  @override
  List<Object?> get props => [id, username, role, fullName, email, phone, enabled, storeId, storeName, avatarUrl];
}

/// Dữ liệu tạo tài khoản quản lý / nhân viên.
class NewMember extends Equatable {
  const NewMember({
    required this.username,
    required this.password,
    required this.fullName,
    required this.role,
    this.email,
    this.phone,
  });

  final String username;
  final String password;
  final String fullName;
  final Role role;
  final String? email;
  final String? phone;

  Map<String, dynamic> toJson() => {
        'username': username.trim(),
        'password': password,
        'fullName': fullName.trim(),
        'role': role.value,
        if ((email ?? '').trim().isNotEmpty) 'email': email!.trim(),
        if ((phone ?? '').trim().isNotEmpty) 'phone': phone!.trim(),
      };

  @override
  List<Object?> get props => [username, password, fullName, role, email, phone];
}
