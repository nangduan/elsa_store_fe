import '../../../../core/enums/app_enums.dart';
import '../../../../core/network/paged.dart';
import '../../../../core/utils/image_file_picker.dart';
import '../entities/store.dart';

abstract interface class StoreRepository {
  /// Đăng ký mở cửa hàng — công khai, chưa cần đăng nhập.
  Future<Store> register({
    required String username,
    required String password,
    required StoreDetails details,
  });

  /// Hồ sơ cửa hàng của chủ đang đăng nhập ở mọi trạng thái duyệt.
  Future<Store> myRegistration();

  Future<Store> resubmit(StoreDetails details);

  Future<Paged<Store>> registrations({
    ApprovalStatus? status,
    required int page,
    required int size,
  });

  Future<Store> registration(int id);

  Future<Store> approve(int id);

  Future<Store> reject(int id, String reason);

  /// ADMIN đình chỉ cửa hàng đã duyệt kèm lý do / mở lại.
  Future<Store> suspend(int id, String reason);

  Future<Store> reinstate(int id);

  /// Cửa hàng của chủ / quản lý / nhân viên đang đăng nhập.
  Future<Store> myStore();

  /// Trang cửa hàng công khai cho khách.
  Future<Store> publicStore(int id);

  /// Theo dõi ([follow] = true) hoặc bỏ theo dõi; trả trang cửa hàng đã cập nhật.
  Future<Store> setFollowing(int id, {required bool follow});

  /// Cửa hàng khách đang theo dõi.
  Future<Paged<Store>> following({required int page, required int size});

  Future<Store> updateMyStore({
    required String name,
    String? description,
    String? email,
    String? phone,
    String? address,
  });

  /// Bật / tắt tạm nghỉ bán; [note] là lời nhắn cho khách.
  Future<Store> updatePause({required bool paused, String? note});

  /// Phí giao hàng; [shippingFee] 0 = giao miễn phí, [freeShippingThreshold] `null` = không có mức miễn phí.
  Future<Store> updateShipping({required double shippingFee, double? freeShippingThreshold});

  /// Đổi ảnh đại diện (logo) cửa hàng của người gọi.
  Future<Store> updateImage(PickedImage image);

  Future<Store> removeImage();
}
