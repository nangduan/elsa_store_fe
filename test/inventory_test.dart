import 'package:flutter_skeleton/core/network/paged.dart';
import 'package:flutter_skeleton/features/inventory/data/models/inventory_models.dart';
import 'package:flutter_skeleton/features/inventory/domain/entities/inventory.dart';
import 'package:flutter_skeleton/features/inventory/domain/repositories/inventory_repository.dart';
import 'package:flutter_skeleton/features/inventory/domain/usecases/inventory_usecases.dart';
import 'package:flutter_skeleton/features/inventory/presentation/inventory_screen.dart';
import 'package:flutter_skeleton/features/inventory/presentation/purchase_editor_cubit.dart';
import 'package:flutter_skeleton/features/inventory/presentation/widgets/stock_adjust_sheet.dart';
import 'package:flutter_skeleton/features/report/data/models/report_models.dart';
import 'package:flutter_skeleton/features/report/domain/entities/report.dart';
import 'package:flutter_test/flutter_test.dart';

const _shoes = StockItem(
  variantId: 200,
  productId: 20,
  productName: 'Giay',
  color: 'Den',
  size: '42',
  tracked: true,
  quantity: 10,
  minQuantity: 2,
  status: StockStatus.ok,
  price: 1800000,
  costPrice: 1050000,
);

const _shirt = StockItem(
  variantId: 100,
  productId: 10,
  productName: 'Ao',
  tracked: false,
  status: StockStatus.untracked,
  price: 150000,
);

class _FakeRepository implements InventoryRepository {
  final saved = <(PurchaseDraft, int?)>[];
  final adjusted = <Map<String, Object?>>[];
  List<StockItem> stockItems = const [_shoes, _shirt];

  @override
  Future<Paged<StockItem>> stock({String? keyword, StockFilter filter = StockFilter.all, required int page, required int size}) async =>
      Paged(items: stockItems, page: 0, size: size, totalElements: stockItems.length, totalPages: 1);

  @override
  Future<StockOverview> overview() async => const StockOverview();

  @override
  Future<StockItem> adjust(int variantId, {int? quantity, int? minQuantity, double? costPrice, String? note}) async {
    adjusted.add({'id': variantId, 'quantity': quantity, 'min': minQuantity, 'cost': costPrice, 'note': note});
    return StockItem(
      variantId: variantId,
      productId: 10,
      productName: 'Ao',
      tracked: true,
      quantity: quantity,
      status: StockStatus.ok,
    );
  }

  @override
  Future<StockItem> stopTracking(int variantId) async => _shirt;

  @override
  Future<Paged<StockMovement>> movements(int variantId, {required int page, required int size}) async =>
      const Paged.empty();

  @override
  Future<List<PurchaseOrder>> purchaseOrders({PurchaseStatus? status}) async => const [];

  @override
  Future<Paged<PurchaseOrder>> purchaseOrdersPage({PurchaseStatus? status, required int page, required int size}) async =>
      const Paged.empty();

  @override
  Future<PurchaseOrder> purchaseOrder(int id) async => PurchaseOrder(
        id: id,
        code: 'PN-261014-ABCD',
        status: PurchaseStatus.draft,
        totalAmount: 1000000,
        supplierId: 3,
        note: 'Dot 1',
        lines: [PurchaseLine.fromStock(_shoes).copyWith(quantity: 2, unitPrice: 1000000)],
      );

  @override
  Future<PurchaseOrder> savePurchaseOrder(PurchaseDraft draft, {int? id}) async {
    saved.add((draft, id));
    return PurchaseOrder(id: id ?? 77, code: 'PN-NEW', status: PurchaseStatus.draft, totalAmount: draft.total);
  }

  @override
  Future<PurchaseOrder> receivePurchaseOrder(int id) async => throw UnimplementedError();

  @override
  Future<PurchaseOrder> cancelPurchaseOrder(int id) async => throw UnimplementedError();

  @override
  Future<void> deletePurchaseOrder(int id) async {}

  @override
  Future<List<SupplierOption>> suppliers() async => const [SupplierOption(id: 3, name: 'NCC A')];
}

PurchaseEditorCubit _editor(_FakeRepository repo, {int? id}) =>
    PurchaseEditorCubit(GetSupplierOptions(repo), GetPurchaseOrder(repo), SavePurchaseOrder(repo)).init(id: id);

