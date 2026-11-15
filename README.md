# Elsa Store — ứng dụng Flutter

Ứng dụng bán hàng thời trang của đồ án tốt nghiệp, dùng chung BE Spring Boot `elsa_store`
(`/elsa-store/api`). Một app phục vụ hai vai trò: sau khi đăng nhập, app tự đưa người dùng
tới khung làm việc của vai trò đó.

| Vai trò | Màn hình chính | Việc chính |
|---|---|---|
| Khách hàng | Trang chủ · Đơn hàng · Tìm kiếm · Giỏ hàng · Tài khoản | Xem sản phẩm, giỏ hàng, đặt hàng, thanh toán VNPay, nhận thông báo đơn, nhắn tin với cửa hàng, hỏi trợ lý AI gợi ý sản phẩm |
| Cửa hàng (chủ / quản lý / nhân viên) | Tổng quan · Đơn hàng · Sản phẩm · Khách hàng · Thêm | Doanh thu và lợi nhuận, việc cần làm, đơn hàng, kho hàng, nhập hàng, nhà cung cấp, khuyến mãi, nhân sự, nhận thông báo đơn mới |
| Quản trị | Tổng quan hệ thống | Duyệt cửa hàng, tài khoản, danh mục, xem đơn và báo cáo |

## Chạy app

Cần Flutter 3.47 (Dart 3.13), JDK 17 trở lên và BE đang chạy. Tài khoản quản trị mặc định của BE:
`admin123` / `admin123`.

Bản Android build bằng Gradle 8.14.3, Android Gradle Plugin 8.13.2, Kotlin 2.3.20 — mức tối thiểu Flutter 3.47 chấp
nhận là Gradle 8.14, AGP 8.11.1, Kotlin 2.2.20 (thấp hơn thì `flutter run` báo lỗi ngay ở bước Gradle). Flutter còn
cảnh báo "sắp ngừng hỗ trợ" dưới Gradle 9.1 / AGP 9.0.1; lên AGP 9 phải đổi sang DSL mới, hiện tạm tắt bằng
`android.newDsl=false`, `android.builtInKotlin=false` trong `android/gradle.properties` (Flutter tự thêm).

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

App tự chọn địa chỉ BE (cổng `8080`, đường dẫn `/elsa-store/api`, xem `core/config/app_config.dart`):

| Chạy trên | Địa chỉ BE |
|---|---|
| Điện thoại thật (Android / iOS) | `http://<IPv4 Wi-Fi của laptop>:8080/elsa-store/api` |
| Android emulator | `http://10.0.2.2:8080/elsa-store/api` |
| Web, desktop, iOS simulator | `http://localhost:8080/elsa-store/api` |

- IPv4 của laptop nằm trong `lib/core/config/dev_host.dart`. Mỗi lần build Android (bấm Run trong IDE hay
  `flutter run`), task Gradle `writeDevHost` (`android/app/build.gradle.kts`) đọc dòng `IPv4 Address` của card
  Wi-Fi trong `ipconfig` rồi ghi lại file này, nên đổi mạng chỉ cần build lại. Không tìm thấy (máy không phải
  Windows, không có mạng) thì ghi `null` và điện thoại thật dùng địa chỉ của emulator.
- Lúc mở app, `AppConfig.init()` (`main.dart`, trước khi dựng DI) hỏi `device_info_plus` xem là máy thật hay
  emulator. Địa chỉ đang dùng in ra log (`BE: …`) và hiện ở **Cài đặt → Máy chủ**.
- Điện thoại thật phải cùng mạng Wi-Fi với laptop, và Windows Firewall phải cho phép cổng 8080 vào.
- Trỏ tới máy chủ khác thì truyền URL đầy đủ, ghi đè mọi trường hợp trên:

```bash
flutter run --dart-define=API_BASE_URL=http://192.168.1.10:8080/elsa-store/api
```

Mỗi khi sửa lớp có `@RoutePage`, `@injectable`, `@RestApi` hoặc `@freezed`, chạy lại
build_runner (hoặc để `dart run build_runner watch` chạy nền). Bộ sinh mã phải đủ mới để đọc được cú pháp Dart 3.13 của
Flutter 3.47 (bản cũ dừng ở `analyzer` 7 báo `Missing implementation of visitDotShorthandPropertyAccess` rồi treo):
build_runner 2.15, freezed 3 (class `@freezed` khai báo `abstract class X with _$X`), retrofit_generator 10 + retrofit
4.10, injectable_generator 2.11, auto_route_generator 10.3 (còn đi với auto_route 10). Thêm plugin có mã native
(Firebase, app_links, connectivity_plus…) thì phải dừng hẳn app rồi `flutter run` lại — hot
restart không nạp plugin mới.

## Cấu trúc

```
lib/
├── main.dart, app.dart   # DI, Firebase, locale tiếng Việt, router, phiên hết hạn, thông báo
├── core/
│   ├── bloc/        # LoadState, LoadCubit, PagedCubit, ActionResult, SafeEmit (bỏ emit sau khi cubit đã đóng)
│   ├── color/       # AppColors — bảng màu duy nhất; StatusTone cho trạng thái
│   ├── component/   # widget dùng chung: nút, thẻ, toast/hộp thoại, trạng thái
│   │                #   tải/lỗi/mất mạng/rỗng, danh sách phân trang, các widget cũ của app
│   ├── config/      # AppConfig: địa chỉ BE, timeout, đường dẫn ảnh
│   ├── constants/   # khoá lưu trữ, kích thước trang, danh sách tỉnh thành
│   ├── di/          # get_it + injectable (AppModule: Dio, storage, kết nối mạng)
│   ├── enums/       # enum khớp với BE (Role, NotificationType)
│   ├── navigation/  # AppRouter (auto_route), rootRouter
│   ├── network/     # Dio + làm mới token, ApiResponse, AppException, Paged, kiểm tra mạng
│   ├── storage/     # token (secure storage), SharedPreferences
│   ├── style/       # AppTextStyles, khoảng cách, bo góc, đổ bóng
│   ├── text/        # câu chữ tiếng Việt của các màn mới (lỗi, trạng thái, thông báo)
│   ├── theme/       # AppTheme Material 3 dựng từ color
│   └── utils/       # định dạng tiền/ngày, đọc JWT
└── features/<tính năng>/
    ├── data/          # datasources (Retrofit), models JSON, repositories
    ├── domain/        # entities, interface repository, use case
    └── presentation/  # cubit, màn hình @RoutePage, widget riêng
```

Tính năng: `splash`, `auth` (đăng nhập, đăng ký, quên mật khẩu, phiên), `shell` (khung tab của khách và
khung làm việc theo vai trò), `home`, `product`, `search` (tìm kiếm thật: lịch sử,
lọc danh mục / khoảng giá, sắp xếp), `cart`, `checkout` (báo giá, sổ địa chỉ, mã giảm giá, đặt hàng,
VNPay), `orders` (danh sách, chi tiết, tạo đơn tại quầy), `review` (đánh giá sản phẩm, phản hồi của cửa hàng),
`wishlist` (sản phẩm yêu thích), `profile`, `chat` (nhắn tin khách ↔ cửa hàng, thời gian thực), `ai` (trợ lý mua
sắm Gemini), `admin` (quản lý sản phẩm, danh mục, nhà cung cấp),
`promotion` (khuyến mãi của cửa hàng), `store` (đăng ký / theo dõi / duyệt cửa hàng, thông tin cửa hàng), `member` (nhân sự của cửa hàng,
tài khoản của ADMIN), `customer`, `report` (báo cáo, tổng quan), `inventory` (kho hàng, thẻ kho, phiếu
nhập), `settings`, `notification` (hộp thông báo,
push, deep link).

Mỗi feature khai báo API của mình bằng `@module` ngay trong file `data/datasources/*_api.dart`,
repository bằng `@LazySingleton(as: …)`, use case và cubit bằng `@injectable`.

## Vai trò và luồng vào app

Vào app **không cần đăng nhập**: `SplashScreen` khôi phục phiên (nếu có) rồi `SessionNavigator.homeFor`
đưa tới màn chính của vai trò; khách chưa đăng nhập vào thẳng trang chủ cửa hàng và xem sản phẩm thoải mái.
Chỉ khi cần tài khoản (giỏ hàng, đặt hàng, đơn hàng, hồ sơ) mới bị yêu cầu đăng nhập — tab được bọc bằng
`SignedInGate`, còn nút đặt hàng / thêm giỏ gọi `SessionNavigator.ensureSignedIn`, đăng nhập xong quay lại
đúng chỗ đang làm (`LoginRoute(popOnSuccess: true)`).

