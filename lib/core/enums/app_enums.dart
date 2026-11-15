import 'package:collection/collection.dart';

/// Enum dùng chung, khớp với các enum phía BE (`constant/`).

/// Vai trò tài khoản — khớp `constant/Role` của BE.
///
/// - [admin]: xét duyệt cửa hàng, quản lý tài khoản và danh mục; chỉ xem dữ liệu cửa hàng.
/// - [storeOwner]: chủ cửa hàng (đăng ký cửa hàng, chờ admin duyệt), tạo quản lý và nhân viên.
/// - [storeManager]: quản lý cửa hàng, đủ quyền vận hành cửa hàng.
/// - [staff]: nhân viên — khách hàng, tạo đơn, quản lý sản phẩm nhưng không được xoá.
/// - [user]: khách mua hàng (tự đăng ký).
enum Role {
  admin(value: 'ADMIN'),
  storeOwner(value: 'STORE_OWNER'),
  storeManager(value: 'STORE_MANAGER'),
  staff(value: 'STAFF'),
  user(value: 'USER'),
  unknown(value: null);

  final String? value;

  const Role({required this.value});

  static Role fromString(String? value) {
    return Role.values.firstWhere(
      (e) => e.value == value,
      orElse: () => Role.unknown,
    );
  }
}

extension RoleExtensions on Role {
  bool get isAdmin => this == Role.admin;

  /// Khách mua hàng (vai trò USER).
  bool get isCustomer => this == Role.user;

  /// Làm việc trong một cửa hàng: chủ, quản lý, nhân viên.
  bool get isStoreRole =>
      this == Role.storeOwner || this == Role.storeManager || this == Role.staff;

  /// Chủ hoặc quản lý: xoá dữ liệu, xem báo cáo, quản lý nhà cung cấp / khuyến mãi / nhân sự.
  bool get isStoreManager => this == Role.storeOwner || this == Role.storeManager;

  /// Nhân viên chỉ được tạo/sửa sản phẩm, còn xoá chỉ dành cho chủ và quản lý.
  bool get canDelete => isStoreManager;

  /// Chủ và quản lý xem báo cáo của cửa hàng; admin xem toàn hệ thống.
  bool get canViewReports => isStoreManager || isAdmin;

  /// Tạo tài khoản quản lý (chỉ chủ) và nhân viên (chủ, quản lý).
  bool get canManageMembers => isStoreManager;

  /// Nhãn tiếng Việt của vai trò.
  String get label => switch (this) {
        Role.admin => 'Quản trị viên',
        Role.storeOwner => 'Chủ cửa hàng',
        Role.storeManager => 'Quản lý',
        Role.staff => 'Nhân viên',
        Role.user => 'Khách hàng',
        Role.unknown => 'Không rõ',
      };
}

/// Trạng thái xét duyệt hồ sơ cửa hàng — khớp `constant/ApprovalStatus` của BE.
enum ApprovalStatus {
  pending('PENDING'),
  approved('APPROVED'),
  rejected('REJECTED');

  const ApprovalStatus(this.value);

  final String value;

  /// BE bỏ trống trạng thái với cửa hàng tạo trước khi có luồng duyệt — coi như đã duyệt.
  static ApprovalStatus parse(String? raw) =>
      ApprovalStatus.values.firstWhereOrNull((e) => e.value == raw) ??
      ApprovalStatus.approved;

  String get label => switch (this) {
        ApprovalStatus.pending => 'Chờ duyệt',
        ApprovalStatus.approved => 'Đã duyệt',
        ApprovalStatus.rejected => 'Bị từ chối',
      };
}

/// Loại thông báo — khớp `constant/NotificationType` của BE.
enum NotificationType {
  /// Gửi cho chủ, quản lý và nhân viên của cửa hàng khi có đơn hàng mới.
  newOrder('NEW_ORDER'),
  orderPlaced('ORDER_PLACED'),
  orderConfirmed('ORDER_CONFIRMED'),
  orderCancelled('ORDER_CANCELLED'),
  orderCompleted('ORDER_COMPLETED'),