void main() {
  group('Model kho / phiếu nhập', () {
    test('đọc dòng kho, tổng quan, thẻ kho', () {
      final item = InventoryModels.stockItem({
        'productVariantId': 200,
        'productId': 20,
        'productName': 'Giay',
        'color': 'Den',
        'size': '42',
        'tracked': true,
        'quantity': 3,
        'minQuantity': 5,
        'status': 'LOW',
        'price': 1800000,
        'costPrice': 1050000.0,
      });
      expect(item.status, StockStatus.low);
      expect(item.options, 'Den / 42');
      expect(item.unitMargin, 750000);
      expect(InventoryModels.stockItem({'status': 'UNTRACKED'}).tracked, isFalse);

      final overview = InventoryModels.overview({'totalUnits': 10, 'stockValue': 10500000, 'uncostedVariants': 2});
      expect(overview.totalUnits, 10);
      expect(overview.stockValue, 10500000);
      expect(overview.uncostedVariants, 2);

      final move = InventoryModels.movement({
        'id': 1,
        'type': 'IMPORT',
        'quantityChange': 7,
        'balanceAfter': 10,
        'refType': 'PURCHASE_ORDER',
        'refId': 9,
        'refCode': 'PN-1',
        'createdAt': '2026-10-14T10:00:00',
      });
      expect(move.type, StockMovementType.imported);
      expect(move.isPurchase, isTrue);
      expect(InventoryModels.movement({'type': 'RETURN'}).type, StockMovementType.returned);
      expect(InventoryModels.movement({'type': 'SALE', 'refType': 'ORDER'}).isOrder, isTrue);
    });

    test('phiếu nhập: danh sách không có dòng, chi tiết có dòng', () {
      final list = InventoryModels.purchaseOrder({'id': 1, 'code': 'PN-1', 'status': 1, 'totalAmount': 100, 'items': null});
      expect(list.status, PurchaseStatus.received);
      expect(list.lines, isNull);
      expect(list.canDelete, isFalse);
      final detail = InventoryModels.purchaseOrder({
        'id': 2,
        'status': 0,
        'items': [
          {'productVariantId': 200, 'productName': 'Giay', 'quantity': 2, 'unitPrice': 1000000, 'currentStock': null},
        ],
      });
      expect(detail.isDraft, isTrue);
      expect(detail.lines!.single.lineTotal, 2000000);
      expect(detail.lines!.single.currentStock, isNull);
    });

    test('gửi lên: phiếu nháp và kiểm kê chỉ có trường có giá trị', () {
      final json = InventoryModels.draftToJson(PurchaseDraft(
        supplierId: null,
        note: '  ',
        lines: [PurchaseLine.fromStock(_shoes).copyWith(quantity: 3)],
      ));
      expect(json['note'], isNull);
      expect(json['items'], [
        {'productVariantId': 200, 'quantity': 3, 'unitPrice': 1050000.0},
      ]);
      expect(InventoryModels.adjustToJson(costPrice: 90000), {'costPrice': 90000.0});
      expect(InventoryModels.adjustToJson(quantity: 0, note: ' Kiem ke '), {'quantity': 0, 'note': 'Kiem ke'});
    });

    test('sheet kiểm kê chỉ gửi những gì đã đổi', () {
      final same = StockAdjustValues.diff(_shoes, quantity: '10', minQuantity: '2', costPrice: '1050000', note: '');
      expect(same.isEmpty, isTrue);
      final changed = StockAdjustValues.diff(_shoes, quantity: '8', minQuantity: '2', costPrice: '1100000', note: 'Hong 2');
      expect(changed.quantity, 8);
      expect(changed.minQuantity, isNull);
      expect(changed.costPrice, 1100000);
      expect(changed.note, 'Hong 2');
      final start = StockAdjustValues.diff(_shirt, quantity: '0', minQuantity: '0', costPrice: '', note: '');
      expect(start.quantity, 0, reason: 'biến thể chưa theo dõi: nhập 0 vẫn là bắt đầu theo dõi');
      expect(StockAdjustValues.diff(_shirt, quantity: '', minQuantity: '0', costPrice: '', note: '').isEmpty, isTrue);
    });
  });

  group('Soạn phiếu nhập', () {
    test('tạo mới: thêm trùng biến thể thì cộng số lượng, lưu gửi đúng nội dung', () async {
      final repo = _FakeRepository();
      final cubit = _editor(repo);
      await cubit.load();
      expect(cubit.state.suppliers.single.name, 'NCC A');
      expect(cubit.state.canSave, isFalse);

      cubit
        ..addItem(_shoes)
        ..addItem(_shoes)
        ..addItem(_shirt)
        ..selectSupplier(3)
        ..setNote('Dot 2');
      expect(cubit.state.lines.length, 2);
      expect(cubit.state.lines.first.quantity, 2);
      expect(cubit.state.lines.first.unitPrice, 1050000, reason: 'giá nhập gợi ý = giá vốn hiện tại');
      expect(cubit.state.lines.last.unitPrice, 0, reason: 'chưa có giá vốn thì để 0 cho người dùng nhập');

      cubit
        ..setUnitPrice(100, 60000)
        ..setQuantity(100, 10)
        ..remove(999);
      expect(cubit.state.draft.total, 2 * 1050000 + 10 * 60000);
      expect(cubit.state.draft.totalQuantity, 12);
      expect(cubit.state.supplier?.name, 'NCC A');

      cubit.setQuantity(200, 0);
      expect(cubit.state.canSave, isFalse, reason: 'số lượng 0 không lưu được');
      cubit.setQuantity(200, 2);

      final result = await cubit.save();
      expect(result.isSuccess, isTrue);
      final (draft, id) = repo.saved.single;
      expect(id, isNull);
      expect(draft.supplierId, 3);
      expect(draft.note, 'Dot 2');
      expect(draft.lines.map((l) => (l.variantId, l.quantity, l.unitPrice)), [(200, 2, 1050000.0), (100, 10, 60000.0)]);
      await cubit.close();
    });

    test('sửa phiếu nháp: nạp lại dòng cũ, bỏ nhà cung cấp, lưu theo id', () async {
      final repo = _FakeRepository();
      final cubit = _editor(repo, id: 9);
      await cubit.load();
      expect(cubit.editing, isTrue);
      expect(cubit.state.supplierId, 3);
      expect(cubit.state.note, 'Dot 1');
      expect(cubit.state.lines.single.quantity, 2);

      cubit.selectSupplier(null);
      await cubit.save();
      expect(repo.saved.single.$2, 9);
      expect(repo.saved.single.$1.supplierId, isNull);
      await cubit.close();
    });
  });

  test('kiểm kê cập nhật tại chỗ dòng trong danh sách kho', () async {
    final repo = _FakeRepository();
    final cubit = StockListCubit(GetStock(repo), AdjustStock(repo), StopTrackingStock(repo));
    await cubit.load();
    final result = await cubit.adjust(_shirt, quantity: 5, note: 'Bat dau');
    expect(result.isSuccess, isTrue);
    expect(repo.adjusted.single, {'id': 100, 'quantity': 5, 'min': null, 'cost': null, 'note': 'Bat dau'});
    expect(cubit.state.items.last.tracked, isTrue);
    expect(cubit.state.items.last.quantity, 5);
    expect(cubit.state.items.first.variantId, 200, reason: 'giữ nguyên thứ tự');
    await cubit.close();
  });

  group('Báo cáo: lợi nhuận, so sánh, kênh bán', () {
    test('tổng hợp kỳ có kỳ trước và tăng trưởng', () {
      final summary = ReportModels.summary({
        'from': '2026-10-01',
        'to': '2026-10-14',
        'ordersCount': 10,
        'netRevenue': 10000000,
        'costOfGoods': 6000000,
        'grossProfit': 4000000,
        'profitMargin': 40.0,
        'uncostedQuantity': 3,
        'revenueGrowth': 25.0,
        'ordersGrowth': null,
        'previous': {'from': '2026-09-17', 'to': '2026-09-30', 'netRevenue': 8000000, 'ordersCount': 0},
      });
      expect(summary.grossProfit, 4000000);
      expect(summary.hasUncostedSales, isTrue);
      expect(summary.revenueGrowth, 25);
      expect(summary.ordersGrowth, isNull);
      expect(summary.previous?.from, DateTime(2026, 9, 17));
      expect(summary.previous?.previous, isNull);
      expect(ReportModels.summary({'netRevenue': 1}).grossProfit, isNull, reason: 'BE cũ chưa có lợi nhuận');
    });

    test('tổng quan có so sánh và việc cần làm', () {
      final stats = ReportModels.dashboard({
        'todayRevenue': 500000,
        'yesterdayRevenue': 400000,
        'monthRevenue': 9000000,
        'lastMonthSamePeriodRevenue': 0,
        'monthGrossProfit': 4000000,
        'processingOrders': 3,
        'confirmedOrders': 2,
        'lowStockVariants': 1,
        'outOfStockVariants': null,
        'unrepliedReviews': 4,
        'last7Days': [
          {'period': '2026-10-08', 'ordersCount': 0, 'netRevenue': 0},
          {'period': '2026-10-14', 'ordersCount': 2, 'netRevenue': 500000},
        ],
      });
      expect(stats.todayGrowth, 25);
      expect(stats.monthGrowth, isNull);
      expect(stats.pendingWork, 10, reason: '3 + 2 đơn, 1 sắp hết, 4 đánh giá chưa trả lời');
      expect(stats.unrepliedReviews, 4);
      expect(stats.outOfStockVariants, isNull);
      expect(stats.last7Days.last.netRevenue, 500000);
      expect(percentChange(50, -100), 150);
    });

    test('kênh bán và cách trả tiền có nhãn tiếng Việt', () {
      final breakdown = ReportModels.breakdown({
        'byPaymentMethod': [
          {'key': 'VNPAY', 'ordersCount': 1, 'revenue': 600000, 'share': 60.0},
          {'key': 'COD', 'ordersCount': 5, 'revenue': 400000, 'share': 40.0},
        ],
        'byChannel': [
          {'key': 'COUNTER', 'ordersCount': 1, 'revenue': 100000, 'share': 10.0},
        ],
      });
      expect(breakdown.byPaymentMethod.map((s) => s.label), ['VNPay', 'Tiền mặt / COD']);
      expect(breakdown.byChannel.single.label, 'Bán tại quầy');
      expect(const RevenueSlice(key: 'X', ordersCount: 0, revenue: 0, share: 0).label, 'Khác');
      expect(ReportModels.breakdown({}).isEmpty, isTrue);
      expect(ReportModels.productRevenue({'revenue': 10, 'profit': null}).profit, isNull);
    });
  });
}