| Vai trò | Màn chính | Nội dung |
|---|---|---|
| Khách / `USER` | `MainBottomNavRoute` | Mua sắm, giỏ hàng, đơn hàng, tài khoản |
| `ADMIN` | `AdminShellRoute` | Tổng quan, xét duyệt cửa hàng, tài khoản (tìm theo tên đăng nhập / họ tên / email / SĐT, lọc vai trò, khoá / mở khoá), danh mục, xem đơn và báo cáo |
| `STORE_OWNER` | `StoreStatusRoute` → `StoreShellRoute` | Chưa được duyệt: chỉ có màn theo dõi hồ sơ (tự cập nhật, sửa và gửi lại khi bị từ chối). Đã duyệt: tổng quan, đơn hàng, sản phẩm, khách hàng, báo cáo, kho hàng, nhập hàng, nhà cung cấp, khuyến mãi, nhân sự, đánh giá của khách |
| `STORE_MANAGER` | `StoreShellRoute` | Như chủ cửa hàng, chỉ tạo được nhân viên |
| `STAFF` | `StaffShellRoute` | Đơn hàng + tạo đơn, sản phẩm (không xoá), khách hàng, trả lời đánh giá |

Khách bấm **Mở cửa hàng** (tab Tài khoản hoặc màn đăng nhập) để đăng ký chủ cửa hàng; ADMIN duyệt ở tab
Xét duyệt. Quyền hiển thị được suy ra từ `Role` (`core/enums/app_enums.dart`: `canDelete`,
`canViewReports`, `canManageMembers`…) nhưng BE mới là nơi chặn quyền thật.

**Báo cáo vi phạm** (`features/violation`): trang sản phẩm có nút "⋮" → **Báo cáo vi phạm** cho khách (chưa đăng nhập
thì mở màn đăng nhập; tài khoản cửa hàng / ADMIN không thấy): chọn lý do (hàng giả, sai mô tả, lừa đảo, hàng cấm, khác) và
ghi thêm. ADMIN: Thêm → **Báo cáo vi phạm** (`ViolationsScreen`, `/violations`, mở cả từ thông báo `elsastore://violations`
và dòng "Báo cáo vi phạm chờ xử lý" ở Việc cần làm) — lọc Chờ xử lý / Đã xử lý / Bỏ qua / Tất cả, mỗi thẻ có số báo cáo
đang chờ về cùng sản phẩm, nút **Hồ sơ cửa hàng** (để đình chỉ nếu cần), **Bỏ qua** / **Đã xử lý** kèm ghi chú gửi khách.

**Gợi ý cho bạn:** dải ở trang chủ ngay dưới "Đã xem gần đây" (`ForYouStrip`, `GET /home/for-you`): gửi id các sản phẩm vừa
xem trên máy, BE gộp thêm sản phẩm đã thả tim / đã mua khi đăng nhập; xem thêm sản phẩm thì dải tự tải lại; chưa có gợi ý
thì ẩn.

**Banner trang chủ:** ADMIN vào Thêm → **Banner trang chủ** (`BannerManagementScreen`, `/banners`) để thêm / sửa / xoá
banner (`BannerFormScreen`: ảnh ngang, tiêu đề, dòng phụ, chạm thì mở sản phẩm / cửa hàng / danh mục / tìm kiếm, thứ tự,
bật / tắt, hiện đến ngày). Trang chủ có băng chuyền `HomeBannerCarousel` tự chuyển 5 giây, chấm vị trí; chưa có banner
nào thì không chiếm chỗ. Banner trỏ tới danh mục mở màn Tìm kiếm lọc sẵn danh mục (`SearchScreen.initialCategoryId`).

**Đình chỉ cửa hàng:** ở hồ sơ một cửa hàng đã duyệt (`StoreApprovalDetailScreen`) ADMIN có nút **Đình chỉ cửa hàng**
(nhập lý do) / **Mở lại cửa hàng**; hồ sơ hiện dải đỏ "Đang bị đình chỉ từ … — lý do". Chủ / quản lý thấy dải đỏ ở đầu
Tổng quan (vẫn xử lý đơn đang có), nhận thông báo `STORE_SUSPENDED` / `STORE_REINSTATED`. Bảng xếp hạng ghi "bị đình chỉ".

## Phiên đăng nhập

`SessionCubit` (`features/auth/presentation/session/`) là nguồn sự thật duy nhất về người đang
dùng app (kèm cửa hàng và trạng thái duyệt của chủ / quản lý / nhân viên). `SplashScreen` gọi
`restore()` để khôi phục phiên từ secure storage. Access token hết hạn được làm mới tự động ở
`AuthInterceptor`; nếu refresh token cũng hết hạn, `SessionEvents.notifyExpired` đưa app về trang chủ
kèm màn đăng nhập và thông báo. Đăng xuất qua `SessionNavigator.logout`: gỡ thiết bị khỏi thông báo đẩy
trước, xoá phiên rồi về trang chủ ở chế độ khách.

Báo cáo dùng `fl_chart` và lưu tệp Excel qua `file_picker` (di động / desktop) hoặc tải xuống của trình
duyệt (web).

## Đặt hàng và thanh toán

Giá, khuyến mãi, mã giảm giá và tồn kho đều do BE tính; app không tự cộng tiền.

