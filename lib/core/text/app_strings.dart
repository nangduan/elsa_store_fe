/// Chuỗi dùng chung toàn app.
///
/// Câu chữ của các màn mới nằm trong `core/text`; màn hình chỉ tham chiếu hằng
/// số nên đổi cách xưng hô, thuật ngữ chỉ cần sửa một chỗ.
abstract final class AppStrings {
  static const appName = 'Elsa Store';
  static const appTagline = 'Thời trang · Mua sắm nhanh gọn';

  // Hành động
  static const save = 'Lưu';
  static const cancel = 'Huỷ';
  static const confirm = 'Xác nhận';
  static const delete = 'Xoá';
  static const edit = 'Sửa';
  static const add = 'Thêm';
  static const close = 'Đóng';
  static const retry = 'Thử lại';
  static const back = 'Quay lại';
  static const loadMore = 'Tải thêm';
  static const login = 'Đăng nhập';
  static const register = 'Đăng ký';
  static const logout = 'Đăng xuất';

  // Trạng thái chung
  static const loading = 'Đang tải…';
  static const processing = 'Đang xử lý…';
  static const errorTitle = 'Không tải được dữ liệu';
  static const emptyTitle = 'Chưa có dữ liệu';

  // Hộp thoại
  static const logoutTitle = 'Đăng xuất?';
  static const logoutMessage = 'Bạn có chắc chắn muốn đăng xuất không?';
}
