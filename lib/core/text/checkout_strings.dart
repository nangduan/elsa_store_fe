import '../utils/formatters.dart';

/// Chuỗi cho giỏ hàng, đặt hàng, sổ địa chỉ và thanh toán.
abstract final class CheckoutStrings {
  static const checkoutTitle = 'Đặt hàng';
  static const shippingTo = 'Giao tới';
  static const noAddress = 'Chưa có địa chỉ giao hàng';
  static const addAddress = 'Thêm địa chỉ';
  static const changeAddress = 'Đổi';
  static const products = 'Sản phẩm';
  static const note = 'Ghi chú cho cửa hàng';
  static const noteHint = 'Ví dụ: giao giờ hành chính';
  static const coupon = 'Mã giảm giá';
  static const couponHint = 'Nhập mã';
  static const apply = 'Áp dụng';
  static const remove = 'Bỏ mã';
  static const chooseCoupon = 'Chọn mã';
  static const noCoupons = 'Cửa hàng chưa có mã giảm giá nào đang chạy.';
  static String couponApplied(String code) => 'Đã áp dụng mã $code';
  static const paymentMethod = 'Phương thức thanh toán';
  static const cod = 'Thanh toán khi nhận hàng';
  static const codHint = 'Trả tiền mặt cho người giao hàng';
  static const vnpay = 'Thanh toán qua VNPay';
  static const vnpayHint = 'Thẻ ATM, Internet Banking, ví điện tử';
  static const mockCard = 'Thẻ giả lập (demo)';
  static const mockCardHint = 'Ngân hàng mô phỏng, kết quả theo kịch bản đang đặt';
  static const mockPendingHint =
      'Ngân hàng chưa trả lời kịp. Đơn và hàng vẫn được giữ, hệ thống sẽ tự cập nhật khi có kết quả.';
  static const mockFailedHint = 'Đơn đã được huỷ và hàng đã trả lại kho. Bạn có thể đặt lại.';
  static String methodLabel(String? code) => switch (code) {
    'VNPAY' => vnpay,
    'MOCK' => mockCard,
    _ => cod,
  };
  static const subtotalOriginal = 'Tổng tiền hàng';
  static const productDiscount = 'Giảm giá sản phẩm';
  static const orderDiscount = 'Giảm giá đơn hàng';
  static const total = 'Tổng thanh toán';
  static const shippingFee = 'Phí giao hàng';
  static const freeShipping = 'Miễn phí';
  static String moreForFreeShipping(String amount) => 'Mua thêm $amount để được miễn phí giao hàng';

  /// Một dòng chính sách giao hàng ở trang sản phẩm.
  static String shippingPolicy(double fee, double? freeFrom) {
    if (fee <= 0) return 'Miễn phí giao hàng';
    final base = 'Phí giao ${Fmt.money(fee)}';
    return freeFrom == null ? base : '$base · miễn phí cho đơn từ ${Fmt.money(freeFrom)}';
  }

  static const placeOrder = 'Đặt hàng';
  static const placingOrder = 'Đang đặt hàng…';
  static const stockProblem = 'Có sản phẩm vượt số lượng còn lại. Hãy giảm số lượng trước khi đặt.';
  static String onlyLeft(int n) => n <= 0 ? 'Đã hết hàng' : 'Chỉ còn $n';
  static const soldOut = 'Hết hàng';
  static const unavailable = 'Ngừng bán';
  static const needAddress = 'Hãy thêm địa chỉ giao hàng trước khi đặt.';

  // Sổ địa chỉ
  static const addressBook = 'Sổ địa chỉ';
  static const newAddress = 'Địa chỉ mới';
  static const editAddress = 'Sửa địa chỉ';
  static const receiverName = 'Họ tên người nhận';
  static const receiverPhone = 'Số điện thoại';
  static const province = 'Tỉnh / thành phố';
  static const district = 'Quận / huyện';
  static const ward = 'Phường / xã';
  static const detail = 'Số nhà, tên đường';
  static const setDefault = 'Đặt làm địa chỉ mặc định';
  static const defaultLabel = 'Mặc định';
  static const saveAddress = 'Lưu địa chỉ';
  static const addressSaved = 'Đã lưu địa chỉ';
  static const deleteAddress = 'Xoá địa chỉ';
  static const deleteAddressConfirm = 'Địa chỉ này sẽ bị xoá khỏi sổ địa chỉ. Các đơn đã đặt không bị ảnh hưởng.';
  static const addressDeleted = 'Đã xoá địa chỉ';
  static const emptyAddressBook = 'Chưa có địa chỉ nào';
  static const emptyAddressBookHint = 'Thêm địa chỉ để đặt hàng nhanh hơn.';
  static const required = 'Không được để trống';
  static const invalidPhone = 'Số điện thoại không hợp lệ';

  // Thanh toán
  static const vnpayTitle = 'Thanh toán VNPay';
  static const vnpayOpenedInBrowser =
      'Trang thanh toán VNPay đã mở ở tab mới. Thanh toán xong hãy quay lại đây và bấm kiểm tra.';
  static const checkPayment = 'Tôi đã thanh toán — kiểm tra';
  static const cancelPayment = 'Để sau';
  static const confirmingPayment = 'Đang xác nhận thanh toán…';
  static const orderPlaced = 'Đặt hàng thành công';
  static const paymentSuccess = 'Thanh toán thành công';
  static const paymentPending = 'Đơn đã được tạo — chưa thanh toán';
  static const paymentFailed = 'Thanh toán chưa thành công';
  static const codPlacedHint = 'Cửa hàng sẽ xác nhận đơn và liên hệ giao hàng. Bạn trả tiền khi nhận hàng.';
  static const paidHint = 'Cửa hàng đã nhận được tiền và sẽ chuẩn bị giao hàng.';
  static const unpaidHint = 'Đơn hàng vẫn được giữ. Bạn có thể thanh toán lại trong mục Đơn hàng.';
  static const payAgain = 'Thanh toán lại';
  static const viewOrder = 'Xem đơn hàng';
  static const continueShopping = 'Tiếp tục mua sắm';
  static const orderCode = 'Mã đơn';
  static const amount = 'Số tiền';

  // Giỏ hàng
  static const cartTitle = 'Giỏ hàng';
  static const cartEmpty = 'Giỏ hàng đang trống';
  static const cartEmptyHint = 'Thêm vài món đồ bạn thích rồi quay lại đặt hàng nhé.';
  static const cartProblems =
      'Một số sản phẩm đã hết hàng hoặc ngừng bán. Bỏ chúng khỏi giỏ hoặc giảm số lượng để đặt hàng.';
  static const checkoutAll = 'Đặt hàng';
  static const removeItem = 'Bỏ khỏi giỏ';
  static const clearCart = 'Xoá giỏ hàng';
  static const clearCartConfirm = 'Mọi sản phẩm trong giỏ sẽ bị xoá.';
  static String fromStore(String store) => 'Cửa hàng $store';
  static const addedToCart = 'Đã thêm vào giỏ hàng';
}