- **Giỏ hàng → `CheckoutScreen` (`/checkout`):** gọi `POST /orders/quote` để hiện giá gốc / giá sau khuyến mãi từng dòng,
  giảm cả đơn, mã giảm giá đang áp và cảnh báo vượt tồn kho; đổi địa chỉ hay mã thì báo giá lại. Mã sai giữ nguyên báo giá
  cũ và hiện lý do. Không đặt được khi chưa có địa chỉ hoặc còn dòng vượt tồn kho.
  Nút **Chọn mã** liệt kê mã của cửa hàng: mã dùng được lên đầu, mã chưa dùng được làm mờ kèm lý do ("Không áp dụng cho
  sản phẩm trong đơn", "Mua thêm … để dùng mã") theo đúng quy tắc của BE.
- **Sổ địa chỉ** (`AddressBookScreen`, `AddressFormScreen`): địa chỉ mặc định được chọn sẵn khi thanh toán.
- **Xu thưởng:** màn thanh toán có ô **Dùng xu** khi khách có xu (BE tính số xu dùng được — tối đa một nửa tiền hàng,
  1 xu = 1đ; đổi mã giảm giá vẫn giữ lựa chọn), dòng "Dùng N xu" trong tổng tiền và dòng "Nhận +N xu khi đơn hoàn thành".
  Chi tiết đơn tách dòng xu khỏi khoản giảm giá và ghi xu đã / sẽ nhận. Tài khoản → **Xu của tôi** (`CoinsScreen`,
  `/coins`): số dư, quy tắc, lịch sử nhận / dùng / hoàn / thu lại (cuộn tải thêm).
- **Điểm danh nhận xu** (`CheckInCard`, `CheckInCubit`): đầu màn Xu của tôi là dải 7 ngày (50, 50, 100, 100, 150, 150,
  500 xu) — ô đã nhận tô màu, ô "Hôm nay" viền cam; nút **Điểm danh +N xu** gọi `POST /coins/check-in`, xong báo "+N xu"
  và tải lại số dư / lịch sử (loại "Điểm danh"). Đã điểm danh thì hiện "Quay lại ngày mai để nhận +N xu". BE lỗi thì ẩn
  khối này, phần còn lại của màn vẫn dùng được. Bỏ lỡ một ngày thì chuỗi bắt đầu lại từ ngày 1.
- **Mời bạn bè** (`ReferralScreen`, `/referrals`, Tài khoản → Mời bạn bè): mã giới thiệu 6 ký tự, nút **Sao chép lời
  mời** (đoạn văn kèm mã để dán vào Zalo / Messenger), số bạn đã mời / đã mua hàng / xu đã nhận, cách nhận thưởng (theo
  quy tắc BE trả về), người đã giới thiệu mình (tên đã che); trong 7 ngày đầu khi chưa có đơn hoàn thành có ô **nhập mã
  của bạn bè**. Màn đăng ký có ô "Mã giới thiệu (nếu có)" không bắt buộc. Loại xu "Thưởng giới thiệu bạn bè" / "Quà chào
  mừng bạn mới", thông báo `REFERRAL_REWARD` mở màn Xu.
- **Hạng thành viên:** màn Xu của tôi có thẻ hạng (`TierCard`: Thành viên / Bạc / Vàng / Kim cương, xu x1 / x1,5 / x2 / x3)
  với thanh tiến độ "còn … để lên hạng …" và nút **Quyền lợi** mở bảng các hạng; số % nhận xu ở thẻ số dư theo hạng.
  Lên hạng thì nhận thông báo "Chúc mừng bạn lên hạng …", chạm mở thẳng màn Xu (`elsastore://coins`).
- **Phí giao hàng:** màn thanh toán có dòng "Phí giao hàng" (hoặc "Miễn phí") và gợi ý "Mua thêm … để được miễn phí giao
  hàng" theo báo giá của BE; tổng thanh toán (và số tiền VNPay) đã gồm phí giao. Trang sản phẩm ghi chính sách giao của
  cửa hàng (đọc từ dữ liệu chi tiết sản phẩm), chi tiết đơn có dòng phí giao. Chủ / quản lý đặt phí và mức miễn phí ở **Thông tin cửa hàng**
  (`ShippingSettingsCard`); nhân viên chỉ xem. Báo cáo ghi thêm phí giao khách trả dưới thẻ Giảm giá.
- **VNPay** (`VnPayFlow`): trên điện thoại trang VNPay mở trong WebView, app chặn địa chỉ trả về
  `/payment/vn-pay-callback` và gửi nguyên tham số cho BE kiểm chữ ký — app không tự báo "đã trả". Trên web mở tab mới rồi
  đọc trạng thái đơn từ BE. Kết quả hiện ở `OrderResultScreen`; đơn VNPay chưa trả có nút trả lại ở chi tiết đơn.
- Chi tiết đơn chỉ hiện các nút chuyển trạng thái BE cho phép (`allowedNextStatuses`).
- **Tạm nghỉ bán**: chủ / quản lý bật ở **Thông tin cửa hàng** (`StorePauseCard`, kèm lời nhắn). Trang sản phẩm và trang
  cửa hàng hiện "Cửa hàng đang tạm nghỉ…", nút Thêm vào giỏ / Mua ngay bị khoá; BE cũng từ chối báo giá và đặt đơn.
- **Mua lại**: đơn đã hoàn thành hoặc đã huỷ có nút mở thẳng màn thanh toán với đúng các món cũ (giá, khuyến mãi, tồn kho
  được báo giá lại; sản phẩm đã ngừng bán thì BE báo lỗi rõ ràng).
  Nút phụ **Thêm lại vào giỏ** (`addOrderToCart`, `POST /orders/{id}/reorder`) gộp các món vào giỏ để mua cùng món khác:
  giỏ đang có hàng cửa hàng khác thì hỏi xoá giỏ cũ (`replace=true`), món hết hàng / ngừng bán / thiếu số lượng được liệt kê
  trước khi mở giỏ hàng.
- **Ghi chú nội bộ** (`InternalNoteCard`, chi tiết đơn phía cửa hàng; `PUT /orders/{id}/internal-note`): ghi / sửa / xoá ghi
  chú riêng của cửa hàng (≤ 1000 ký tự), hiện người ghi và lúc ghi; khách không bao giờ thấy, ADMIN chỉ xem khi có.
- **Trạng thái đơn:** Chờ xác nhận → Đã xác nhận → **Đang giao** (tím) → Hoàn thành, hoặc Đã huỷ. Cửa hàng bấm **Giao cho
  đơn vị vận chuyển** (đơn tại quầy không có bước này), rồi **Đã giao xong**; giao không thành thì huỷ để hàng về kho.
  Khách thấy nút **Đã nhận được hàng** khi đơn đang giao. Danh sách đơn có thêm bộ lọc "Đang giao", tổng quan có dòng
  "Đơn đang giao" trong Việc cần làm.
- **Mã vận đơn** (`TrackingSheet`, `TrackingCard`): bấm **Giao cho đơn vị vận chuyển** mở sheet chọn đơn vị (GHN, GHTK,
  Viettel Post, J&T, SPX, VNPost, Ninja Van, tự giao hoặc tự nhập) và mã vận đơn (không bắt buộc; chỉ chữ không dấu,
  số và `- _ . /`, tự viết hoa) — sheet này cũng là bước xác nhận giao. Chi tiết đơn có khối **Vận chuyển** (đơn vị, mã,
  nút sao chép mã); phía cửa hàng có nút **Sửa / Nhập mã** khi đơn đang giao (`PUT /orders/{id}/tracking`, khách nhận
  thông báo mã mới). Đơn hoàn thành vẫn giữ mã để khách tra lại.
- **Huỷ đơn kèm lý do** (`CancelReasonSheet`): khách và cửa hàng chọn lý do gợi ý hoặc tự nhập (≤ 255 ký tự) — sheet này
  cũng là bước xác nhận huỷ. Lý do hiện ở đầu chi tiết đơn và trong thông báo gửi bên kia.
- **Hành trình đơn hàng** (`OrderTimelineView`): các mốc mới nhất ở trên, kèm giờ và ai làm ("Bạn" / "Cửa hàng" phía
  khách, tên nhân viên phía cửa hàng), ghi chú như "Đã thanh toán qua VNPay" hay lý do huỷ.

## Doanh thu, kho và nhập hàng (phía cửa hàng)

Chỉ chủ và quản lý thấy; doanh thu tính trên đơn đã hoàn thành, ghi nhận vào **ngày hoàn thành** (xem README BE).

| Màn | Vào từ đâu | Nội dung |
|---|---|---|
| Tab **Tổng quan** (`DashboardTab`) | Tab đầu của khung cửa hàng | Doanh thu hôm nay (so với hôm qua), tháng này (so với cùng kỳ tháng trước), lợi nhuận gộp tháng, đơn đặt hôm nay; **Mục tiêu tháng** (chủ / quản lý: thanh tiến độ, % đạt, mỗi ngày còn lại cần bán bao nhiêu, dự báo cả tháng theo tốc độ hiện tại — kịp hay thiếu bao nhiêu; nút Đặt / Sửa / Bỏ mục tiêu, `PUT /reports/revenue-target`); **Việc cần làm** — **đơn chờ quá 12 giờ** (đỏ, BE cũng gửi tin nhắc `ORDER_PENDING_REMINDER` gộp theo cửa hàng), đơn chờ xác nhận / chờ giao, sản phẩm hết / sắp hết (chạm mở đúng danh sách đã lọc); biểu đồ doanh thu 7 ngày |
| `ReportsScreen` (`/reports`) | Thêm → Báo cáo, Truy cập nhanh | Chọn kỳ; **nhận xét kỳ này** (AI tóm tắt, điểm nổi bật, việc nên làm); doanh thu, **lợi nhuận gộp, biên lợi nhuận, giá vốn**, số đơn — kèm % so với **kỳ liền trước cùng độ dài**; cảnh báo khi còn món bán ra chưa có giá vốn; doanh thu theo ngày/tuần/tháng/năm, sản phẩm bán chạy (kèm lãi gộp), danh mục, **kênh bán & cách trả tiền**, khách hàng, nhân viên, tỷ lệ huỷ, hàng sắp hết, **khách mới & quay lại** (số khách, doanh thu, % doanh thu từ khách mới — `GET /reports/customer-mix`, `CustomerMixView`), **nên nhập thêm** (hàng sẽ hết trong 2 tuần theo tốc độ bán 30 ngày qua: tồn, bán ~x/ngày, còn bao lâu thì hết, số nên nhập để đủ bán 30 ngày, tiền nhập ước tính — `GET /reports/restock-suggestions`, `RestockRow`), **giờ vàng** (bản đồ nhiệt 7 thứ × 24 giờ theo lúc đặt, trừ đơn huỷ, kèm câu "Đông khách nhất: Thứ bảy, 20:00–21:00" — `GET /reports/sales-by-time`), **hàng chậm bán** (còn tồn mà 30 ngày không có đơn: vốn tồn, bán lần cuối bao lâu / chưa bán lần nào, đang ẩn — `GET /reports/slow-movers`, không theo kỳ đang chọn), **lượt xem & chuyển đổi** (10 sản phẩm được khách mở nhiều nhất, số đơn, % chuyển đổi — `GET /reports/product-views`); xuất Excel. ADMIN xem toàn sàn có thêm **Xếp hạng cửa hàng** (10 cửa hàng đầu theo doanh thu kỳ: thị phần, số đơn xong, tỷ lệ huỷ, điểm đánh giá, đang tạm nghỉ — chạm để mở báo cáo riêng của cửa hàng, `GET /reports/stores`) |
| `InventoryScreen` (`/inventory`) | Thêm → Kho hàng, Truy cập nhanh, Việc cần làm | Giá trị tồn theo giá vốn / giá bán, lọc Sắp hết / Hết hàng / Chưa theo dõi, tìm theo tên / SKU / màu / size; chạm một biến thể để **kiểm kê** (số đếm thực tế, mức cảnh báo, giá vốn, lý do), xem **thẻ kho** hoặc ngừng theo dõi kho |
| `StockHistoryScreen` | Kho hàng → Thẻ kho | Mọi lần nhập / bán / hoàn / kiểm kê kèm tồn sau thay đổi; chạm mã đơn hoặc mã phiếu để mở chứng từ |
| `PurchaseOrdersScreen` (`/purchase-orders`) | Thêm → Nhập hàng, nút ở đầu Kho hàng | Phiếu nhập theo trạng thái Nháp / Đã nhập kho / Đã huỷ |
| `PurchaseOrderEditorScreen` | Nút **Tạo phiếu nhập**, nút **Sửa** của phiếu nháp | Chọn nhà cung cấp, thêm sản phẩm từ kho (giá nhập gợi ý = giá vốn hiện tại), sửa số lượng / giá nhập; lưu là phiếu **nháp** |
| `PurchaseOrderDetailScreen` | Danh sách phiếu, thẻ kho | Phiếu nháp: **Nhập kho** (cộng kho, tính lại giá vốn bình quân, khoá phiếu), sửa, huỷ, xoá; phiếu đã nhập chỉ xem |

Biến thể **chưa theo dõi kho** bán không giới hạn; lần kiểm kê hoặc nhập hàng đầu tiên bắt đầu theo dõi. Màn Đơn hàng
(khách và cửa hàng) tải **theo trang** từ `GET /orders/page` (`OrdersCubit`), có ô tìm theo mã đơn / tên / số điện thoại
(tìm trên BE, chờ 0,4 giây sau khi gõ), bộ lọc trạng thái kèm số đơn từ `GET /orders/counts` ("Chờ xác nhận (3)") và mở
được với bộ lọc chọn sẵn (`OrdersRoute(initialFilter: 1)`); có thông báo mới hoặc quay về từ chi tiết đơn thì tải lại
ngầm (`PagedCubit.refresh`). Chủ / quản lý / ADMIN có nút **Xuất Excel** trên màn Đơn hàng: chọn hôm nay / 7 ngày / tháng
này / tháng trước / tất cả, tệp lấy đúng trạng thái và từ khoá đang lọc.

**Khuyến mãi** (`PromotionManagementScreen`, `PromotionFormScreen`): lọc theo Đang chạy / Sắp diễn ra / Đã kết thúc / Tạm
dừng; form chọn mức giảm (tiền / %), **kiểu áp dụng** (giảm giá sản phẩm — chọn sản phẩm bằng bảng chọn nhiều, tìm không
phân biệt dấu; giảm cả đơn — đơn tối thiểu; mã giảm giá — tuỳ chọn giới hạn sản phẩm), ngày bắt đầu / kết thúc (để trống =
không giới hạn), bật / tạm dừng. Sản phẩm được lưu cùng lúc với khuyến mãi.

**Quản lý sản phẩm** (`ProductManagementScreen`): ô tìm lọc ngay trên máy theo tên / danh mục / mô tả, không phân biệt
dấu ("giay" ra "Giày"); ô Mô tả có nút **Viết mô tả bằng AI** (xem mục trợ lý AI); form sửa có công tắc **Đang bán** — tắt thì sản phẩm bị ẩn với khách (thẻ có nhãn ĐANG ẨN), BE
giữ nguyên trạng thái khi app không gửi `status`.

**Phân nhóm khách** (`CustomerSegmentsScreen`, `/customer-segments`, nút 📈 trên thanh tiêu đề màn Khách hàng — chỉ chủ / quản
lý): chip có số khách mỗi nhóm (VIP, Thân thiết, Mới, Sắp rời bỏ, Lâu không mua — `GET /customers/segments`, tính theo đơn đã
hoàn thành ở cửa hàng); chọn một nhóm thì hiện điều kiện vào nhóm và gợi ý chăm sóc; thẻ khách có số đơn, tổng chi, lần mua
cuối. Khi chọn một nhóm có khách: nút **Gửi ưu đãi cho nhóm này** mở form lời nhắn (gợi ý sẵn theo nhóm, ≤ 300 ký tự) và
chọn kèm một mã giảm giá **đang chạy** (`SegmentOfferForm`) → `POST /customers/segments/{segment}/offers`; nút 🕘 trên thanh
tiêu đề xem các lần đã gửi; nút ⬇ tải danh sách khách của nhóm đang chọn ra Excel (`GET /customers/segments/export`). Khách nhận thông báo `STORE_OFFER` (mở trang cửa hàng) và tắt được ở nhóm "Ưu đãi từ cửa hàng".

**Nhập từ Excel** (`ProductImportScreen`, `/products/import`, nút tải lên trên thanh tiêu đề màn Quản lý sản phẩm — chỉ
chủ / quản lý): (1) **Tải tệp mẫu** (lưu `mau-nhap-san-pham.xlsx` bằng `FileSaver`), (2) **Chọn tệp Excel** (`SpreadsheetPicker`,
chỉ .xlsx) — app gửi `dryRun=true` để xem trước: hợp lệ thì báo sẽ tạo bao nhiêu sản phẩm / phân loại / theo dõi kho, có
lỗi thì liệt kê "Dòng N: …" và chưa ghi gì; (3) **Nhập vào cửa hàng** → đóng màn, danh sách sản phẩm tải lại.

**Ảnh sản phẩm** (`ProductImagesScreen`, mở từ nút ảnh trên thẻ sản phẩm, khung ảnh trống "chạm để thêm" hoặc nút ảnh ở
màn chi tiết sản phẩm): lưới bộ ảnh (tối đa 10), nhãn **Ảnh đại diện**; chạm ảnh để đặt làm ảnh đại diện hoặc gỡ (gỡ ảnh
đại diện thì ảnh còn lại đầu tiên thay vào). **Thêm ảnh** chọn nhiều ảnh bằng `file_picker` (thư viện ảnh trên điện thoại,
hộp thoại chọn tệp trên web), bỏ ảnh quá 5MB và phần vượt 10 ảnh rồi báo lại, tải **từng ảnh một** để không vượt giới hạn
30MB/request của BE. Ở màn phân loại, chạm ô ảnh / cỡ của một phân loại để **đổi ảnh phân loại**. Chủ, quản lý, nhân viên
đều dùng được.

**Ảnh đại diện:** ở Tài khoản chạm ảnh tròn để chọn ảnh mới hoặc gỡ ảnh (`POST/DELETE /users/me/avatar`); `AppAvatar`
nhận `imageUrl` (lỗi / chưa có thì hiện chữ cái đầu) nên ảnh hiện cả ở đánh giá và hộp thư chat của cửa hàng.

**Ảnh cửa hàng:** màn Thông tin cửa hàng có thẻ ảnh đại diện (logo) — chủ / quản lý chọn ảnh hoặc gỡ ảnh, nhân viên chỉ
xem; ảnh hiện ở trang cửa hàng công khai và khung chat. Bộ chọn ảnh (`ImageFilePicker`, `core/utils`) dùng chung cho
ảnh sản phẩm, ảnh phân loại và logo.

## Tài khoản: quên và đổi mật khẩu

- **Quên mật khẩu** (nút "Quên mật khẩu?" ở màn đăng nhập, điền sẵn tên đã gõ): `PasswordRecoveryScreen` (tên đăng nhập
  hoặc email) → `PasswordCodeScreen` (mã 6 số trong email; đủ 6 số tự kiểm; "Gửi lại mã" sau 60 giây đếm ngược) →
  `NewPasswordScreen` → quay về màn đăng nhập. Máy thử chưa cấu hình mail: lấy mã trong log BE (xem README BE).
- **Đổi mật khẩu** (`ChangePasswordScreen`): ở Cài đặt của khách và tab Thêm / Tài khoản của mọi vai trò cửa hàng và
  ADMIN. BE đăng xuất các thiết bị khác và trả cặp token mới — app lưu ngay nên máy đang dùng vẫn giữ đăng nhập.
- `SettingsScreen`: đổi mật khẩu, **xoá tài khoản** (chỉ khách), hộp thông báo, tuỳ chọn thông báo, nhận thông báo khi
  tắt app (Android), thông tin ứng dụng.
- **Xoá tài khoản** (yêu cầu của Google Play / App Store): Cài đặt → Xoá tài khoản → giải thích những gì bị xoá, nhập lại
  mật khẩu → `POST /users/me/delete`; xong thì đăng xuất về cửa hàng ở chế độ khách. Còn đơn đang xử lý thì BE từ chối và
  app báo "Bạn còn đơn hàng đang xử lý…".

## Tìm kiếm

Tab **Tìm kiếm** (`SearchScreen`) gọi `POST /products/search`: chưa nhập gì thì hiện tìm gần đây (lưu trên máy, tối đa 10,
xoá từng mục hoặc tất cả) và danh mục gợi ý (mọi danh mục, danh mục con đứng sau danh mục gốc); đã tìm thì lưới sản phẩm (giá khuyến mãi, hết hàng), số kết quả, sắp xếp
(mới nhất, giá, tên), bộ lọc danh mục / khoảng giá và tự tải trang sau khi cuộn. "Xem tất cả" ở trang chủ mở
`SearchRoute(showAll: true)`. Tìm "giày" hay "giay" như nhau nhờ collation không phân biệt dấu của MySQL.

**Danh mục riêng của cửa hàng, 2 tầng** (`CategoryManagementScreen`, chủ / quản lý → Thêm → Danh mục sản phẩm hoặc nút Danh
mục ở Tổng quan; ADMIN không còn quản lý danh mục chung): danh sách dạng cây — mỗi thẻ là
một danh mục cha (tầng 1) ghi số danh mục con và số sản phẩm, chạm để mở các danh mục con (tầng 2) và nút "Thêm danh mục con
vào …" (điền sẵn cha). Nút nổi thêm danh mục cha; form sửa chọn "Thuộc danh mục cha" chỉ trong các danh mục tầng 1 (danh
mục cha đang có con thì khoá ô này). Ô tìm kiếm lọc cả cha lẫn con (mở sẵn nhóm khớp). Xoá danh mục còn con / còn sản phẩm
bị chặn ngay trên app kèm lời nhắc; lỗi từ BE (tên trùng cùng cấp, tầng 3…) hiện bằng tiếng Việt.
Form sản phẩm chọn được mọi danh mục của cửa hàng (danh mục con hiện "Cha › Con"). Trang chủ / tìm kiếm của khách vẫn duyệt
toàn sàn: BE gộp danh mục cùng tên của các cửa hàng thành một mục.

