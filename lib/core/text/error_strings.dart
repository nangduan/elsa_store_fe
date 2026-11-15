/// Thông báo lỗi hiển thị cho người dùng, kèm bảng dịch thông báo tiếng Anh
/// mà BE trả trong trường `message`.
abstract final class ErrorStrings {
  static const serverUnreachable =
      'Không kết nối được máy chủ. Vui lòng thử lại sau ít phút.';
  static const offline =
      'Không có kết nối mạng. Kiểm tra Wi-Fi hoặc dữ liệu di động.';
  static const timeout = 'Máy chủ phản hồi quá lâu. Vui lòng thử lại.';
  static const cancelled = 'Yêu cầu đã bị huỷ.';
  static const unauthenticated =
      'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.';
  static const forbidden = 'Tài khoản không có quyền thực hiện thao tác này.';
  static const notFound = 'Không tìm thấy dữ liệu yêu cầu.';
  static const badRequest = 'Yêu cầu không hợp lệ.';
  static const server = 'Máy chủ gặp sự cố. Vui lòng thử lại sau.';
  static const badResponse = 'Dữ liệu máy chủ trả về không hợp lệ.';
  static const unknown = 'Đã có lỗi xảy ra. Vui lòng thử lại.';
  static const wrongCredentials = 'Sai tên đăng nhập hoặc mật khẩu.';
  static const fileTooLarge = 'Ảnh quá lớn. Hãy chọn ảnh dung lượng nhỏ hơn.';
  static const usernameTaken = 'Tên đăng nhập hoặc email đã tồn tại.';

