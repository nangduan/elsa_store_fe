import '../../../../core/network/paged.dart';
import '../entities/inventory.dart';

abstract interface class InventoryRepository {
  Future<Paged<StockItem>> stock({String? keyword, StockFilter filter, required int page, required int size});

  Future<StockOverview> overview();

  /// Kiểm kê / đổi mức cảnh báo / đổi giá vốn; trường `null` giữ nguyên.
  Future<StockItem> adjust(int variantId, {int? quantity, int? minQuantity, double? costPrice, String? note});

  Future<StockItem> stopTracking(int variantId);

  Future<Paged<StockMovement>> movements(int variantId, {required int page, required int size});

  Future<List<PurchaseOrder>> purchaseOrders({PurchaseStatus? status});
  Future<Paged<PurchaseOrder>> purchaseOrdersPage({PurchaseStatus? status, required int page, required int size});

  Future<PurchaseOrder> purchaseOrder(int id);

  Future<PurchaseOrder> savePurchaseOrder(PurchaseDraft draft, {int? id});

  Future<PurchaseOrder> receivePurchaseOrder(int id);

  Future<PurchaseOrder> cancelPurchaseOrder(int id);

  Future<void> deletePurchaseOrder(int id);

  Future<List<SupplierOption>> suppliers();
}
