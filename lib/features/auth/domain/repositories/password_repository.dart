/// Kết quả gửi mã khôi phục — BE trả giống nhau dù tài khoản có tồn tại hay không.
class ResetCodeSent {
  const ResetCodeSent({this.resendAfterSeconds = 60, this.validMinutes = 10});

  final int resendAfterSeconds;
  final int validMinutes;
}

abstract interface class PasswordRepository {
  /// [identifier]: tên đăng nhập hoặc email.
  Future<ResetCodeSent> requestCode(String identifier);

  /// Kiểm mã 6 số (không tiêu mã).
  Future<void> verifyCode(String identifier, String code);

  /// Đặt mật khẩu mới bằng mã; mọi phiên cũ bị đăng xuất.
  Future<void> resetPassword(String identifier, String code, String newPassword);

  /// Đổi mật khẩu khi đang đăng nhập; lưu cặp token mới của máy này.
  Future<void> changePassword({required String currentPassword, required String newPassword});

  /// Khách xoá tài khoản của mình (nhập lại mật khẩu); xong thì mọi phiên hết hiệu lực — gọi đăng xuất trên máy.
  Future<void> deleteAccount(String password);
}
