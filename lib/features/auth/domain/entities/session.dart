import 'package:equatable/equatable.dart';

import '../../../../core/enums/app_enums.dart';
import '../../../store/domain/entities/store.dart';
import 'auth.dart';

/// Người đang đăng nhập. Token nằm riêng trong `TokenStorage`; ở đây chỉ là
/// hồ sơ tối thiểu mà `/auth/login` trả về.
class Session extends Equatable {
  const Session({
    required this.userId,
    required this.role,
    required this.username,
    this.fullName,
    this.store,
  });

  factory Session.fromAuth(AuthResponse auth) => Session(
        userId: auth.user?.id ?? 0,
        role: Role.fromString(auth.role?.toUpperCase()),
        username: auth.user?.username ?? '',
        fullName: auth.user?.fullName,
        store: auth.store,
      );

  final int userId;
  final Role role;
  final String username;
  final String? fullName;

  /// Cửa hàng của chủ / quản lý / nhân viên (kèm trạng thái duyệt); null với khách và admin.
  final Store? store;

  String get displayName =>
      (fullName ?? '').trim().isEmpty ? username : fullName!.trim();

  /// Chủ cửa hàng chưa được duyệt (đang chờ hoặc bị từ chối) — chỉ xem được màn trạng thái hồ sơ.
  bool get needsStoreApproval =>
      role == Role.storeOwner && !(store?.isApproved ?? false);

  Session copyWith({Store? store}) => Session(
        userId: userId,
        role: role,
        username: username,
        fullName: fullName,
        store: store ?? this.store,
      );

  @override
  List<Object?> get props => [userId, role, username, fullName, store];
}
