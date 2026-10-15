import '../../../../core/network/json_reader.dart';
import '../../domain/entities/inventory.dart';

/// Chuyển JSON của `/inventories/*` và `/purchase-orders/*` thành thực thể và ngược lại.
abstract final class InventoryModels {
  static StockItem stockItem(Json json) => StockItem(
        variantId: json.integer('productVariantId'),
        productId: json.integer('productId'),
        productName: json.str('productName'),
        color: json.strOrNull('color'),
        size: json.strOrNull('size'),
        sku: json.strOrNull('sku'),
        imageUrl: json.strOrNull('imageUrl'),
        price: json.doubleOrNull('price'),
        costPrice: json.doubleOrNull('costPrice'),
        tracked: json.flag('tracked'),
        quantity: json.intOrNull('quantity'),
        minQuantity: json.intOrNull('minQuantity'),
        status: StockStatus.fromString(json.strOrNull('status')),
        stockValue: json.doubleOrNull('stockValue'),
      );

  static StockOverview overview(Json json) => StockOverview(
        totalVariants: json.integer('totalVariants'),
        untrackedVariants: json.integer('untrackedVariants'),
        outOfStockVariants: json.integer('outOfStockVariants'),
        lowStockVariants: json.integer('lowStockVariants'),
        totalUnits: json.integer('totalUnits'),
        stockValue: json.decimal('stockValue'),
        uncostedVariants: json.integer('uncostedVariants'),
        retailValue: json.decimal('retailValue'),
      );

  static StockMovement movement(Json json) => StockMovement(
        id: json.integer('id'),
        type: StockMovementType.fromString(json.strOrNull('type')),
        quantityChange: json.integer('quantityChange'),
        balanceAfter: json.intOrNull('balanceAfter'),
        unitCost: json.doubleOrNull('unitCost'),
        refType: json.strOrNull('refType'),
        refId: json.intOrNull('refId'),
        refCode: json.strOrNull('refCode'),
        note: json.strOrNull('note'),
        createdByName: json.strOrNull('createdByName'),
        createdAt: json.dateTime('createdAt'),
      );

  static PurchaseLine line(Json json) => PurchaseLine(
        variantId: json.integer('productVariantId'),
        productId: json.intOrNull('productId'),
        productName: json.str('productName'),
        color: json.strOrNull('color'),
        size: json.strOrNull('size'),
        sku: json.strOrNull('sku'),
        imageUrl: json.strOrNull('imageUrl'),
        quantity: json.integer('quantity'),
        unitPrice: json.decimal('unitPrice'),
        currentStock: json.intOrNull('currentStock'),
        costPrice: json.doubleOrNull('costPrice'),
      );

  static PurchaseOrder purchaseOrder(Json json) => PurchaseOrder(
        id: json.integer('id'),
        code: json.str('code'),
        status: PurchaseStatus.fromValue(json.intOrNull('status')),
        supplierId: json.intOrNull('supplierId'),
        supplierName: json.strOrNull('supplierName'),
        note: json.strOrNull('note'),
        totalAmount: json.decimal('totalAmount'),
        totalQuantity: json.integer('totalQuantity'),
        itemCount: json.integer('itemCount'),
        createdByName: json.strOrNull('createdByName'),
        createdAt: json.dateTime('createdAt'),
        receivedAt: json.dateTime('receivedAt'),
        lines: json['items'] is List ? json.listOf('items', line) : null,
      );

  static SupplierOption supplier(Json json) => SupplierOption(
        id: json.integer('id'),
        name: json.str('name'),
        phone: json.strOrNull('phone'),
      );

  static Map<String, dynamic> draftToJson(PurchaseDraft draft) {
    final note = draft.note?.trim();
    return {
      'supplierId': draft.supplierId,
      'note': note == null || note.isEmpty ? null : note,
      'items': [
        for (final line in draft.lines)
          {'productVariantId': line.variantId, 'quantity': line.quantity, 'unitPrice': line.unitPrice},
      ],
    };
  }

  /// Chỉ gửi trường có giá trị — BE giữ nguyên trường để trống.
  static Map<String, dynamic> adjustToJson({int? quantity, int? minQuantity, double? costPrice, String? note}) {
    final reason = note?.trim();
    return {
      if (quantity != null) 'quantity': quantity,
      if (minQuantity != null) 'minQuantity': minQuantity,
      if (costPrice != null) 'costPrice': costPrice,
      if (reason != null && reason.isNotEmpty) 'note': reason,
    };
  }
}
