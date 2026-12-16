import 'package:injectable/injectable.dart';

import '../../../../core/network/paged.dart';
import '../entities/inventory.dart';
import '../repositories/inventory_repository.dart';

@injectable
class GetStock {
  const GetStock(this._repository);

  final InventoryRepository _repository;

  Future<Paged<StockItem>> call({String? keyword, StockFilter filter = StockFilter.all, int page = 0, int size = 20}) =>
      _repository.stock(keyword: keyword, filter: filter, page: page, size: size);
}

@injectable
class GetStockOverview {
  const GetStockOverview(this._repository);

  final InventoryRepository _repository;

  Future<StockOverview> call() => _repository.overview();
}

@injectable
class AdjustStock {
  const AdjustStock(this._repository);

  final InventoryRepository _repository;

  Future<StockItem> call(int variantId, {int? quantity, int? minQuantity, double? costPrice, String? note}) =>
      _repository.adjust(variantId, quantity: quantity, minQuantity: minQuantity, costPrice: costPrice, note: note);
}

@injectable
class StopTrackingStock {
  const StopTrackingStock(this._repository);

  final InventoryRepository _repository;

  Future<StockItem> call(int variantId) => _repository.stopTracking(variantId);
}

@injectable
class GetStockMovements {
  const GetStockMovements(this._repository);

  final InventoryRepository _repository;

  Future<Paged<StockMovement>> call(int variantId, {int page = 0, int size = 20}) =>
      _repository.movements(variantId, page: page, size: size);
}

@injectable
class GetPurchaseOrders {
  const GetPurchaseOrders(this._repository);

  final InventoryRepository _repository;

  Future<List<PurchaseOrder>> call({PurchaseStatus? status}) => _repository.purchaseOrders(status: status);

  /// Một trang phiếu nhập, mới nhất trước.
  Future<Paged<PurchaseOrder>> page({PurchaseStatus? status, required int page, int size = 20}) =>
      _repository.purchaseOrdersPage(status: status, page: page, size: size);
}

@injectable
class GetPurchaseOrder {
  const GetPurchaseOrder(this._repository);

  final InventoryRepository _repository;

  Future<PurchaseOrder> call(int id) => _repository.purchaseOrder(id);
}

@injectable
class SavePurchaseOrder {
  const SavePurchaseOrder(this._repository);

  final InventoryRepository _repository;

  Future<PurchaseOrder> call(PurchaseDraft draft, {int? id}) => _repository.savePurchaseOrder(draft, id: id);
}

@injectable
class ReceivePurchaseOrder {
  const ReceivePurchaseOrder(this._repository);

  final InventoryRepository _repository;

  Future<PurchaseOrder> call(int id) => _repository.receivePurchaseOrder(id);
}

@injectable
class CancelPurchaseOrder {
  const CancelPurchaseOrder(this._repository);

  final InventoryRepository _repository;

  Future<PurchaseOrder> call(int id) => _repository.cancelPurchaseOrder(id);
}

@injectable
class DeletePurchaseOrder {
  const DeletePurchaseOrder(this._repository);

  final InventoryRepository _repository;

  Future<void> call(int id) => _repository.deletePurchaseOrder(id);
}

@injectable
class GetSupplierOptions {
  const GetSupplierOptions(this._repository);

  final InventoryRepository _repository;

  Future<List<SupplierOption>> call() => _repository.suppliers();
}