Dải **Danh mục** ở trang chủ có chip "Tất cả" rồi các danh mục gốc (`CategoryTree.roots`); chọn danh mục gốc thì BE trả
cả sản phẩm của danh mục con. Đổi chip không hiện vòng tải toàn màn nên trang không nhảy về đầu; kết quả của chip bấm
trước về muộn bị bỏ.

**Đổi / trả hàng** (`features/returns`): đơn đã hoàn thành còn trong hạn (`returnDeadline` của BE, mặc định 7 ngày) có nút
**Yêu cầu trả hàng** → `ReturnFormScreen` (chọn món và số lượng, lý do gợi ý hoặc tự nhập, mô tả); gửi xong mở
`ReturnDetailScreen`. Khách xem / huỷ yêu cầu ở Tài khoản → **Trả hàng của tôi**. Cửa hàng mở **Yêu cầu trả hàng** (menu
chủ / quản lý / nhân viên, Việc cần làm ở tổng quan) lọc Chờ duyệt / Đã duyệt / Đã hoàn tiền / Bị từ chối; chi tiết chỉ
hiện nút BE cho phép: duyệt (nhắn cách gửi hàng), từ chối (bắt buộc lý do), **Đã nhận hàng và hoàn tiền** (chủ / quản lý,
nhập số tiền, mặc định số gợi ý). Báo cáo có thẻ "Hoàn tiền trả hàng" khi kỳ có hoàn tiền.

