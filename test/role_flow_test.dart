import 'package:flutter_skeleton/core/enums/app_enums.dart';
import 'package:flutter_skeleton/core/navigation/app_router.dart';
import 'package:flutter_skeleton/core/utils/validators.dart';
import 'package:flutter_skeleton/features/auth/domain/entities/session.dart';
import 'package:flutter_skeleton/features/auth/presentation/session/session_navigator.dart';
import 'package:flutter_skeleton/features/member/data/models/member_model.dart';
import 'package:flutter_skeleton/features/notification/services/app_link.dart';
import 'package:flutter_skeleton/features/orders/data/models/order_response.dart';
import 'package:flutter_skeleton/features/report/data/models/report_models.dart';
import 'package:flutter_skeleton/features/store/data/models/store_model.dart';
import 'package:flutter_skeleton/features/store/domain/entities/store.dart';
import 'package:flutter_test/flutter_test.dart';

Session _session(Role role, {Store? store}) =>
    Session(userId: 1, role: role, username: 'user01', store: store);

Store _store(ApprovalStatus status) =>
    Store(id: 7, name: 'Elsa', approvalStatus: status);

void main() {
  group('Phân quyền theo vai trò', () {
    test('Role.fromString khớp tên vai trò của BE, lạ thì unknown', () {
      expect(Role.fromString('STORE_OWNER'), Role.storeOwner);
      expect(Role.fromString('STORE_MANAGER'), Role.storeManager);
      expect(Role.fromString('STAFF'), Role.staff);
      expect(Role.fromString('USER'), Role.user);
      expect(Role.fromString('ADMIN'), Role.admin);
      expect(Role.fromString('HOTEL_OWNER'), Role.unknown);
      expect(Role.fromString(null), Role.unknown);
    });

    test('nhân viên không được xoá, không xem báo cáo, không quản lý nhân sự', () {
      expect(Role.staff.isStoreRole, isTrue);
      expect(Role.staff.canDelete, isFalse);
      expect(Role.staff.canViewReports, isFalse);
      expect(Role.staff.canManageMembers, isFalse);
    });

    test('chủ và quản lý có đủ quyền vận hành cửa hàng', () {
      for (final role in [Role.storeOwner, Role.storeManager]) {
        expect(role.isStoreRole, isTrue);
        expect(role.canDelete, isTrue);
        expect(role.canViewReports, isTrue);
        expect(role.canManageMembers, isTrue);
      }
    });

    test('admin xem được báo cáo nhưng không thuộc cửa hàng nào; khách hàng không có quyền nào', () {
      expect(Role.admin.canViewReports, isTrue);
      expect(Role.admin.isStoreRole, isFalse);
      expect(Role.admin.canDelete, isFalse);
      expect(Role.user.isCustomer, isTrue);
      expect(Role.user.canViewReports, isFalse);
      expect(Role.user.canDelete, isFalse);
    });
  });

  group('Điều hướng sau đăng nhập', () {
    test('chưa đăng nhập vào thẳng trang chủ cửa hàng', () {
      expect(SessionNavigator.homeFor(null).routeName, MainBottomNavRoute.name);
    });

    test('mỗi vai trò vào khung làm việc của mình', () {
      expect(SessionNavigator.homeFor(_session(Role.user)).routeName, MainBottomNavRoute.name);
      expect(SessionNavigator.homeFor(_session(Role.admin)).routeName, AdminShellRoute.name);
      expect(SessionNavigator.homeFor(_session(Role.staff)).routeName, StaffShellRoute.name);
      expect(
        SessionNavigator.homeFor(_session(Role.storeManager, store: _store(ApprovalStatus.approved))).routeName,
        StoreShellRoute.name,
      );
    });

    test('chủ cửa hàng chưa được duyệt chỉ có màn theo dõi hồ sơ', () {
      for (final status in [ApprovalStatus.pending, ApprovalStatus.rejected]) {
        final session = _session(Role.storeOwner, store: _store(status));
        expect(session.needsStoreApproval, isTrue);
        expect(SessionNavigator.homeFor(session).routeName, StoreStatusRoute.name);
      }
    });

    test('chủ cửa hàng đã được duyệt vào khung quản lý', () {
      final session = _session(Role.storeOwner, store: _store(ApprovalStatus.approved));
      expect(session.needsStoreApproval, isFalse);
      expect(SessionNavigator.homeFor(session).routeName, StoreShellRoute.name);
    });

    test('cập nhật cửa hàng trong phiên giữ nguyên các thông tin khác', () {
      final session = _session(Role.storeOwner, store: _store(ApprovalStatus.pending));
      final approved = session.copyWith(store: _store(ApprovalStatus.approved));
      expect(approved.username, session.username);
      expect(approved.role, Role.storeOwner);
      expect(approved.needsStoreApproval, isFalse);
    });
  });

  group('Dữ liệu từ BE', () {
    test('cửa hàng cũ chưa có trạng thái duyệt được coi là đã duyệt', () {
      final store = StoreModel.fromJson({'id': 1, 'name': 'Elsa Store'});
      expect(store.approvalStatus, ApprovalStatus.approved);
      final pending = StoreModel.fromJson({
        'id': 2,
        'name': 'Shop mới',
        'approvalStatus': 'PENDING',
        'rejectionReason': 'Thiếu địa chỉ',
      });
      expect(pending.isPending, isTrue);
      expect(pending.rejectionReason, 'Thiếu địa chỉ');
    });

    test('tài khoản thiếu cờ enabled vẫn coi là đang hoạt động', () {
      final member = MemberModel.fromJson({'id': 3, 'username': 'staff01', 'role': 'STAFF'});
      expect(member.enabled, isTrue);
      expect(member.role, Role.staff);
      final locked = MemberModel.fromJson({'id': 4, 'username': 'staff02', 'role': 'STAFF', 'enabled': false});
      expect(locked.enabled, isFalse);
    });

    test('đơn hàng đọc được trạng thái, thanh toán và người lập đơn', () {
      final order = OrderResponse.fromJson({
        'id': 9,
        'code': 'ORD-1',
        'status': 'DA_XAC_NHAN',
        'paymentStatus': 'DA_THANH_TOAN',
        'storeName': 'Elsa',
        'customerName': 'Nguyễn Văn A',
        'handledByName': 'Nhân viên 1',
        'finalAmount': 250000,
        'items': [
          {'productVariantId': 1, 'productName': 'Áo', 'quantity': 2, 'unitPrice': 125000, 'lineTotal': 250000},
        ],
      });
      expect(order.isConfirmed, isTrue);
      expect(order.isNew, isFalse);
      expect(order.isPaid, isTrue);
      expect(order.customerName, 'Nguyễn Văn A');
      expect(order.handledByName, 'Nhân viên 1');
      expect(order.items.single.quantity, 2);
    });

    test('báo cáo đọc số liệu BigDecimal dạng số nguyên hoặc thập phân', () {
      final summary = ReportModels.summary({
        'ordersCount': 3,
        'grossRevenue': 900000,
        'discountTotal': 0.0,
        'netRevenue': '850000.50',
        'averageOrderValue': 283333.33,
      });
      expect(summary.ordersCount, 3);
      expect(summary.grossRevenue, 900000);
      expect(summary.netRevenue, 850000.5);
      final staff = ReportModels.staff({'userId': 5, 'name': 'A', 'role': 'STAFF', 'ordersCount': 4, 'revenue': 1e6});
      expect(staff.role, Role.staff);
      expect(staff.revenue, 1000000);
    });

    test('tỷ lệ huỷ đơn: BE trả phân số, app hiển thị phần trăm', () {
      final rate = ReportModels.cancellation({'totalOrders': 3, 'cancelledOrders': 1, 'rate': 1 / 3});
      expect(rate.totalOrders, 3);
      expect(rate.cancelledOrders, 1);
      expect(rate.rate, closeTo(33.33, 0.01));
    });
  });

  group('Deep link cửa hàng', () {
    test('nhận link trạng thái cửa hàng và hồ sơ chờ duyệt', () {
      expect(AppLink.parse('elsastore://store-status'), const StoreStatusLink());
      expect(AppLink.parse('elsastore://store-registrations/12'), const StoreRegistrationLink(12));
      expect(AppLink.parse('elsastore://store-registrations/abc'), isNull);
    });
  });

  group('Kiểm tra dữ liệu nhập', () {
    test('số điện thoại, email, mật khẩu nhập lại', () {
      expect(Validators.phone('0912345678'), isNull);
      expect(Validators.phone('12345'), isNotNull);
      expect(Validators.phone('', optional: true), isNull);
      expect(Validators.email('a@b.co'), isNull);
      expect(Validators.email('không-hợp-lệ'), isNotNull);
      expect(Validators.username('abc'), isNotNull);
      expect(Validators.confirmPassword('x', 'y'), isNotNull);
      expect(Validators.confirmPassword('same1', 'same1'), isNull);
    });
  });
}
