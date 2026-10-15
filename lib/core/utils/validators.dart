/// Kiểm tra dữ liệu nhập ở form. Mỗi hàm trả `null` khi hợp lệ, ngược lại là câu báo lỗi tiếng Việt.
abstract final class Validators {
  static String? required(String? value, [String label = 'Trường này']) =>
      (value ?? '').trim().isEmpty ? '$label không được để trống' : null;

  static String? minLength(String? value, int min, [String label = 'Trường này']) {
    final text = value ?? '';
    if (text.trim().isEmpty) return '$label không được để trống';
    return text.length < min ? '$label phải có ít nhất $min ký tự' : null;
  }

  static String? email(String? value, {bool optional = false}) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return optional ? null : 'Email không được để trống';
    final valid = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(text);
    return valid ? null : 'Email không đúng định dạng';
  }

  /// Số điện thoại Việt Nam: 10 chữ số, bắt đầu bằng 0.
  static String? phone(String? value, {bool optional = false}) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return optional ? null : 'Số điện thoại không được để trống';
    return RegExp(r'^0\d{9}$').hasMatch(text)
        ? null
        : 'Số điện thoại gồm 10 chữ số, bắt đầu bằng 0';
  }

  static String? username(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return 'Tên đăng nhập không được để trống';
    return text.length < 6 ? 'Tên đăng nhập phải có ít nhất 6 ký tự' : null;
  }

  static String? password(String? value) => minLength(value, 6, 'Mật khẩu');

  /// Số nguyên không âm (số lượng, mức tồn tối thiểu); [max] chặn số nhập nhầm quá lớn.
  static String? wholeNumber(String? value, String label, {bool optional = false, int max = 1000000}) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return optional ? null : '$label không được để trống';
    final number = int.tryParse(text);
    if (number == null || number < 0) return '$label phải là số nguyên không âm';
    return number > max ? '$label tối đa $max' : null;
  }

  /// Số tiền (đồng) không âm, chỉ chữ số.
  static String? money(String? value, String label, {bool optional = false}) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return optional ? null : '$label không được để trống';
    final number = int.tryParse(text);
    if (number == null || number < 0) return '$label phải là số tiền hợp lệ';
    return number > 10000000000 ? '$label quá lớn' : null;
  }

  static String? confirmPassword(String? value, String original) {
    if ((value ?? '').isEmpty) return 'Vui lòng nhập lại mật khẩu';
    return value == original ? null : 'Mật khẩu nhập lại không khớp';
  }
}