**Trang cửa hàng** (`StorePageScreen`, `/shops/:storeId`): chạm tên cửa hàng ở trang sản phẩm để xem thông tin cửa hàng,
★ điểm trung bình (số đánh giá), số sản phẩm, đã bán, chính sách giao hàng, giới thiệu, nút **Nhắn tin với cửa hàng** và
lưới mọi sản phẩm đang bán (sắp xếp mới nhất / giá / tên, cuộn tải thêm).

**So sánh sản phẩm** (`features/compare`, `CompareScreen` `/compare`): nút ⇄ trên thanh tiêu đề trang sản phẩm thêm / bỏ sản
phẩm khỏi danh sách so sánh (`CompareList`, tối đa 3, giữ trong phiên chạy app, có số trên biểu tượng); thêm sản phẩm thứ hai
thì mở màn so sánh. Bảng cuộn ngang (máy hẹp vẫn đọc được): ảnh + tên (chạm mở sản phẩm), giá thấp nhất – cao nhất của
các phân loại, điểm đánh giá, đã bán, cửa hàng, danh mục, màu, cỡ, tình trạng hàng, phí giao; nút ✕ bỏ từng cột. Không cần
API mới — dùng chi tiết sản phẩm và tổng quan đánh giá có sẵn.

**Đã xem gần đây** (`features/recent`): mỗi lần mở trang sản phẩm, sản phẩm được ghi vào danh sách trên máy (tối đa 20,
mới nhất trước, không trùng, không cần đăng nhập); trang chủ hiện dải "Đã xem gần đây" với nút xoá lịch sử. Giá và tồn
kho mới nhất do trang chi tiết tải lại từ BE.

Các màn mẫu không nối với BE (flash sale, live, story, tìm bằng ảnh, nút đăng nhập Google / Facebook / Apple…) đã được gỡ
khỏi app; đánh giá, yêu thích và đã xem gần đây nay là tính năng thật.

**Gợi ý khi gõ:** từ 2 ký tự, ngừng gõ 0,3 giây thì app gọi `GET /search/suggestions` (`SearchSuggestionsCubit`, kết
quả của chữ cũ về muộn bị bỏ) và thay vùng kết quả bằng danh sách: "Tìm \"…\"", tên sản phẩm gợi ý (chạm = tìm luôn),
cửa hàng khớp tên (chạm mở trang cửa hàng). Tìm xong hoặc xoá chữ thì ẩn gợi ý.

## Đánh giá và yêu thích

- **Trang sản phẩm**: số sao trung bình cạnh giá; phần **Đánh giá** (điểm trung bình, phân bố 1–5 sao, 3 đánh giá mới
  nhất kèm phản hồi của cửa hàng) và **Xem tất cả** mở `ProductReviewsScreen` (lọc theo số sao, cuộn tải thêm). Khách đã
  nhận hàng thấy nút **Viết đánh giá** / **Sửa đánh giá của bạn** và nút xoá (`ReviewFormSheet`: chọn sao, nhận xét ≤ 1000 ký tự); chưa mua
  thì có dòng nhắc. Thẻ sản phẩm ở trang chủ và kết quả tìm kiếm có huy hiệu ★ điểm (số đánh giá) · Đã bán 1,2k;
  trang sản phẩm ghi "Đã bán N" cạnh số đánh giá.
- **Trang chủ**: banner tĩnh ("GIẢM GIÁ ĐẾN 50%", ảnh Unsplash) được thay bằng dữ liệu thật từ `GET /home/highlights`:
  dải **Đang giảm giá** (nhãn "Giảm đến X%" theo mức giảm lớn nhất) và **Bán chạy** (`HomeHighlightsSection`); dải trống
  thì ẩn; kéo xuống để tải lại cả trang.
- **Mã giảm giá ở trang sản phẩm**: dưới giá có dải "Mã giảm giá của cửa hàng" (`StoreCoupons`) chỉ gồm mã dùng được
  cho sản phẩm này (`productIds` rỗng hoặc chứa sản phẩm); chạm để sao chép mã rồi dán ở bước thanh toán. Khách chưa
  đăng nhập cũng thấy. Trang cửa hàng hiện mọi mã đang chạy của cửa hàng.
- **Đếm ngược khuyến mãi**: dưới giá ở trang sản phẩm, khuyến mãi có hạn (`promotionEndsAt` từ BE, theo phân loại đang
  chọn) hiện "Kết thúc sau 05:12:30" đếm từng giây khi còn ≤ 3 ngày, xa hơn thì "Áp dụng đến hết 30/10/2026"
  (`PromotionCountdown`).
