import '../../data/models/login_request.dart';
import '../../data/models/register_request.dart';
import '../entities/auth.dart';
import '../entities/session.dart';

abstract class AuthRepository {
  Future<AuthResponse> login(LoginRequest request);

  /// Đăng xuất: gọi BE (bỏ qua lỗi mạng/token hết hạn) rồi luôn xoá phiên trên máy.
  Future<void> logout({void Function()? onSuccess});

  Future<void> register(RegisterRequest request);

  /// Khôi phục phiên đã lưu khi mở lại app; `null` nếu chưa đăng nhập hoặc
  /// refresh token đã hết hạn.
  Future<Session?> restoreSession();

  /// Lưu lại hồ sơ phiên khi đổi (ví dụ trạng thái duyệt cửa hàng vừa cập nhật).
  Future<void> saveSession(Session session);
}
