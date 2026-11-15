// Test hợp đồng app <-> BE: dựng đồ thị DI thật của app, gọi BE đang chạy qua đúng các repository / API mà màn hình dùng.
// Bắt các lỗi mà test đơn vị không thấy: gửi sai định dạng (JSON / multipart), sai tên trường, đọc sai phản hồi.
//
// Mặc định bỏ qua. Chạy với một BE thử (CSDL rỗng, có tài khoản admin123 / admin123):
//   flutter test test/contract --dart-define=ELSA_CONTRACT=true --dart-define=API_BASE_URL=http://localhost:18080/elsa-store/api
// Mỗi lần chạy tạo cửa hàng, khách, đơn mới (tên có hậu tố thời gian) nên chạy lại nhiều lần được.

import 'dart:convert';
import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_skeleton/core/di/injector.dart';
import 'package:flutter_skeleton/core/utils/image_file_picker.dart';
import 'package:flutter_skeleton/core/enums/app_enums.dart';
import 'package:flutter_skeleton/features/admin/data/models/category_request.dart';
import 'package:flutter_skeleton/features/admin/data/models/product_request.dart';
import 'package:flutter_skeleton/features/admin/data/models/product_response.dart';
import 'package:flutter_skeleton/features/admin/data/models/product_variant_request.dart';
import 'package:flutter_skeleton/features/admin/data/models/supplier_request.dart';
import 'package:flutter_skeleton/features/admin/domain/repositories/category_repository.dart';
import 'package:flutter_skeleton/features/admin/domain/repositories/product_repository.dart' as admin;
import 'package:flutter_skeleton/features/admin/domain/repositories/product_variant_repository.dart';
import 'package:flutter_skeleton/features/admin/domain/repositories/supplier_repository.dart';
import 'package:flutter_skeleton/features/auth/data/models/login_request.dart';
import 'package:flutter_skeleton/features/auth/data/models/register_request.dart';
import 'package:flutter_skeleton/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter_skeleton/features/auth/domain/repositories/password_repository.dart';
import 'package:flutter_skeleton/features/cart/domain/repositories/cart_repository.dart';
import 'package:flutter_skeleton/features/chat/domain/repositories/chat_repository.dart';
import 'package:flutter_skeleton/features/chat/quick_replies.dart';
import 'package:flutter_skeleton/features/checkout/domain/entities/checkout.dart';
import 'package:flutter_skeleton/features/checkout/domain/repositories/checkout_repository.dart';
import 'package:flutter_skeleton/core/network/app_exception.dart';
import 'package:flutter_skeleton/features/admin/data/product_import.dart';
import 'package:flutter_skeleton/features/ai/domain/repositories/ai_repository.dart';
import 'package:flutter_skeleton/features/coins/coin_wallet.dart';
import 'package:flutter_skeleton/features/referral/referral.dart';
import 'package:flutter_skeleton/features/customer/data/datasources/customer_api.dart';
import 'package:flutter_skeleton/features/customer/domain/entities/customer.dart';
import 'package:flutter_skeleton/features/customer/presentation/customer_segments_screen.dart';
import 'package:flutter_skeleton/features/customer/domain/repositories/customer_repository.dart';
import 'package:flutter_skeleton/features/home/data/banners_data.dart';
import 'package:flutter_skeleton/features/home/data/highlights_data.dart';
import 'package:flutter_skeleton/features/inventory/domain/entities/inventory.dart';
import 'package:flutter_skeleton/features/inventory/domain/repositories/inventory_repository.dart';
import 'package:flutter_skeleton/features/member/domain/entities/member.dart';
import 'package:flutter_skeleton/features/member/domain/repositories/member_repository.dart';
import 'package:flutter_skeleton/features/notification/domain/entities/notification_setting.dart';
import 'package:flutter_skeleton/features/notification/domain/repositories/notification_repository.dart';
import 'package:flutter_skeleton/features/notification/services/app_link.dart';
import 'package:flutter_skeleton/features/orders/presentation/widgets/internal_note_card.dart';
import 'package:flutter_skeleton/features/orders/data/models/create_order_item_request.dart';
import 'package:flutter_skeleton/features/orders/domain/repositories/order_repository.dart';
import 'package:flutter_skeleton/features/product/domain/repositories/product_repository.dart';
import 'package:flutter_skeleton/features/product_images/domain/product_image.dart';
import 'package:flutter_skeleton/features/promotion/domain/entities/promotion.dart';
import 'package:flutter_skeleton/features/promotion/domain/repositories/promotion_repository.dart';
import 'package:flutter_skeleton/features/question/domain/question.dart';
import 'package:flutter_skeleton/features/report/domain/entities/report.dart';
import 'package:flutter_skeleton/features/report/domain/repositories/report_repository.dart';
import 'package:flutter_skeleton/features/returns/domain/return_request.dart';
import 'package:flutter_skeleton/features/review/domain/review.dart';
import 'package:flutter_skeleton/features/search/domain/search.dart';
import 'package:flutter_skeleton/features/store/domain/entities/store.dart';
import 'package:flutter_skeleton/features/store/domain/repositories/store_repository.dart';
import 'package:flutter_skeleton/features/violation/violation_reports.dart';
import 'package:flutter_skeleton/features/wishlist/wishlist.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _enabled = bool.fromEnvironment('ELSA_CONTRACT');