- **Sản phẩm tương tự**: cuối trang sản phẩm có dải cuộn ngang (`RelatedProducts`, lấy từ `GET /products/{id}/related`);
  ẩn khi không có hoặc lỗi. Thẻ nhỏ `ProductMiniCard` dùng chung với dải "Đã xem gần đây". Chạm ảnh sản phẩm để xem
  toàn màn hình.
- **Chia sẻ**: nút chia sẻ ở trang sản phẩm và trang cửa hàng sao chép liên kết http `…/app-links/products/{id}` /
  `…/app-links/stores/{id}` (`ShareLinks`) — dán vào Zalo / Messenger bấm được, mở thẳng app. Liên kết sản phẩm / cửa hàng
  (`elsastore://products/{id}`, `elsastore://stores/{id}`) mở được cả khi chưa đăng nhập.
- **Hướng dẫn chọn size** (`SizeGuide`): sản phẩm có phân loại size giày (số 30–50) hiện nút cạnh "Phân loại" → bảng quy
  đổi EU / chiều dài chân / UK / US nam / US nữ (size đang bán tô đậm) và ô nhập chiều dài bàn chân để gợi ý size, báo
  sản phẩm có size đó không. Số liệu tham khảo, chỉ ở app.
- **Khách mua sản phẩm này cũng mua**: dải gợi ý thứ hai ngay trên "Sản phẩm tương tự" (cùng widget `RelatedProducts` với
  `ProductSuggestion.boughtTogether`, lấy từ `GET /products/{id}/bought-together`), ẩn khi chưa có đơn nào mua kèm.
- **Đánh giá hữu ích**: dưới mỗi đánh giá của người khác có nút 👍 **Hữu ích (n)** (bấm lại để bỏ; khách chưa đăng nhập
  được mời đăng nhập; đánh giá của chính mình và tài khoản cửa hàng chỉ thấy số lượt). Màn tất cả đánh giá có chip
  **Hữu ích nhất** (kết hợp được với lọc sao / có ảnh).
- **Chi tiết đơn đã hoàn thành** (khách): mỗi món có nút **Đánh giá** mở thẳng form.
- **Thưởng xu đánh giá**: form đánh giá hiện lời mời "+N xu" khi BE còn thưởng cho sản phẩm (100 xu viết đánh giá, 200
  xu lần đầu kèm ảnh); gửi xong báo "Cảm ơn bạn đã đánh giá! +300 xu" (cộng cả lần viết và lần thêm ảnh).
- **Ảnh trong đánh giá**: form đánh giá cho đính kèm tối đa 5 ảnh (bỏ ảnh quá 5MB, gỡ ảnh cũ bằng nút ×); gửi đánh giá
  xong app gỡ ảnh bị bỏ và tải từng ảnh mới. Ảnh hiện dưới mỗi đánh giá, chạm mở `ImageViewer` (vuốt chuyển ảnh, chụm để
  phóng to). Danh sách đánh giá có chip **Có ảnh**; trang sản phẩm có nút "Xem n đánh giá có ảnh".
- **Cửa hàng**: mục **Đánh giá của khách** (`StoreReviewsScreen`, trong menu của chủ / quản lý / nhân viên) — lọc **Chưa trả
  lời** và số sao; chạm một đánh giá để trả lời hoặc sửa phản hồi (khách và mọi người đều thấy).
- **Yêu thích**: nút trái tim (`FavoriteButton`) trên thẻ sản phẩm và trang sản phẩm; khách chưa đăng nhập bấm thì được
  mời đăng nhập rồi quay lại. `WishlistCubit` (singleton) giữ tập id đã thả tim, tự tải lại khi đổi tài khoản và xoá khi
  đăng xuất / vào bằng tài khoản cửa hàng. Danh sách ở Tài khoản → **Sản phẩm yêu thích** (`WishlistScreen`).
- **Theo dõi cửa hàng**: trang cửa hàng có nút **Theo dõi / Đang theo dõi** và số người theo dõi; khách chưa đăng nhập
  bấm thì mở màn đăng nhập, tài khoản cửa hàng không thấy nút. Danh sách ở Tài khoản → **Cửa hàng đang theo dõi**
  (`FollowingStoresScreen`, `/following-stores`); chạm mở trang cửa hàng để bỏ theo dõi.
- **Hỏi đáp sản phẩm** (`features/question`): trang sản phẩm có mục **Hỏi đáp (n)** dưới phần đánh giá — 3 câu mới nhất,
  "Xem tất cả" mở `ProductQuestionsScreen` (`/products/questions`), nút **Đặt câu hỏi** cho khách (chưa đăng nhập thì mở
  màn đăng nhập; tài khoản cửa hàng không thấy nút). Câu vừa hỏi hiện ngay với nhãn "Chờ cửa hàng trả lời" (chỉ người hỏi
  thấy), xoá được câu của mình. Phía cửa hàng: menu **Câu hỏi của khách** (`StoreQuestionsScreen`, `/store-questions`) lọc
  "Chưa trả lời" / "Tất cả", trả lời hoặc sửa câu trả lời trong bottom sheet, gỡ câu hỏi spam; tổng quan có dòng "Câu hỏi
  chưa trả lời" trong Việc cần làm.

## Thông báo, push và deep link

- **Tuỳ chọn thông báo** (`NotificationSettingsScreen`, `/notification-settings`): khách vào từ Cài đặt, người của cửa hàng
  vào từ menu. Mỗi nhóm một công tắc, gạt là lưu ngay (`PUT /notifications/settings`), lỗi thì công tắc trở lại như cũ.
  Khách: sản phẩm yêu thích giảm giá, sản phẩm mới của cửa hàng theo dõi, có hàng trở lại, cửa hàng trả lời, nhắc giỏ
  hàng; cửa hàng:
  đánh giá và câu hỏi mới. Tin đơn hàng, thanh toán, trả hàng luôn gửi.

- **Trong app:** chuông ở đầu trang chủ và trang quản lý (`NotificationBell`), hộp thông báo
  `NotificationsScreen`. `AppEventsListener` (bọc `MaterialApp` trong `app.dart`) đếm thông báo
  chưa đọc mỗi 45 giây và khi quay lại app, có thông báo mới thì hiện toast — hoạt động cả khi
  chưa cấu hình Firebase và trên web.
- **Push (Firebase Cloud Messaging):** `PushService` tự tắt nếu thiếu cấu hình. Để bật trên Android:
  1. Tạo project Firebase, thêm app Android với package `com.example.flutter_skeleton`
     (xem `applicationId` trong `android/app/build.gradle.kts`).
  2. Tải `google-services.json` đặt vào `android/app/` (plugin Google Services chỉ được áp dụng
     khi file này tồn tại). Hoặc truyền
     `--dart-define=FIREBASE_API_KEY=… FIREBASE_APP_ID=… FIREBASE_MESSAGING_SENDER_ID=… FIREBASE_PROJECT_ID=…`.
  3. Cấu hình `FIREBASE_CREDENTIALS` cho BE (xem README BE) rồi `flutter run` lại.

  Sau khi đăng nhập, app xin quyền thông báo và gửi token lên `POST /notifications/devices`;
  đăng xuất thì gỡ token. iOS cần thêm `GoogleService-Info.plist` và bật *Push Notifications*
  trong Xcode (`Info.plist` đã khai báo sẵn `UIBackgroundModes → remote-notification`). Web không nhận push, chỉ có
  thông báo trong app.
- **Khi app chạy nền hoặc đã tắt:** hệ điều hành tự hiện thông báo (BE gửi FCM có khối `notification`, ưu tiên cao). `MainActivity.kt`
  tạo kênh `elsa_store_alerts` mức ưu tiên cao nên thông báo bật lên đầu màn hình kèm âm thanh; icon đơn sắc
  `ic_stat_notification` và màu chủ đạo khai báo trong `AndroidManifest.xml`. Chạm thông báo mở đúng màn (tin nhắn, đơn
  hàng, duyệt cửa hàng…) nhờ `onMessageOpenedApp` / `getInitialMessage`. App đang mở thì hiện toast thay vì thông báo hệ
  thống; tin chat khi app ra nền được BE đẩy qua FCM vì lúc đó `ChatHub` đã ngắt WebSocket.