  /// Mẫu thông báo BE (so khớp không phân biệt hoa thường) → câu tiếng Việt.
  static const List<(String, String)> _known = [
    ('Incorrect account or password', wrongCredentials),
    ('Unauthenticated', unauthenticated),
    ('You do not have permission', forbidden),
    ('Account existed with username', usernameTaken),
    ('Upload failed', 'Tải ảnh lên thất bại. Vui lòng thử lại.'),
    ('File quá lớn', fileTooLarge),
    ('Store is not approved yet', 'Cửa hàng chưa được duyệt nên chưa thực hiện được thao tác này.'),
    ('Admin can only view this data', 'Quản trị viên chỉ được xem dữ liệu này.'),
    ('Registration is not waiting for review', 'Hồ sơ này không còn ở trạng thái chờ duyệt.'),
    ('Registration has already been approved', 'Hồ sơ đã được duyệt, không thể sửa hoặc gửi lại.'),
    ('does not belong to any store', 'Tài khoản này chưa thuộc cửa hàng nào.'),
    ('Store not found for this account', 'Không tìm thấy cửa hàng của tài khoản này.'),
    ('Account is locked', 'Tài khoản đã bị khoá. Vui lòng liên hệ quản lý cửa hàng hoặc quản trị viên.'),
    ('Account existed with email', 'Email này đã được sử dụng cho tài khoản khác.'),
    ('Admin accounts cannot', 'Không thể thao tác với tài khoản quản trị.'),
    ('A customer with this phone already exists', 'Số điện thoại này đã có trong danh sách khách hàng.'),
    ('An order can only contain products from one store', 'Mỗi đơn hàng chỉ gồm sản phẩm của một cửa hàng. Hãy đặt riêng cho từng cửa hàng.'),
    ('Only the store owner can', 'Chỉ chủ cửa hàng mới có quyền này.'),
    ('Only ADMIN can', 'Chỉ quản trị viên mới có quyền này.'),
    ('Only customer accounts can be deleted', 'Chỉ xoá được tài khoản khách hàng; hãy khoá tài khoản thay vì xoá.'),
    ('Only the account holder', 'Chỉ chủ tài khoản mới sửa được thông tin này.'),
    ('Customers with an account cannot be deleted', 'Khách hàng đã có tài khoản nên không thể xoá.'),
    ('Customers with orders cannot be deleted', 'Khách hàng đã có đơn hàng nên không thể xoá.'),
    ('belongs to another store', 'Dữ liệu này thuộc cửa hàng khác.'),
    ('belong to another store', 'Dữ liệu này thuộc cửa hàng khác.'),
    ('must belong to the same store', 'Sản phẩm và khuyến mãi phải cùng một cửa hàng.'),
    ('Store is not open', 'Cửa hàng chưa mở bán.'),
    ('Product is not available', 'Sản phẩm hiện không được bán.'),
    ('Product does not belong to any store', 'Sản phẩm chưa thuộc cửa hàng nào.'),
    ('items: must not be empty', 'Đơn hàng chưa có sản phẩm nào.'),
    ('quantity: must be greater than 0', 'Số lượng phải lớn hơn 0.'),
    ('role must be STORE_MANAGER or STAFF', 'Vai trò chỉ được là quản lý hoặc nhân viên.'),
    ('from must not be after to', 'Ngày bắt đầu không được sau ngày kết thúc.'),
    ('fullName: must not be blank', 'Họ tên không được để trống.'),
    ('phone: must not be blank', 'Số điện thoại không được để trống.'),
    ('password: must not be blank', 'Mật khẩu không được để trống.'),
    ('AI assistant is unavailable', 'Trợ lý AI hiện chưa dùng được. Vui lòng thử lại sau.'),
    ('Too many AI requests', 'Bạn hỏi trợ lý hơi nhiều. Vui lòng thử lại sau ít phút.'),
    ('AI model is overloaded', 'Trợ lý AI đang quá tải. Vui lòng thử lại sau ít phút.'),
    ('AI quota exceeded', 'Trợ lý AI đã hết lượt dùng hôm nay. Vui lòng thử lại sau.'),
    ("The customer hasn't written anything yet", 'Khách chưa nhắn tin nào để trợ lý soạn trả lời.'),
    ('cannot be attached to this conversation', 'Sản phẩm này không đính kèm được vào cuộc trò chuyện.'),
    ('Data is in use or already exists', 'Dữ liệu đang được sử dụng ở nơi khác hoặc đã tồn tại.'),
    ('Data was changed by someone else', 'Dữ liệu vừa được người khác thay đổi. Vui lòng thử lại.'),
    ('Too many failed login attempts', 'Bạn đã nhập sai quá nhiều lần. Vui lòng thử lại sau 15 phút.'),
    ('Current password is incorrect', 'Mật khẩu hiện tại không đúng.'),
    ('New password must be different', 'Mật khẩu mới phải khác mật khẩu hiện tại.'),
    ('This order status change is not allowed', 'Không thể chuyển đơn hàng sang trạng thái này.'),
    ('Invalid coupon code', 'Mã giảm giá không tồn tại.'),
    ('Coupon code has expired', 'Mã giảm giá đã hết hạn hoặc đang tạm dừng.'),
    ('Coupon code is not active yet', 'Mã giảm giá chưa đến ngày áp dụng.'),
    ('Coupon does not apply to these products', 'Mã giảm giá không áp dụng cho sản phẩm trong đơn.'),
    ('Free-shipping coupons are not supported', 'Mã miễn phí vận chuyển chưa được hỗ trợ.'),
    ('Coupon code already exists', 'Mã giảm giá này đã có trong cửa hàng.'),
    ('Order has been cancelled', 'Đơn hàng đã bị huỷ.'),
    ('Order has already been paid', 'Đơn hàng đã được thanh toán.'),
    ('too small for online payment', 'Đơn dưới 5.000đ không thanh toán qua VNPay được.'),
    ('Invalid VNPay signature', 'Kết quả thanh toán không hợp lệ hoặc đã bị chỉnh sửa.'),
    ('Invalid payment amount', 'Số tiền thanh toán không khớp với đơn hàng.'),
    ('Only JPEG, PNG, WEBP or GIF', 'Chỉ tải lên được ảnh JPG, PNG, WEBP hoặc GIF.'),
    ('Too many items in one order', 'Đơn hàng có quá nhiều sản phẩm.'),
    ('Too many saved addresses', 'Sổ địa chỉ đã đầy (tối đa 20 địa chỉ).'),
    ('Too many products in one promotion', 'Khuyến mãi có quá nhiều sản phẩm.'),
    ('parentId: must be a category of your store', 'Chỉ chọn được danh mục cha của chính cửa hàng.'),
    ('categoryId: must be a category of your store', 'Hãy chọn danh mục của cửa hàng mình (Thêm → Danh mục sản phẩm).'),
    ('parentId: must be a top-level category', 'Chỉ chọn được danh mục cha (tầng 1) — danh mục chỉ có 2 tầng.'),
    ('parentId: a category cannot be its own parent', 'Danh mục không thể là cha của chính nó.'),
    ('Category has subcategories so it must stay top-level', 'Danh mục đang có danh mục con nên phải là danh mục cha.'),
    ('name: already exists at this level', 'Đã có danh mục cùng tên ở cấp này.'),
    ('Delete or move its subcategories first', 'Hãy xoá hoặc chuyển các danh mục con trước khi xoá danh mục cha.'),
    ('Category is used by', 'Danh mục đang có sản phẩm — chuyển sản phẩm sang danh mục khác trước khi xoá.'),
    ('Cart has products from another store', 'Giỏ đang có hàng của cửa hàng khác. Xoá giỏ hiện tại rồi thử lại.'),
    ('An offer was already sent to this segment', 'Nhóm này đã nhận ưu đãi trong 24 giờ qua. Hãy gửi lại vào ngày mai.'),
    ('No customer with an account in this segment', 'Nhóm này chưa có khách nào có tài khoản để nhận ưu đãi.'),
    ('promotionId: must be a running coupon of your store', 'Chỉ gửi kèm được mã giảm giá đang chạy của cửa hàng.'),
    ('Cart can only contain products from one store', 'Giỏ hàng chỉ chứa sản phẩm của một cửa hàng. Hãy đặt hoặc xoá giỏ hiện tại trước.'),
    ('Malformed request body', 'Dữ liệu gửi lên không đúng định dạng.'),
    ('is not supported here', 'Thao tác này không được hỗ trợ.'),
    ('type: must be 1 (amount) or 2 (percent)', 'Loại khuyến mãi chỉ là giảm tiền hoặc giảm phần trăm.'),
    ('value: must be at most 100 percent', 'Giảm theo phần trăm tối đa 100%.'),
    ('Purchase order is no longer a draft', 'Phiếu nhập đã nhập kho hoặc đã huỷ nên không thay đổi được nữa.'),
    ('Purchase order has no items', 'Phiếu nhập chưa có sản phẩm nào.'),
    ('Each product variant can appear only once', 'Mỗi sản phẩm chỉ được có một dòng trên phiếu nhập.'),
    ('Nothing to update', 'Chưa có thay đổi nào để lưu.'),
    ('Enter the stock quantity to start tracking', 'Nhập số lượng hiện có để bắt đầu theo dõi kho.'),
    ('Inventory cannot be moved to another variant', 'Không thể chuyển tồn kho sang phân loại khác.'),
    ('Inventory already exists for this variant', 'Phân loại này đã được theo dõi kho.'),
    ('PurchaseOrder not found', 'Không tìm thấy phiếu nhập.'),
    ('Reset code is invalid or has expired', 'Mã xác nhận không đúng hoặc đã hết hạn.'),
    ('Too many password reset requests', 'Bạn yêu cầu mã quá nhiều lần. Vui lòng thử lại sau.'),
    ('Only customers who received this product can review it', 'Chỉ khách đã nhận sản phẩm này mới đánh giá được.'),
    ('rating: must be between 1 and 5', 'Số sao từ 1 đến 5.'),
    ('Too many unanswered questions', 'Bạn đã có 3 câu hỏi chờ cửa hàng trả lời cho sản phẩm này.'),
    ('Only customers can ask questions', 'Chỉ tài khoản khách mới đặt câu hỏi được.'),
    ('You already reported this product', 'Bạn đã báo cáo sản phẩm này, Elsa Store đang xem xét.'),
    ('Only customers can report products', 'Chỉ tài khoản khách mới báo cáo vi phạm được.'),
    ('Too many quick replies', 'Đã đủ 30 câu trả lời nhanh — xoá bớt mẫu cũ rồi thêm.'),
    ('Too many banners', 'Đã đủ 20 banner — xoá bớt banner cũ rồi thêm.'),
    ('linkValue: search keyword is required', 'Nhập từ khoá tìm kiếm cho banner.'),
    ('linkValue: must be an id', 'Mã liên kết phải là số.'),
    ('endsAt must be after startsAt', 'Thời gian kết thúc phải sau thời gian bắt đầu.'),
    ('Already checked in today', 'Hôm nay bạn đã điểm danh rồi, quay lại vào ngày mai nhé.'),
    ('Referral code is invalid', 'Mã giới thiệu không đúng. Kiểm tra lại với bạn bè nhé.'),
    ('Referral code can no longer be added',
        'Chỉ nhập được mã giới thiệu trong 7 ngày đầu, trước khi có đơn hoàn thành.'),
    ('You still have orders in progress', 'Bạn còn đơn hàng đang xử lý. Hãy chờ đơn hoàn thành hoặc huỷ đơn rồi xoá tài khoản.'),
    ('not found', notFound),
  ];