/// PNG 1x1 hợp lệ.
final _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // Test widget mặc định chặn mọi request HTTP; test này cần gọi BE thật.
  HttpOverrides.global = null;

  final suffix = DateTime.now().millisecondsSinceEpoch.toString().substring(7);
  late int categoryId;
  late int storeId;
  late int productId;
  late int variantId;
  late int customerUserId;
  late int orderId;

  Future<void> loginAs(String username, [String password = '123456']) =>
      getIt<AuthRepository>().login(LoginRequest(username: username, password: password));

  setUpAll(() async {
    if (!_enabled) return;
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    await configureDependencies();
  });

  test('ADMIN: mở và duyệt cửa hàng; ADMIN không còn tạo danh mục chung', () async {
    await loginAs('admin123', 'admin123');
    await expectLater(getIt<CategoryRepository>().createCategory(CategoryRequest(name: 'Chung $suffix')),
        throwsA(isA<Object>()));

    final registered = await getIt<StoreRepository>().register(
      username: 'ct$suffix',
      password: '123456',
      details: StoreDetails(
        storeName: 'Contract $suffix',
        ownerName: 'Chủ Contract',
        email: 'ct$suffix@example.com',
        phone: '0911000000',
        address: '1 Nguyễn Huệ',
      ),
    );
    storeId = registered.id;
    expect(registered.isPending, isTrue);
    final approved = await getIt<StoreRepository>().approve(storeId);
    expect(approved.isApproved, isTrue);
  }, skip: !_enabled);

  test('Chủ cửa hàng: nhân sự, sản phẩm, phân loại, kho, nhà cung cấp, phiếu nhập, khuyến mãi, cài đặt', () async {
    await loginAs('ct$suffix');
    final staff = await getIt<MemberRepository>().create(
      NewMember(username: 'cs$suffix', password: '123456', fullName: 'NV Contract', role: Role.staff),
    );
    expect(staff.role, Role.staff);

    // Danh mục riêng của cửa hàng, 2 tầng: cha rồi con; sản phẩm gắn vào danh mục con.
    final categories = getIt<CategoryRepository>();
    final parent = await categories.createCategory(CategoryRequest(name: 'Contract $suffix'));
    final child = await categories.createCategory(CategoryRequest(name: 'Giày chạy', parentId: parent!.id));
    categoryId = child!.id!;
    final renamed = await categories.updateCategory(categoryId, CategoryRequest(name: 'Giày chạy bộ', parentId: parent.id));
    expect(renamed?.name, 'Giày chạy bộ');
    final mineCategories = await categories.getCategories();
    expect(mineCategories.map((c) => c.id), [parent.id, categoryId]);
    expect(mineCategories.last.parentName, 'Contract $suffix');

    final product = await getIt<admin.ProductRepository>().createProduct(
      ProductRequest(name: 'Giày contract $suffix', description: 'Mô tả', basePrice: 300000, categoryId: categoryId),
    );
    productId = product!.id!;
    final updated = await getIt<admin.ProductRepository>().updateProduct(
      productId,
      ProductRequest(
        name: 'Giày contract $suffix',
        description: 'Mô tả mới',
        basePrice: 320000,
        categoryId: categoryId,
      ),
    );
    expect(updated?.basePrice, 320000);
    expect((await getIt<admin.ProductRepository>().getProducts()).any((p) => p.id == productId), isTrue);
    // Ẩn rồi mở bán lại; bỏ trống status thì BE giữ nguyên.
    Future<ProductResponse> mine() async =>
        (await getIt<admin.ProductRepository>().getProducts()).firstWhere((p) => p.id == productId);
    await getIt<admin.ProductRepository>().updateProduct(
      productId,
      ProductRequest(
        name: 'Giày contract $suffix',
        description: 'Mô tả mới',
        basePrice: 320000,
        categoryId: categoryId,
        status: 0,
      ),
    );
    expect((await mine()).hidden, isTrue);
    await getIt<admin.ProductRepository>().updateProduct(
      productId,
      ProductRequest(
        name: 'Giày contract $suffix',
        description: 'Mô tả mới',
        basePrice: 320000,
        categoryId: categoryId,
      ),
    );
    expect((await mine()).hidden, isTrue);
    await getIt<admin.ProductRepository>().updateProduct(
      productId,
      ProductRequest(
        name: 'Giày contract $suffix',
        description: 'Mô tả mới',
        basePrice: 320000,
        categoryId: categoryId,
        status: 1,
      ),
    );
    expect((await mine()).hidden, isFalse);
    expect((await mine()).categoryId, categoryId);

    final variant = await getIt<ProductVariantRepository>().createProductVariant(
      ProductVariantRequest(
        productId: productId,
        color: 'Đen',
        size: '42',
        sku: 'CT-$suffix',
        price: 320000,
        status: 1,
      ),
    );
    variantId = variant!.id!;
    await getIt<ProductVariantRepository>().updateProductVariant(
      variantId,
      ProductVariantRequest(
        productId: productId,
        color: 'Đen',
        size: '42',
        sku: 'CT-$suffix',
        price: 300000,
        status: 1,
      ),
    );
    final variants = await getIt<ProductVariantRepository>().getProductVariants(productId);
    expect(variants.single.price, 300000);

    // Ảnh: multipart thật (BE nhận diện ảnh theo nội dung), ảnh đầu thành ảnh đại diện.
    final images = getIt<ProductImageRepository>();
    var gallery = await images.upload(productId, [
      PickedImage(name: 'a.png', bytes: _png),
      PickedImage(name: 'b.png', bytes: _png),
    ]);
    expect(gallery.map((i) => i.cover), [true, false]);
    gallery = await images.setCover(productId, gallery.last.id);
    expect(gallery.last.cover, isTrue);
    gallery = await images.delete(productId, gallery.last.id);
    expect(gallery.single.cover, isTrue);
    // Khách xem trang sản phẩm: sản phẩm cùng danh mục / cửa hàng, không gồm chính nó.
    final second = await getIt<admin.ProductRepository>().createProduct(
      ProductRequest(name: 'Dép contract $suffix', description: 'x', basePrice: 90000, categoryId: categoryId),
    );
    final suggestions = await getIt<SearchSuggestionRepository>().suggestions('giay contract $suffix');
    expect(suggestions.keywords, contains('Giày contract $suffix'), reason: 'không dấu vẫn khớp');
    expect((await getIt<SearchSuggestionRepository>().suggestions('contract $suffix')).stores.map((s) => s.id),
        contains(storeId));
    final related = await getIt<ProductRepository>().related(productId);
    expect(related.map((p) => p.id), contains(second!.id));
    expect(related.map((p) => p.id), isNot(contains(productId)));
    expect(await getIt<ProductRepository>().boughtTogether(productId), isEmpty, reason: 'chưa có đơn nào');
    final variantImage = await images.uploadVariantImage(variantId, PickedImage(name: 'v.png', bytes: _png));
    expect((await getIt<ProductVariantRepository>().getProductVariants(productId)).single.imageUrl, variantImage);

    final stock = await getIt<InventoryRepository>().adjust(variantId, quantity: 20, minQuantity: 3, costPrice: 180000);
    expect(stock.quantity, 20);

    final supplier = await getIt<SupplierRepository>().createSupplier(
      SupplierRequest(name: 'NCC $suffix', phone: '0281234567', address: '2 Lê Lợi', email: 'ncc$suffix@example.com'),
    );
    final draft = PurchaseDraft(
      supplierId: supplier!.id,
      note: 'Đợt 1',
      lines: [PurchaseLine(variantId: variantId, productName: 'Giày', quantity: 5, unitPrice: 200000)],
    );
    final purchase = await getIt<InventoryRepository>().savePurchaseOrder(draft);
    final received = await getIt<InventoryRepository>().receivePurchaseOrder(purchase.id);
    expect(received.status, PurchaseStatus.received);
    expect((await getIt<InventoryRepository>().movements(variantId, page: 0, size: 10)).items, isNotEmpty);

    final coupon = await getIt<PromotionRepository>().save(
      PromotionDraft(
        name: 'Mã 20K',
        kind: PromotionKind.amount,
        value: 20000,
        scope: PromotionScope.coupon,
        couponCode: 'CT$suffix',
        minOrderValue: 100000,
      ),
    );
    expect(coupon.couponCode, 'CT$suffix');

    final shipping = await getIt<StoreRepository>().updateShipping(shippingFee: 25000, freeShippingThreshold: 1000000);
    expect(shipping.shippingFee, 25000);
    expect((await getIt<StoreRepository>().updatePause(paused: true, note: 'Thử')).paused, isTrue);
    expect((await getIt<StoreRepository>().updatePause(paused: false)).paused, isFalse);

    // Logo cửa hàng: multipart phần 'file', hiện ở trang cửa hàng công khai; gỡ được.
    final withLogo = await getIt<StoreRepository>().updateImage(PickedImage(name: 'logo.png', bytes: _png));
    expect(withLogo.imageUrl, contains('/uploads/stores/'));
    expect((await getIt<StoreRepository>().publicStore(storeId)).imageUrl, withLogo.imageUrl);
    expect((await getIt<StoreRepository>().removeImage()).imageUrl, isNull);
  }, skip: !_enabled);

  test('Khách: đăng ký, giỏ hàng, sổ địa chỉ, báo giá có mã + phí giao, đặt hàng, yêu thích', () async {
    await getIt<AuthRepository>().register(
      RegisterRequest(
        username: 'ck$suffix',
        password: '123456',
        email: 'ck$suffix@example.com',
        phone: '0933$suffix',
        fullName: 'Khách Contract',
      ),
    );
    final auth = await getIt<AuthRepository>().login(LoginRequest(username: 'ck$suffix', password: '123456'));
    // Khách mở trang sản phẩm: được tính một lượt xem cho báo cáo chuyển đổi của cửa hàng.
    await getIt<ProductRepository>().getProductDetail(productId);
    customerUserId = auth.user!.id!;

    final cart = getIt<CartRepository>();
    final added = await cart.addItem(customerUserId, variantId, 2);
    final item = added!.items.firstWhere((i) => i.productVariantId == variantId);
    await cart.updateItemQuantity(customerUserId, item.id!, 1);
    final emptied = await cart.deleteItem(customerUserId, item.id!);
    expect(emptied?.items.where((i) => i.productVariantId == variantId), isEmpty);

    final checkout = getIt<CheckoutRepository>();
    final address = await checkout.saveAddress(
      const ShippingAddress(fullName: 'Khách Contract', phone: '0901234567', detail: '12 Lê Lợi', province: 'TP HCM'),
    );
    expect((await checkout.addresses()).any((a) => a.id == address.id), isTrue);
    final lines = [CheckoutLine(variantId: variantId, quantity: 1)];
    final quote = await checkout.quote(lines, couponCode: 'CT$suffix');
    expect(quote.orderDiscount, 20000);
    expect(quote.shippingFee, 25000);
    expect(quote.total, 300000 - 20000 + 25000);
    expect((await checkout.coupons(storeId)).any((c) => c.code == 'CT$suffix'), isTrue);

    final order = await checkout.placeOrder(
      lines: lines,
      address: address,
      method: PaymentMethod.cod,
      couponCode: 'CT$suffix',
      note: 'Contract',
    );
    orderId = order.id!;
    expect(order.finalAmount, 305000);
    expect(order.shippingFee, 25000);

    final wishlist = getIt<WishlistRepository>();
    expect(await wishlist.add(productId), contains(productId));
    expect((await wishlist.products()).any((p) => p.id == productId), isTrue);
    expect(await wishlist.remove(productId), isNot(contains(productId)));
  }, skip: !_enabled);

  test('Nhân viên: danh sách đơn phân trang, xác nhận, giao; khách nhận hàng, đánh giá, trả hàng', () async {
    await loginAs('cs$suffix');
    final orders = getIt<OrderRepository>();
    final page = await orders.page(status: 'CHUA_XAC_NHAN', keyword: '0901234567', page: 0, size: 20);
    expect(page.items.any((o) => o.id == orderId), isTrue);
    expect((await orders.counts())['CHUA_XAC_NHAN'], greaterThanOrEqualTo(1));
    await orders.updateStatus(orderId, 'DA_XAC_NHAN');
    final shipping = await orders.updateStatus(orderId, 'DANG_GIAO', carrier: 'GHN', trackingCode: 'ghn$suffix');
    expect(shipping.isShipping, isTrue);
    expect(shipping.shippingCarrier, 'GHN');
    expect(shipping.trackingCode, 'GHN$suffix', reason: 'BE viết hoa mã vận đơn');
    final fixed = await orders.updateTracking(orderId, carrier: 'Giao Hàng Nhanh', trackingCode: 'GHN${suffix}X');
    expect(fixed.shippingCarrier, 'Giao Hàng Nhanh');
    expect(fixed.trackingCode, 'GHN${suffix}X');
    // Ghi chú nội bộ: nhân viên ghi được, khách không thấy (kiểm ở dưới khi khách nhận hàng).
    final noted = await getIt<UpdateInternalNote>()(orderId, 'Khách hẹn giao sau 17h');
    expect(noted.internalNote, 'Khách hẹn giao sau 17h');

    final customers = getIt<CustomerRepository>();
    final walkIn = await customers.create(CustomerInput(fullName: 'Khách lẻ $suffix', phone: '0944$suffix'));
    expect((await customers.search('0944$suffix')).any((c) => c.id == walkIn.id), isTrue);
    // Đơn tại quầy: không tính phí giao.
    final counter = await orders.createCounterOrder(
      customerId: walkIn.id,
      items: [CreateOrderItemRequest(productVariantId: variantId, quantity: 1)],
    );
    expect(counter.finalAmount, 300000);

    await loginAs('ck$suffix');
    final done = await orders.updateStatus(orderId, 'HOAN_THANH');
    expect(done.isCompleted, isTrue);
    expect(done.internalNote, isNull, reason: 'khách không thấy ghi chú nội bộ');
    expect(done.returnDeadline, isNotNull);
    // Xu: 1% tiền hàng thực trả (305.000 - 25.000 phí giao).
    expect(done.coinsEarned, 2800);
    expect((await getIt<CoinRepository>().wallet(page: 0, size: 10)).balance, 2800);

    final reviews = getIt<ReviewRepository>();
    final eligibility = await reviews.eligibility(productId);
    expect(eligibility.canReview, isTrue);
    expect(eligibility.rewardCoins, 300, reason: '100 xu đánh giá + 200 xu kèm ảnh');
    final review = await reviews.submit(
      productId,
      rating: 5,
      comment: 'Êm chân',
      addImages: [PickedImage(name: 'r1.png', bytes: _png), PickedImage(name: 'r2.png', bytes: _png)],
    );
    expect(review.rating, 5);
    expect(review.images, hasLength(2));
    expect(review.rewardCoins, 300);
    final edited = await reviews.submit(productId, rating: 4, comment: 'Êm chân', removeImages: [review.images.first]);
    expect(edited.images, [review.images.last]);
    expect(edited.rewardCoins, 0, reason: 'sửa đánh giá không thưởng lại');
    final public = await reviews.productReviews(productId, page: 0, size: 5);
    expect(public.items.single.images, [review.images.last]);
    expect((await reviews.productReviews(productId, withImages: true, page: 0, size: 5)).items, hasLength(1));
    expect((await reviews.summary(productId)).withImages, 1);

    final request = await getIt<ReturnRepository>().create(
      orderId: orderId,
      items: [(productVariantId: variantId, quantity: 1)],
      reason: 'Sai kích cỡ',
    );
    expect(request.status, ReturnStatus.pending);
    expect(request.suggestedRefund, 280000, reason: 'giá đã trả sau mã giảm, không gồm phí giao');
  }, skip: !_enabled);

  test('Chủ: duyệt và hoàn tiền trả hàng, báo cáo, xuất Excel', () async {
    await loginAs('ct$suffix');
    final returns = getIt<ReturnRepository>();
    final pending = await returns.forStore(status: ReturnStatus.pending, page: 0, size: 20);
    final request = pending.items.firstWhere((r) => r.orderId == orderId);
    expect(request.can(ReturnAction.refund), isTrue);
    final refunded = await returns.refund(request.id, note: 'Đã chuyển khoản');
    expect(refunded.status, ReturnStatus.refunded);

    final reports = getIt<ReportRepository>();
    final dashboard = await reports.dashboard();
    expect(dashboard.todayOrders, greaterThanOrEqualTo(2));
    final today = DateTime.now();
    final bundle = await reports.bundle(from: today, to: today, groupBy: ReportGroupBy.day);
    expect(bundle.summary.refundTotal, 280000);
    // Giờ vàng: các đơn hôm nay nằm ở ô (thứ hôm nay, giờ đặt).
    expect(bundle.salesByTime.totalOrders, greaterThanOrEqualTo(2));
    expect(bundle.salesByTime.peak!.dayOfWeek, today.weekday);
    expect(bundle.salesByTime.byHour.length, 24);
    // Gợi ý nhập hàng: kho thử còn nhiều so với vài đơn nên chưa cần nhập; đọc đúng định dạng là đủ.
    expect(bundle.restock.every((r) => r.suggestedQuantity > 0), isTrue);
    // Khách mới / quay lại: cửa hàng mới nên mọi khách hôm nay đều là khách mới.
    expect(bundle.customerMix.returningCustomers, 0);
    // Phân nhóm khách: khách đã có đơn hoàn thành ở cửa hàng này nên có ít nhất một nhóm.
    final segments = (await getIt<CustomerApi>().segments(null)).parse(CustomerSegments.fromJson);
    expect(segments.total, greaterThanOrEqualTo(1));
    expect(segments.counts.length, CustomerSegment.values.length);
    // Lịch sử gửi ưu đãi đọc được (cửa hàng mới nên trống).
    expect(await getIt<CustomerApi>().offerHistory().then((r) => r.parseList(SegmentOffer.fromJson)), isEmpty);
    // Mục tiêu tháng: có dự báo; đặt thì có số cần bán mỗi ngày, gửi trống thì bỏ.
    expect(dashboard.monthForecast, isNotNull);
    final targeted = await reports.setRevenueTarget(50000000);
    expect((targeted.monthTarget, targeted.neededPerDay! > 0), (50000000.0, true));
    expect((await reports.setRevenueTarget(null)).monthTarget, isNull);
    // Nhận xét kỳ: có AI hay không đều có tóm tắt và việc nên làm (không AI thì kèm lời báo).
    final insight = await getIt<AiRepository>().reportInsights(from: today, to: today);
    expect(insight.summary, isNotEmpty);
    expect(insight.actions, isNotEmpty);
    expect(insight.ai || insight.notice != null, isTrue);
    // Bản nháp mô tả cho sản phẩm có sẵn: không AI thì là mẫu có màu / cỡ của phân loại.
    final draft = await getIt<AiRepository>().productDescription(name: 'Giày thử', productId: productId, notes: 'êm');
    expect(draft.description, isNotEmpty);
    if (!draft.ai) expect(draft.description, contains('• Màu:'));
    expect(bundle.productViews.map((v) => v.productId), contains(productId), reason: 'khách đã mở trang sản phẩm');
    expect((await reports.exportExcel(from: today, to: today)).length, greaterThan(1000));
    expect((await getIt<OrderRepository>().exportExcel()).length, greaterThan(1000));

    // Trang chủ (công khai): đơn vừa hoàn thành có trong "Bán chạy".
    final highlights = await getIt<HomeHighlightsRepository>().highlights(size: 20);
    expect(highlights.bestSellers, isNotEmpty);
    // "Đã bán" chỉ đếm đơn hoàn thành: đơn online (1 món) có, đơn tại quầy còn chờ xác nhận thì chưa.
    final detail = await getIt<ProductRepository>().getProductDetail(productId);
    expect(detail!.soldCount, 1);

    // ADMIN xem toàn sàn: bảng xếp hạng có cửa hàng này với đơn đã hoàn thành.
    await loginAs('admin123', 'admin123');
    final platform = await reports.bundle(from: today, to: today, groupBy: ReportGroupBy.day, storeRanking: true);
    final mine = platform.stores.firstWhere((s) => s.storeId == storeId);
    expect(mine.completedOrders, greaterThanOrEqualTo(1));
    expect(platform.stores.map((s) => s.rank), List.generate(platform.stores.length, (i) => i + 1));
    // Đình chỉ: khách không mở được trang cửa hàng; mở lại thì như cũ.
    final stores = getIt<StoreRepository>();
    final suspended = await stores.suspend(storeId, 'Kiểm tra đình chỉ');
    expect((suspended.suspended, suspended.suspendReason), (true, 'Kiểm tra đình chỉ'));
    await expectLater(stores.publicStore(storeId), throwsA(isA<Object>()));
    expect((await stores.reinstate(storeId)).suspended, isFalse);
    expect((await stores.publicStore(storeId)).id, storeId);
    await loginAs('ct$suffix');
    await expectLater(reports.bundle(from: today, to: today, groupBy: ReportGroupBy.day, storeRanking: true),
        throwsA(isA<Object>()));
  }, skip: !_enabled);

  test('Thông báo đánh giá: cửa hàng biết có đánh giá mới, khách biết cửa hàng đã trả lời', () async {
    await loginAs('ct$suffix');
    final notifications = getIt<NotificationRepository>();
    final storeSide = await notifications.page(page: 0, size: 50);
    expect(storeSide.items.any((n) => n.type == NotificationType.reviewNew && n.link == 'elsastore://reviews'), isTrue);
    expect(AppLink.parse('elsastore://reviews'), isA<StoreReviewsLink>());

    final reviews = getIt<ReviewRepository>();
    final unreplied = await reviews.storeReviews(unreplied: true, page: 0, size: 20);
    final mine = unreplied.items.firstWhere((r) => r.productId == productId);
    // Bản nháp AI (hoặc mẫu theo số sao khi chưa bật AI) — chỉ trả về, không gửi gì tới khách.
    final draft = await getIt<AiRepository>().suggestReviewReply(mine.id);
    expect(draft.text, isNotEmpty);
    expect(draft.ai || draft.notice != null, isTrue);
    await reviews.reply(mine.id, 'Cảm ơn bạn đã ủng hộ!');

    await loginAs('ck$suffix');
    final customerSide = await notifications.page(page: 0, size: 50);
    final replied = customerSide.items.firstWhere((n) => n.type == NotificationType.reviewReplied);
    expect(replied.body, contains('Cảm ơn bạn đã ủng hộ!'));
    expect(AppLink.parse(replied.link), ProductLink(productId));

    // Có hàng trở lại: khách thả tim, chủ kiểm kê về 0 rồi nhập lại -> khách nhận BACK_IN_STOCK.
    await getIt<WishlistRepository>().add(productId);
    await loginAs('ct$suffix');
    await getIt<InventoryRepository>().adjust(variantId, quantity: 0);
    await getIt<InventoryRepository>().adjust(variantId, quantity: 4);
    await loginAs('ck$suffix');
    final back = (await notifications.page(page: 0, size: 50))
        .items
        .where((n) => n.type == NotificationType.backInStock)
        .toList();
    expect(back, hasLength(1));
    expect(AppLink.parse(back.single.link), ProductLink(productId));

    // Hoàn tiền trả hàng toàn bộ tiền hàng → thu lại hết 2.800 xu của đơn; còn 300 xu thưởng đánh giá.
    final wallet = await getIt<CoinRepository>().wallet(page: 0, size: 10);
    expect(wallet.balance, 300);
    expect((wallet.tier, wallet.nextTier, wallet.nextTierSpending), (MemberTier.member, MemberTier.silver, 2000000));
    expect(wallet.history.items.first.type, CoinEntryType.revoke);

    // Chat: khách gửi ảnh kèm chú thích cho cửa hàng (multipart thật).
    final conversation = await getIt<ChatRepository>().open(storeId);
    final photo = await getIt<ChatRepository>().sendImages(
      conversation.id,
      [PickedImage(name: 'hoi.png', bytes: _png)],
      caption: 'Màu này còn không ạ?',
    );
    expect(photo.images, hasLength(1));
    expect(photo.content, 'Màu này còn không ạ?');

    // Ảnh đại diện: tải lên rồi thấy ở hồ sơ và ở đánh giá của mình; gỡ được.
    final members = getIt<MemberRepository>();
    final withAvatar = await members.setAvatar(PickedImage(name: 'me.png', bytes: _png));
    expect(withAvatar.avatarUrl, contains('/uploads/avatars/'));
    expect((await members.me()).avatarUrl, withAvatar.avatarUrl);
    final myReview = (await reviews.productReviews(productId, page: 0, size: 5)).items.single;
    expect(myReview.authorAvatarUrl, withAvatar.avatarUrl);
    expect((await members.setAvatar(null)).avatarUrl, isNull);

    // Theo dõi cửa hàng: cửa hàng mở bán sản phẩm mới (phân loại đầu tiên) thì người theo dõi nhận NEW_PRODUCT.
    final followed = await getIt<StoreRepository>().setFollowing(storeId, follow: true);
    expect((followed.following, followed.followerCount), (true, 1));
    expect((await getIt<StoreRepository>().following(page: 0, size: 10)).items.map((s) => s.id), [storeId]);
    await loginAs('ct$suffix');
    final fresh = await getIt<admin.ProductRepository>().createProduct(
      ProductRequest(name: 'Dép mới $suffix', description: 'x', basePrice: 120000, categoryId: categoryId),
    );
    await getIt<ProductVariantRepository>().createProductVariant(
      ProductVariantRequest(productId: fresh!.id!, color: 'Nâu', size: '40', sku: 'NEW-$suffix', price: 120000, status: 1),
    );
    await loginAs('ck$suffix');
    final news = (await notifications.page(page: 0, size: 50)).items.where((n) => n.type == NotificationType.newProduct);
    expect(news.map((n) => AppLink.parse(n.link)), [ProductLink(fresh.id!)]);
  }, skip: !_enabled);

  test('Hỏi đáp: khách hỏi, nhân viên trả lời, ai cũng đọc được câu đã trả lời', () async {
    final questions = getIt<QuestionRepository>();
    await loginAs('ck$suffix');
    final asked = await questions.ask(productId, '  Giày có size 45 không?  ');
    expect((asked.question, asked.mine, asked.answered), ('Giày có size 45 không?', true, false));
    expect((await questions.productQuestions(productId, page: 0, size: 10)).items.map((q) => q.id), [asked.id]);

    await loginAs('ct$suffix');
    expect((await getIt<ReportRepository>().dashboard()).unansweredQuestions, 1);
    await loginAs('cs$suffix');
    final pending = await questions.storeQuestions(page: 0, size: 20);
    expect(pending.items.map((q) => q.id), [asked.id]);
    // "Khách nói gì" công khai: sản phẩm mới có 1 đánh giá nên chưa có tóm tắt.
    expect(await getIt<AiRepository>().reviewDigest(productId), isNull);
    final suggested = await getIt<AiRepository>().suggestQuestionAnswer(asked.id);
    expect(suggested.text, isNotEmpty);
    final answered = await questions.answer(asked.id, 'Dạ có size 45 ạ');
    expect(answered.answered, isTrue);
    expect(answered.storeName, isNotEmpty);
    final staffSide = await getIt<NotificationRepository>().page(page: 0, size: 50);
    expect(staffSide.items.where((n) => n.type == NotificationType.questionNew).map((n) => AppLink.parse(n.link)),
        [const StoreQuestionsLink()]);

    await loginAs('ck$suffix');
    final note = (await getIt<NotificationRepository>().page(page: 0, size: 50))
        .items
        .firstWhere((n) => n.type == NotificationType.questionAnswered);
    expect(note.body, contains('Dạ có size 45 ạ'));
    expect(AppLink.parse(note.link), ProductLink(productId));
    await questions.delete(asked.id);
    expect((await questions.productQuestions(productId, page: 0, size: 10)).totalElements, 0);
  }, skip: !_enabled);

  test('Tuỳ chọn thông báo: khách có 6 nhóm, nhân viên có nhóm góp ý; tắt / bật lưu ở BE', () async {
    final notifications = getIt<NotificationRepository>();
    await loginAs('ck$suffix');
    expect((await notifications.settings()).map((s) => s.group), [
      NotificationGroup.priceDrop,
      NotificationGroup.newProduct,
      NotificationGroup.backInStock,
      NotificationGroup.storeReplies,
      NotificationGroup.cartReminder,
      NotificationGroup.storeOffers,
    ]);
    final muted = await notifications.updateSetting(NotificationGroup.storeReplies, enabled: false);
    expect(muted, contains(const NotificationSetting(NotificationGroup.storeReplies, enabled: false)));
    expect((await notifications.updateSetting(NotificationGroup.storeReplies, enabled: true)).every((s) => s.enabled), isTrue);

    await loginAs('cs$suffix');
    expect(await notifications.settings(), const [NotificationSetting(NotificationGroup.customerFeedback, enabled: true)]);
  }, skip: !_enabled);

  test('Báo cáo vi phạm: khách báo cáo, ADMIN bỏ qua kèm ghi chú, khách được báo', () async {
    final violations = getIt<ViolationRepository>();
    await loginAs('ck$suffix');
    final sent = await violations.report(productId, ViolationReason.wrongDescription, note: 'Màu khác ảnh');
    expect((sent.status, sent.reason, sent.note), (ViolationStatus.pending, ViolationReason.wrongDescription, 'Màu khác ảnh'));
    await expectLater(violations.report(productId, ViolationReason.scam), throwsA(isA<Object>()));

    await loginAs('admin123', 'admin123');
    final pending = await violations.list(status: ViolationStatus.pending, page: 0, size: 50);
    expect(pending.items.map((v) => v.id), contains(sent.id));
    final handled = await violations.handle(sent.id, ViolationStatus.dismissed, note: 'Ảnh đúng sản phẩm');
    expect((handled.status, handled.adminNote), (ViolationStatus.dismissed, 'Ảnh đúng sản phẩm'));

    await loginAs('ck$suffix');
    final note = (await getIt<NotificationRepository>().page(page: 0, size: 50))
        .items
        .firstWhere((n) => n.type == NotificationType.reportHandled);
    expect(note.body, contains('Ảnh đúng sản phẩm'));
  }, skip: !_enabled);

  test('Câu trả lời nhanh: nhân viên thêm, chủ thấy và sửa, xoá', () async {
    final replies = getIt<QuickReplyRepository>();
    await loginAs('cs$suffix');
    final created = await replies.save(title: '  Chào khách ', content: ' Dạ Elsa chào bạn ạ ');
    expect((created.title, created.content), ('Chào khách', 'Dạ Elsa chào bạn ạ'));
    await loginAs('ct$suffix');
    expect((await replies.list()).map((r) => r.id), contains(created.id));
    expect((await replies.save(id: created.id, title: 'Chào', content: 'Xin chào')).content, 'Xin chào');
    await replies.delete(created.id);
    expect((await replies.list()).map((r) => r.id), isNot(contains(created.id)));
  }, skip: !_enabled);

  test('Khách xoá tài khoản: xong thì không đăng nhập lại được', () async {
    await getIt<AuthRepository>().register(
      RegisterRequest(
        username: 'cx$suffix',
        password: '123456',
        email: 'cx$suffix@example.com',
        phone: '0934$suffix',
        fullName: 'Khách Sẽ Xoá',
      ),
    );
    await loginAs('cx$suffix');
    await expectLater(getIt<PasswordRepository>().deleteAccount('sai'), throwsA(isA<Object>()));
    await getIt<PasswordRepository>().deleteAccount('123456');
    await expectLater(loginAs('cx$suffix'), throwsA(isA<Object>()));
  }, skip: !_enabled);

  test('Đánh giá hữu ích: khách khác bấm, sắp xếp hữu ích nhất đánh dấu đã bấm', () async {
    await getIt<AuthRepository>().register(
      RegisterRequest(
        username: 'cv$suffix',
        password: '123456',
        email: 'cv$suffix@example.com',
        phone: '0935$suffix',
        fullName: 'Khách Đọc Đánh Giá',
      ),
    );
    await loginAs('cv$suffix');
    final reviews = getIt<ReviewRepository>();
    final target = (await reviews.productReviews(productId, page: 0, size: 5)).items.first;
    final voted = await reviews.markHelpful(target.id, helpful: true);
    expect((voted.helpfulCount, voted.votedHelpful), (target.helpfulCount + 1, true));
    final top = (await reviews.productReviews(productId, helpfulFirst: true, page: 0, size: 5)).items.first;
    expect((top.id, top.votedHelpful), (target.id, true));
    expect((await reviews.markHelpful(target.id, helpful: false)).votedHelpful, isFalse);
  }, skip: !_enabled);

  test('Banner trang chủ: ADMIN thêm, khách thấy, ADMIN xoá', () async {
    final banners = getIt<BannerRepository>();
    await loginAs('admin123', 'admin123');
    final created = await banners.save(
      BannerDraft(title: 'Banner $suffix', linkType: BannerLinkType.store, linkValue: '$storeId', sortOrder: -1),
    );
    expect((created.linkType, created.targetId), (BannerLinkType.store, storeId));
    await loginAs('ck$suffix');
    expect((await banners.showing()).map((b) => b.id), contains(created.id));
    await loginAs('admin123', 'admin123');
    await banners.delete(created.id);
    expect((await banners.all()).map((b) => b.id), isNot(contains(created.id)));
  }, skip: !_enabled);

  test('Gợi ý cho bạn: theo sản phẩm vừa xem, không lặp lại sản phẩm đó', () async {
    final highlights = getIt<HomeHighlightsRepository>();
    expect(await highlights.forYou(const []), isEmpty, reason: 'khách vãng lai chưa xem gì');
    final related = await getIt<ProductRepository>().related(productId);
    final suggested = await highlights.forYou([productId]);
    expect(suggested.map((p) => p.id), isNot(contains(productId)));
    expect(suggested.map((p) => p.id), containsAll(related.where((p) => p.categoryId == related.first.categoryId).map((p) => p.id).take(1)));
  }, skip: !_enabled);

  test('Điểm danh nhận xu: ngày 1 +50 xu, lần hai trong ngày bị chặn bằng câu tiếng Việt', () async {
    await getIt<AuthRepository>().register(
      RegisterRequest(
        username: 'cc$suffix',
        password: '123456',
        email: 'cc$suffix@example.com',
        phone: '0934$suffix',
        fullName: 'Khách Điểm Danh',
      ),
    );
    await loginAs('cc$suffix');
    final coins = getIt<CoinRepository>();
    final before = await coins.checkInStatus();
    expect((before.checkedInToday, before.nextDay, before.nextReward, before.rewards.length), (false, 1, 50, 7));
    final done = await coins.checkIn();
    expect((done.awarded, done.checkedInToday, done.streak, done.balance), (50, true, 1, 50));
    final error = await coins.checkIn().then<Object?>((_) => null, onError: (Object e) => e);
    expect(error, isNotNull);
    expect(AppException.from(error!).message, contains('đã điểm danh'));
    final wallet = await coins.wallet(page: 0, size: 5);
    expect(wallet.history.items.first.type, CoinEntryType.dailyCheckIn);
  }, skip: !_enabled);

  test('Giới thiệu bạn bè: đăng ký bằng mã, người mời thấy bạn đã mời; mã sai báo câu tiếng Việt', () async {
    await loginAs('cc$suffix');
    final referrals = getIt<ReferralRepository>();
    final mine = await referrals.mine();
    expect(mine.code.length, 6);
    expect((mine.referrerReward, mine.friendReward, mine.invited), (5000, 2000, 0));

    final wrong = await getIt<AuthRepository>()
        .register(RegisterRequest(
          username: 'cr$suffix',
          password: '123456',
          email: 'cr$suffix@example.com',
          phone: '0935$suffix',
          fullName: 'Bạn Được Mời',
          referralCode: 'ZZZ999',
        ))
        .then<Object?>((_) => null, onError: (Object e) => e);
    expect(AppException.from(wrong!).message, contains('Mã giới thiệu không đúng'));

    await getIt<AuthRepository>().register(RegisterRequest(
      username: 'cr$suffix',
      password: '123456',
      email: 'cr$suffix@example.com',
      phone: '0935$suffix',
      fullName: 'Bạn Được Mời',
      referralCode: mine.code.toLowerCase(),
    ));
    await loginAs('cr$suffix');
    final friend = await referrals.mine();
    expect((friend.referredBy, friend.canApply), ('Khách Đ*** D***', false));
    await loginAs('cc$suffix');
    expect((await referrals.mine()).invited, 1);
  }, skip: !_enabled);

  test('Nhập sản phẩm từ Excel: tệp mẫu tải về gửi lại xem trước là hợp lệ; nhân viên không nhập được', () async {
    await loginAs('ct$suffix');
    final imports = getIt<ProductImportRepository>();
    final template = await imports.template();
    expect(template.length, greaterThan(3000));
    final preview = await imports.upload(bytes: template, fileName: 'mau.xlsx', dryRun: true);
    expect((preview.ok, preview.applied, preview.productsCreated, preview.variantsCreated), (true, false, 1, 3));

    await loginAs('cs$suffix');
    final denied = await imports.template().then<Object?>((_) => null, onError: (Object e) => e);
    expect(denied, isNotNull);
  }, skip: !_enabled);
}