- **Khi đã vuốt tắt app (Android):** Xiaomi/Redmi/POCO, Oppo/Realme, Vivo, Huawei… chặn thông báo của app đã tắt nếu chưa bật
  *Tự khởi chạy* và bỏ giới hạn pin. Màn **Nhận thông báo khi tắt app** (`NotificationSetupScreen`, mục trong tab
  Tài khoản / Thêm của mọi vai trò, chỉ hiện trên Android) đọc trạng thái qua kênh native `elsa_store/notification_setup`
  (`NotificationSetup.kt`: quyền thông báo, tối ưu pin, app-op Autostart 10008 của MIUI), có nút mở đúng trang cài đặt
  của từng hãng, xin bỏ tối ưu pin, cùng nút **Gửi thông báo thử** (`POST /notifications/devices/test`, tới sau 10 giây — kịp
  vuốt tắt app để thử). Sau lần đăng nhập đầu, máy còn thiếu quyền thì app hỏi một lần
  (`AppEventsListener`, nhớ bằng `notification.background_setup_asked`). Lưu ý khi thử: dừng app bằng nút Stop của IDE là
  *force stop* — Android không giao thông báo cho app đã force stop đến khi mở lại; hãy mở app từ biểu tượng rồi vuốt tắt.
- **Deep link `elsastore://`:** khai báo trong `AndroidManifest.xml` và `Info.plist`, nhận bằng
  `app_links` (`DeepLinkService`) và mở màn bằng `AppLinkNavigator` (`orders`, `notifications`, `store-status`, `store-registrations/{id}`, `chat/{id}`).
  Email chứa link `http(s)` tới trang `/app-links/...` của BE, trang đó chuyển sang
  `elsastore://`. Thử trên emulator:

  ```bash
  adb shell am start -W -a android.intent.action.VIEW -d "elsastore://orders" com.example.flutter_skeleton
  ```

### Khi nào có thông báo và email

| Sự kiện | Ai nhận | Kênh |
|---|---|---|
| Khách đặt đơn | Khách | Trong app + push + email xác nhận |
| Khách đặt đơn | Chủ, quản lý, nhân viên của cửa hàng | Trong app + push ("Có đơn hàng mới") |
| Đơn được xác nhận / đang giao / huỷ (kèm lý do) / hoàn thành | Khách | Trong app + push + email |
| Khách tự huỷ đơn / bấm đã nhận hàng | Chủ, quản lý, nhân viên của cửa hàng | Trong app + push |
| Sản phẩm vừa sắp hết / hết hàng sau một đơn | Chủ, quản lý | Trong app + push, chạm mở **Kho hàng** lọc "Sắp hết" (`elsastore://inventory`) |
| Khách gửi yêu cầu trả hàng / yêu cầu được xử lý | Cửa hàng / khách | Trong app + push, chạm mở **Yêu cầu trả hàng** (`elsastore://returns`) |
| Khách viết đánh giá mới | Chủ, quản lý, nhân viên | Trong app + push, chạm mở **Đánh giá của khách** (`elsastore://reviews`) |
| Cửa hàng trả lời đánh giá | Khách | Trong app + push, chạm mở **trang sản phẩm** (`elsastore://products/{id}`; tên, ảnh, cửa hàng lấy từ dữ liệu chi tiết) |
| Sản phẩm đã thả tim có hàng trở lại | Khách | Trong app + push, chạm mở **trang sản phẩm** (`elsastore://products/{id}`) |
| Sản phẩm đã thả tim vừa được giảm giá | Khách | Trong app + push, chạm mở **trang sản phẩm** (`elsastore://products/{id}`) |
| Cửa hàng đang theo dõi mở bán sản phẩm mới | Khách | Trong app + push, chạm mở **trang sản phẩm** (`elsastore://products/{id}`) |
| Khách hỏi về sản phẩm | Chủ, quản lý, nhân viên | Trong app + push, chạm mở **Câu hỏi của khách** (`elsastore://questions`) |
| Cửa hàng trả lời câu hỏi | Khách | Trong app + push, chạm mở **trang sản phẩm** (`elsastore://products/{id}`) |
| Đơn đang giao đã 5 ngày, khách chưa bấm "Đã nhận hàng" (2 ngày trước khi tự hoàn thành) | Khách | Trong app + push, chạm mở **Đơn hàng** (`elsastore://orders`) |
| Giỏ hàng còn sản phẩm sau một ngày chưa đặt | Khách | Trong app + push, chạm mở **trang giỏ hàng** riêng (`CartPageScreen`, `/cart`, `elsastore://cart`) |
| Lên hạng thành viên | Khách | Trong app + push, chạm mở **Xu của tôi** (`elsastore://coins`) |
| Thanh toán thành công / thất bại (VNPay hoặc cập nhật thủ công) | Khách | Trong app + push + email |
| Có hồ sơ mở cửa hàng mới / gửi lại | Admin | Trong app + push |
| ADMIN đình chỉ / mở lại cửa hàng | Chủ, quản lý | Trong app + push |
| Khách báo cáo sản phẩm vi phạm / ADMIN chốt báo cáo | Admin / khách báo cáo | Trong app + push (`elsastore://violations` cho ADMIN) |
| Hồ sơ được duyệt / bị từ chối | Chủ cửa hàng | Trong app + push + email |
| Có tin nhắn chat mới khi người nhận **không mở app** (không có socket) | Cửa hàng (cả hộp thư) hoặc khách | Chỉ push, mở thẳng `elsastore://chat/{id}` |

## Chat với cửa hàng và trợ lý AI

Khách nhắn tin với **cửa hàng**, không với từng nhân viên: chủ, quản lý và nhân viên dùng chung một hộp thư
(`ChatInboxScreen`) và một số tin chưa đọc. `ADMIN` không có chat.

**Gửi ảnh:** nút ảnh cạnh ô soạn tin chọn tối đa 4 ảnh (bỏ ảnh quá 5MB), chữ đang gõ thành chú thích; bản chờ hiện ngay
ảnh xem trước, gửi lỗi thì gửi lại được. Ảnh trong tin chạm để xem toàn màn hình (`ImageViewer`); tin chỉ có ảnh không
có bong bóng chữ, danh sách trò chuyện ghi "[Ảnh]".

| Màn | Route | Vào từ đâu |
|---|---|---|
| `ChatScreen` | `/chat/:id` | Hộp thư; nút **Nhắn tin** ở chi tiết sản phẩm (điền sẵn lời hỏi và đính kèm sản phẩm); push `elsastore://chat/{id}` |
| `ChatInboxScreen` | `/chats` | Biểu tượng tin nhắn (`ChatInboxButton`, kèm số chưa đọc) ở trang chủ, tổng quan / menu của cửa hàng, tab Đơn hàng của nhân viên; mục **Tin nhắn** ở hồ sơ khách |
| `QuickRepliesScreen` | `/quick-replies` | **Câu trả lời nhanh** của cửa hàng (menu chủ / quản lý / nhân viên): thêm, sửa, xoá mẫu dùng chung (tối đa 30). Trong ô soạn tin phía cửa hàng có nút ⚡ mở `QuickReplyPicker` — chạm một mẫu để chèn (ô trống thì thay, đang gõ dở thì nối thêm) |
| `ShoppingAssistantScreen` | `/assistant` | Banner "Hỏi trợ lý AI gợi ý sản phẩm" ở trang chủ và mục ở hồ sơ — dùng được cả khi chưa đăng nhập |

- **Thời gian thực:** `ChatSocket` (`features/chat/services/`) mở `ws(s)://<BE>/ws/chat?token=…` suy ra từ `API_BASE_URL`, ping
  mỗi 25 giây và tự nối lại với độ trễ tăng dần (tối đa 30 giây). `ChatHub` giữ socket theo phiên đăng nhập: có
  phiên thì mở, đăng xuất thì đóng, app ra nền thì ngắt (lúc đó BE gửi push) và nối lại khi quay về. `ChatCubit` gộp tin
  từ socket với tin vừa gửi (hiện ngay dạng "đang gửi"; gửi lỗi thì chạm vào tin để gửi lại hoặc xoá); số chưa đọc cập nhật qua
  `ChatUnreadCubit`. Mở màn chat tự đánh dấu đã đọc.
- **Hỏi trợ lý AI trong chat:** khách bấm ✨ cạnh ô nhập để bật chế độ "Trợ lý AI sẽ trả lời tin nhắn", gửi câu hỏi
  (`askAi: true`), thấy "Trợ lý AI đang soạn câu trả lời…" rồi câu trả lời nhãn **Trợ lý AI** kèm 1–3 thẻ sản phẩm thật
  (chạm để mở chi tiết). Chế độ tự tắt sau mỗi lần gửi.
