import 'package:equatable/equatable.dart';

import '../../../../core/enums/app_enums.dart';

/// Cửa hàng, đồng thời là hồ sơ đăng ký của chủ cửa hàng (chờ ADMIN duyệt).
class Store extends Equatable {
  const Store({
    required this.id,
    required this.name,
    this.description,
    this.imageUrl,
    this.ownerName,
    this.email,
    this.phone,
    this.address,
    this.approvalStatus = ApprovalStatus.approved,
    this.rejectionReason,
    this.submittedAt,
    this.reviewedAt,
    this.ownerUsername,
    this.shippingFee = 0,
    this.freeShippingThreshold,
    this.paused = false,
    this.pauseNote,
    this.ratingAverage,
    this.ratingCount = 0,
    this.productCount = 0,
    this.soldCount = 0,
    this.followerCount = 0,
    this.following,
    this.suspended = false,
    this.suspendReason,
    this.suspendedAt,
  });

  final int id;
  final String name;
  final String? description;
  final String? imageUrl;
  final String? ownerName;
  final String? email;
  final String? phone;
  final String? address;
  final ApprovalStatus approvalStatus;

  /// Lý do lần gửi gần nhất bị từ chối.
  final String? rejectionReason;
  final DateTime? submittedAt;
  final DateTime? reviewedAt;
  final String? ownerUsername;

  /// Phí giao mỗi đơn khách đặt; 0 = giao miễn phí.
  final double shippingFee;

  /// Đơn có tiền hàng từ mức này được miễn phí giao; `null` = không có mức miễn phí.
  final double? freeShippingThreshold;

  /// Tạm nghỉ bán (khách không đặt được đơn) và lời nhắn cho khách.
  final bool paused;
  final String? pauseNote;

  /// Trang cửa hàng công khai: điểm trung bình trên mọi sản phẩm (`null` khi chưa có đánh giá) và số đánh giá.
  final double? ratingAverage;
  final int ratingCount;

  /// Số sản phẩm đang bán, tổng số món đã giao xong.
  final int productCount;
  final int soldCount;

  /// Số khách đang theo dõi cửa hàng.
  final int followerCount;

  /// Khách đang xem có theo dõi không; `null` khi chưa đăng nhập hoặc không phải tài khoản khách.
  final bool? following;

  /// ADMIN đình chỉ cửa hàng (vi phạm): khách không thấy cửa hàng, không đặt đơn mới.
  final bool suspended;
  final String? suspendReason;
  final DateTime? suspendedAt;

  bool get chargesShipping => shippingFee > 0;

  bool get isApproved => approvalStatus == ApprovalStatus.approved;
  bool get isPending => approvalStatus == ApprovalStatus.pending;
  bool get isRejected => approvalStatus == ApprovalStatus.rejected;

  @override
  List<Object?> get props => [
        id,
        name,
        description,
        imageUrl,
        ownerName,
        email,
        phone,
        address,
        approvalStatus,
        rejectionReason,
        submittedAt,
        reviewedAt,
        ownerUsername,
        shippingFee,
        freeShippingThreshold,
        paused,
        pauseNote,
        ratingAverage,
        ratingCount,
        productCount,
        soldCount,
        followerCount,
        following,
        suspended,
        suspendReason,
        suspendedAt,
      ];
}

/// Thông tin cửa hàng khi đăng ký hoặc gửi lại hồ sơ.
class StoreDetails extends Equatable {
  const StoreDetails({
    required this.storeName,
    required this.ownerName,
    required this.email,
    required this.phone,
    required this.address,
    this.description = '',
  });

  final String storeName;
  final String ownerName;
  final String email;
  final String phone;
  final String address;
  final String description;

  Map<String, dynamic> toJson() => {
        'storeName': storeName.trim(),
        'ownerName': ownerName.trim(),
        'email': email.trim(),
        'phone': phone.trim(),
        'address': address.trim(),
        'description': description.trim(),
      };

  @override
  List<Object?> get props => [storeName, ownerName, email, phone, address, description];
}