  /// Đơn đã giao cho đơn vị vận chuyển.
  orderShipping('ORDER_SHIPPING'),

  /// Cho chủ / quản lý: sản phẩm vừa bán xuống dưới mức cảnh báo tồn kho hoặc hết hàng.
  lowStock('LOW_STOCK'),

  /// Cho cửa hàng: khách gửi yêu cầu trả hàng.
  returnRequested('RETURN_REQUESTED'),

  /// Cho khách: yêu cầu trả hàng được duyệt / bị từ chối / đã hoàn tiền.
  returnUpdated('RETURN_UPDATED'),

  /// Cho cửa hàng: khách vừa viết đánh giá mới.
  reviewNew('REVIEW_NEW'),

  /// Cho khách: cửa hàng trả lời đánh giá.
  reviewReplied('REVIEW_REPLIED'),

  /// Cho khách đã thả tim: sản phẩm hết hàng vừa có lại.
  backInStock('BACK_IN_STOCK'),

  /// Cho khách đã thả tim: sản phẩm vừa được giảm giá.
  priceDrop('PRICE_DROP'),

  /// Cho khách theo dõi cửa hàng: cửa hàng có sản phẩm mới.
  newProduct('NEW_PRODUCT'),

  /// Cho cửa hàng: khách hỏi về một sản phẩm.
  questionNew('QUESTION_NEW'),

  /// Cho khách: cửa hàng trả lời câu hỏi của mình.
  questionAnswered('QUESTION_ANSWERED'),

  /// Cho khách: vừa lên hạng thành viên.
  tierUp('TIER_UP'),

  /// Cho khách: còn hàng trong giỏ đã lâu chưa đặt.
  cartReminder('CART_REMINDER'),

  /// Cho chủ và quản lý: ADMIN đình chỉ / mở lại cửa hàng.
  storeSuspended('STORE_SUSPENDED'),
  storeReinstated('STORE_REINSTATED'),

  /// Cho ADMIN: khách báo cáo sản phẩm vi phạm; cho khách: báo cáo đã được chốt.
  productReported('PRODUCT_REPORTED'),
  reportHandled('REPORT_HANDLED'),

  /// Cho khách: đơn đang giao đã lâu — nhắc bấm "Đã nhận hàng" trước khi đơn tự hoàn thành.
  orderDeliveryCheck('ORDER_DELIVERY_CHECK'),

  /// Cho khách: nhận xu giới thiệu bạn bè (người mời và người được mời).
  referralReward('REFERRAL_REWARD'),

  /// Cho khách: cửa hàng đã mua gửi ưu đãi / mã giảm giá cho nhóm khách.
  storeOffer('STORE_OFFER'),

  /// Cho cửa hàng: có đơn chờ xác nhận quá lâu (gộp theo cửa hàng).
  orderPendingReminder('ORDER_PENDING_REMINDER'),
  paymentSuccess('PAYMENT_SUCCESS'),
  paymentFailed('PAYMENT_FAILED'),

  /// Gửi cho ADMIN khi có cửa hàng đăng ký (hoặc gửi lại hồ sơ) cần duyệt.
  storeRegistered('STORE_REGISTERED'),
  storeApproved('STORE_APPROVED'),
  storeRejected('STORE_REJECTED'),
  other('');

  const NotificationType(this.value);

  final String value;

  static NotificationType parse(String? raw) =>
      NotificationType.values.firstWhereOrNull((e) => e.value == raw) ??
      NotificationType.other;
}

/// Phía của một người trong cuộc trò chuyện — khớp `constant/ChatSide` của BE.
enum ChatSide {
  customer('CUSTOMER'),
  store('STORE');

  const ChatSide(this.value);

  final String value;

  static ChatSide parse(String? raw) =>
      ChatSide.values.firstWhereOrNull((e) => e.value == raw) ?? ChatSide.customer;
}
