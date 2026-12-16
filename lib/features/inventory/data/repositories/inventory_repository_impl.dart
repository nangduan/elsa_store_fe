import 'package:injectable/injectable.dart';

import '../../../../core/network/paged.dart';
import '../../domain/entities/inventory.dart';
import '../../domain/repositories/inventory_repository.dart';
import '../datasources/inventory_api.dart';
import '../models/inventory_models.dart';

@LazySingleton(as: InventoryRepository)
class InventoryRepositoryImpl implements InventoryRepository {
  InventoryRepositoryImpl(this._api);

  final InventoryApi _api;

  @override
  Future<Paged<StockItem>> stock({
    String? keyword,
    StockFilter filter = StockFilter.all,
    required int page,
    required int size,
  }) async {
    final term = keyword?.trim();
    final response = await _api.stock(term == null || term.isEmpty ? null : term, filter.value, page, size);
    return response.parsePage(InventoryModels.stockItem);
  }

  @override
  Future<StockOverview> overview() async => (await _api.overview()).parse(InventoryModels.overview);

  @override
  Future<StockItem> adjust(int variantId, {int? quantity, int? minQuantity, double? costPrice, String? note}) async {
    final body = InventoryModels.adjustToJson(
      quantity: quantity,
      minQuantity: minQuantity,
      costPrice: costPrice,
      note: note,
    );
    return (await _api.adjust(variantId, body)).parse(InventoryModels.stockItem);
  }

  @override
  Future<StockItem> stopTracking(int variantId) async =>
      (await _api.stopTracking(variantId)).parse(InventoryModels.stockItem);

  @override
  Future<Paged<StockMovement>> movements(int variantId, {required int page, required int size}) async =>
      (await _api.movements(variantId, page, size)).parsePage(InventoryModels.movement);

  @override
  Future<List<PurchaseOrder>> purchaseOrders({PurchaseStatus? status}) async =>
      (await _api.purchaseOrders(status?.value)).parseList(InventoryModels.purchaseOrder);

  @override
  Future<Paged<PurchaseOrder>> purchaseOrdersPage({PurchaseStatus? status, required int page, required int size}) async =>
      (await _api.purchaseOrdersPage(status?.value, page, size)).parsePage(InventoryModels.purchaseOrder);

  @override
  Future<PurchaseOrder> purchaseOrder(int id) async =>
      (await _api.purchaseOrder(id)).parse(InventoryModels.purchaseOrder);

  @override
  Future<PurchaseOrder> savePurchaseOrder(PurchaseDraft draft, {int? id}) async {
    final body = InventoryModels.draftToJson(draft);
    final response = id == null ? await _api.createPurchaseOrder(body) : await _api.updatePurchaseOrder(id, body);
    return response.parse(InventoryModels.purchaseOrder);
  }

  @override
  Future<PurchaseOrder> receivePurchaseOrder(int id) async =>
      (await _api.receivePurchaseOrder(id)).parse(InventoryModels.purchaseOrder);

  @override
  Future<PurchaseOrder> cancelPurchaseOrder(int id) async =>
      (await _api.cancelPurchaseOrder(id)).parse(InventoryModels.purchaseOrder);

  @override
  Future<void> deletePurchaseOrder(int id) async => (await _api.deletePurchaseOrder(id)).ensureSuccess();

  @override
  Future<List<SupplierOption>> suppliers() async => (await _api.suppliers()).parseList(InventoryModels.supplier);
}