- **Phía cửa hàng:** ✨ ở ô nhập là **gợi ý trả lời** — điền bản nháp và thẻ sản phẩm vào ô nhập để nhân viên sửa rồi mới gửi,
  không bao giờ tự gửi. Chủ / quản lý thấy công tắc **Trợ lý AI tự trả lời** ở đầu hộp thư (khách nhắn mà chưa ai trả lời sau
  vài chục giây thì trợ lý trả lời thay; mặc định tắt). Cuộc trò chuyện trợ lý không xử lý được (huỷ / đổi trả, khiếu nại) được
  gắn nhãn **Cần nhân viên**.
- **Nhận xét báo cáo** (`ReportInsightCard`, màn Báo cáo, ngay dưới các số tổng): bấm **Nhận xét** để trợ lý đọc số liệu của
  kỳ đang chọn rồi tóm tắt, nêu điểm nổi bật và việc nên làm (`POST /ai/report-insights`), có nút **Nhận xét lại**. Nhãn
  **AI** hoặc **Tự động**: BE chưa bật AI, AI bận hay hỏi quá nhiều thì vẫn có nhận xét theo số liệu kèm lời báo, nên nút
  này luôn hiện. Đổi kỳ thì thẻ về trạng thái ban đầu.
- **Viết mô tả bằng AI** (`AiDescriptionButton`, dưới ô Mô tả của form sản phẩm): chữ đang có trong ô được gửi làm gợi ý cùng
  tên, danh mục, giá và màu / cỡ của các phân loại khi sửa sản phẩm có sẵn (`POST /ai/product-description`); bản nháp thay
  vào ô để đọc, sửa rồi mới lưu, **Hoàn tác** trả lại chữ cũ. Lời báo hiện ngay dưới nút (form nằm trong bottom sheet nên
  SnackBar bị che). BE chưa bật AI thì nhận mẫu soạn sẵn từ đúng thông tin đã nhập.
- **Gợi ý phản hồi đánh giá** (`ReviewReplyForm` ở màn Đánh giá của khách): nút **Gợi ý bằng AI** dưới ô phản hồi điền bản
  nháp theo số sao (`POST /ai/reviews/{id}/suggest-reply`) để nhân viên sửa rồi mới gửi; **Hoàn tác** trả chữ cũ. Ba nút AI
  dạng này dùng chung `AiDraftButton` (lời báo hiện ngay dưới nút).
- **Gợi ý trả lời câu hỏi** (`QuestionTextForm` ở màn Câu hỏi của khách, tham số `onSuggest`): bản nháp chỉ dựa trên hồ sơ
  thật của sản phẩm — giá, màu / cỡ còn hay hết, mô tả (`POST /ai/questions/{id}/suggest-answer`); form hỏi của khách không
  có nút này.
- **Khách nói gì** (`ReviewDigestCard` dưới điểm trung bình ở mục Đánh giá của trang sản phẩm, khi có ≥ 3 đánh giá): AI tóm tắt
  cảm nhận chung, ưu điểm (👍) và điểm cần lưu ý (`GET /ai/products/{id}/review-digest`, công khai, BE lưu lại và chỉ viết
  lại khi có đánh giá mới). Bản cũ ghi "chưa tính các đánh giá mới nhất"; chưa có bản tóm tắt, máy chủ chưa bật AI hay lỗi
  mạng thì không hiện gì.
- Nếu BE chưa có khoá AI (`GET /ai/status` → `enabled: false`) thì các nút AI của chat và trợ lý mua sắm tự ẩn, chat vẫn
  dùng bình thường. Khoá
  Gemini cấu hình ở BE (`GEMINI_API_KEY`), app không giữ khoá nào.
- **Chạy thử trên web** (không cần emulator): `flutter build web`, rồi phục vụ `build/web` cùng origin với BE (hoặc qua một
  proxy chuyển `/elsa-store/api/*` kể cả nâng cấp WebSocket); chạy thẳng `flutter run -d chrome` cần BE cho phép CORS.

## Màn lỗi hệ thống, mất mạng, dữ liệu trống

Lỗi được phân nhóm trong `core/network/app_exception.dart` (`AppErrorKind`). Khi request không
tới được máy chủ, `ConnectivityInterceptor` kiểm tra thiết bị còn mạng không — nhờ vậy "mất mạng"
và "BE không phản hồi" hiện hai màn khác nhau.

| Component | Khi nào | Nút |
|---|---|---|
| `AppErrorView` | BE không chạy, máy chủ lỗi 5xx, lỗi không xác định | Tải lại |
| `AppOfflineView` | Thiết bị mất mạng; có mạng lại thì tự tải lại | Tải lại |
| `AppEmptyView` | Danh sách trống | Thêm mới (khi truyền `onAdd`), không thì Tải lại (khi truyền `onRetry`) |
| `AppNoProductsView` | Chưa có sản phẩm nào (trang chủ, danh mục, quản lý sản phẩm) | Tải lại |
| `AppFailureView` | Tự chọn một trong các màn trên theo nhóm lỗi | Tải lại |
| `AppInlineError` | Lỗi gọn một dòng trong khối nhỏ (đánh giá, gợi ý danh mục) | Tải lại |

Cubit báo lỗi bằng `state.toError(error)`; `LoadStateView` tự hiện đúng component. Cubit viết tay (không dựa trên
`LoadCubit` / `PagedCubit`) thêm `with SafeEmit<State>`: rời màn khi API còn chạy thì kết quả về muộn bị bỏ, không ném
`Bad state: Cannot emit new states after calling close`. Màn tự dựng trạng thái thì giữ lỗi
tải danh sách riêng với lỗi thao tác (`loadError` ở cubit quản lý sản phẩm, phân loại, nhà cung cấp, danh mục): tải lỗi
khi chưa có dữ liệu thì hiện `AppFailureView` giữa màn, không hiện "trống" gây hiểu nhầm; lỗi thêm / sửa / xoá vẫn báo
bằng snackbar.

Trang chủ: mở trang lỗi thì cả trang là `AppFailureView` (`HomeCubit.retry`); đã hiện trang mà đổi danh mục / kéo làm
mới bị lỗi thì chỉ khối "Hàng mới" báo lỗi, chip đang chọn giữ nguyên; danh mục chưa có sản phẩm hiện
`AppNoProductsView`. "Tải lại" ở khối sản phẩm và kéo xuống đều gọi `HomeCubit.refresh` (tải lại cả danh mục ADMIN vừa
thêm, không vòng tải toàn màn).

## CI

`.github/workflows/ci.yml` (GitHub Actions): mỗi lần push lên `main` / `develop` / `nang-cap` hoặc mở pull request thì
chạy `flutter analyze` (phải sạch, kể cả mức info) và `flutter test` trên Flutter 3.47.8 — phải cùng bản với máy
dev, vì `pubspec.lock` ghim các gói đi kèm SDK (`meta`, `intl`, `vector_math`…). Các file sinh mã (`*.g.dart`,
`*.gr.dart`, `injector.config.dart`) được commit sẵn nên CI không chạy build_runner — sửa route / DI / Retrofit thì nhớ
chạy build_runner và commit kèm.

## Test hợp đồng với BE

`test/contract/api_contract_test.dart` dựng đồ thị DI thật của app rồi gọi một BE đang chạy qua đúng các repository mà màn
hình dùng: ADMIN mở danh mục và duyệt cửa hàng → chủ cửa hàng thêm nhân viên, sản phẩm, phân loại, tồn kho, nhà cung
cấp, phiếu nhập, mã giảm giá, phí giao, tạm nghỉ → khách đăng ký, thao tác giỏ, sổ địa chỉ, báo giá, đặt hàng, yêu thích →
nhân viên xử lý đơn, bán tại quầy → khách nhận hàng, đánh giá, yêu cầu trả → chủ hoàn tiền, xem báo cáo, xuất Excel.
Test này bắt những lỗi test đơn vị không thấy (gửi JSON tới API chỉ nhận multipart, sai tên trường, đọc sai phản hồi).

Mặc định bị bỏ qua (CI không cần BE). Chạy với một BE dùng CSDL thử (có tài khoản `admin123` / `admin123`), không chạy
với CSDL thật vì test tạo dữ liệu mới mỗi lần:

```bash
flutter test test/contract --dart-define=ELSA_CONTRACT=true --dart-define=API_BASE_URL=http://localhost:18080/elsa-store/api
```

## Xem log request

Bản debug có trình xem request (`requests_inspector`, gắn vào Dio trong
`core/di/app_module.dart`). Điện thoại: lắc máy hoặc nhấn giữ màn hình; web/desktop: nhấn giữ
màn hình.