  static const Map<String, String> _fieldLabels = {
    'username': 'Tên đăng nhập',
    'password': 'Mật khẩu',
    'email': 'Email',
    'phone': 'Số điện thoại',
    'fullName': 'Họ tên',
    'name': 'Tên',
    'description': 'Mô tả',
    'address': 'Địa chỉ',
    'basePrice': 'Giá gốc',
    'price': 'Giá',
    'quantity': 'Số lượng',
    'categoryId': 'Danh mục',
    'supplierId': 'Nhà cung cấp',
    'productId': 'Sản phẩm',
    'productVariantId': 'Phân loại sản phẩm',
    'identifier': 'Tên đăng nhập hoặc email',
    'code': 'Mã xác nhận',
    'unitPrice': 'Giá nhập',
    'minQuantity': 'Mức cảnh báo tồn kho',
    'costPrice': 'Giá vốn',
    'note': 'Ghi chú',
    'answer': 'Câu trả lời',
    'userId': 'Người dùng',
    'customerId': 'Khách hàng',
    'addressId': 'Địa chỉ giao hàng',
    'paymentMethod': 'Phương thức thanh toán',
    'items': 'Sản phẩm trong đơn',
    'token': 'Mã thiết bị',
    'question': 'Câu hỏi',
    'content': 'Nội dung tin nhắn',
    'storeId': 'Cửa hàng',
    'storeName': 'Tên cửa hàng',
    'ownerName': 'Tên người đại diện',
    'reason': 'Lý do',
    'role': 'Vai trò',
    'receiverName': 'Họ tên người nhận',
    'receiverPhone': 'Số điện thoại người nhận',
    'shippingAddress': 'Địa chỉ giao hàng',
    'couponCode': 'Mã giảm giá',
    'currentPassword': 'Mật khẩu hiện tại',
    'newPassword': 'Mật khẩu mới',
    'detail': 'Số nhà, tên đường',
    'type': 'Loại khuyến mãi',
    'value': 'Giá trị',
    'minOrderValue': 'Giá trị đơn tối thiểu',
    'status': 'Trạng thái',
    'orderId': 'Đơn hàng',
    'bankCode': 'Ngân hàng',
    'otp': 'Mã xác nhận',
    'carrier': 'Đơn vị vận chuyển',
    'trackingCode': 'Mã vận đơn',
    'referralCode': 'Mã giới thiệu',
  };

  /// Chuyển thông báo thô của BE thành câu tiếng Việt cho người dùng.
  static String translate(String? raw, {int? code, int? status}) {
    var message = (raw ?? '').trim();
    const unexpectedPrefix = 'Unexpected error:';
    if (message.startsWith(unexpectedPrefix)) {
      message = message.substring(unexpectedPrefix.length).trim();
    }
    if (message.isEmpty) return byStatus(status, code);

    final lower = message.toLowerCase();
    for (final (pattern, translated) in _known) {
      if (lower.contains(pattern.toLowerCase())) return translated;
    }
    if (code == 402) return _validation(message);
    if (_hasVietnameseLetters(message)) return message;
    if ((status ?? 0) >= 500) return server;
    return message;
  }

  static String byStatus(int? status, [int? code]) {
    if (status == 401 || code == 1001) return unauthenticated;
    if (status == 403 || code == 1002) return forbidden;
    if (status == 404) return notFound;
    if (status == 413) return fileTooLarge;
    if (status == 400) return badRequest;
    if ((status ?? 0) >= 500) return server;
    return unknown;
  }

  static String _validation(String message) {
    final separator = message.indexOf(':');
    if (separator <= 0) return message;
    final field = message.substring(0, separator).trim();
    final detail = message.substring(separator + 1).trim().toLowerCase();
    final label = _fieldLabels[field] ?? field;
    if (detail.contains('must not be')) return '$label không được để trống.';
    if (detail.contains('must match') || detail.contains('invalid')) {
      return '$label không đúng định dạng.';
    }
    if (detail.contains('greater than') || detail.contains('must be at least')) {
      return '$label chưa đạt giá trị tối thiểu.';
    }
    if (detail.contains('less than') || detail.contains('must be at most')) {
      return '$label vượt quá giá trị cho phép.';
    }
    return '$label không hợp lệ.';
  }

  static bool _hasVietnameseLetters(String text) =>
      RegExp(r'[àáảãạăằắẳẵặâầấẩẫậđèéẻẽẹêềếểễệìíỉĩịòóỏõọôồốổỗộơờớởỡợùúủũụưừứửữựỳýỷỹỵ]',
              caseSensitive: false)
          .hasMatch(text);
}
