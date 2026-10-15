import '../../../../core/color/status_colors.dart';

/// Bộ lọc màn kho hàng — khớp tham số `filter` của `GET /inventories/stock`.
enum StockFilter {
  all('ALL', 'Tất cả'),
  low('LOW', 'Sắp hết'),
  out('OUT', 'Hết hàng'),
  untracked('UNTRACKED', 'Chưa theo dõi');

  const StockFilter(this.value, this.label);

  final String value;
  final String label;
}

/// Tình trạng tồn kho của một biến thể.
enum StockStatus {
  ok('Còn hàng', StatusTone.success),
  low('Sắp hết', StatusTone.warning),
  out('Hết hàng', StatusTone.danger),
  untracked('Chưa theo dõi', StatusTone.neutral);

  const StockStatus(this.label, this.tone);

  final String label;
  final StatusTone tone;

  static StockStatus fromString(String? value) => switch (value) {
        'LOW' => low,
        'OUT' => out,
        'UNTRACKED' => untracked,
        _ => ok,
      };
}

/// Một biến thể trong kho của cửa hàng.
class StockItem {
  const StockItem({
    required this.variantId,
    required this.productId,
    required this.productName,
    required this.tracked,
    required this.status,
    this.color,
    this.size,
    this.sku,
    this.imageUrl,
    this.price,
    this.costPrice,
    this.quantity,
    this.minQuantity,
    this.stockValue,
  });

  final int variantId;
  final int productId;
  final String productName;
  final String? color;
  final String? size;
  final String? sku;
  final String? imageUrl;

  /// Giá bán.
  final double? price;

  /// Giá vốn bình quân; `null` = chưa có.
  final double? costPrice;

  /// `false` = chưa theo dõi kho: bán không giới hạn.
  final bool tracked;
  final int? quantity;
  final int? minQuantity;
  final StockStatus status;
  final double? stockValue;

  String get options => [
        if ((color ?? '').trim().isNotEmpty) color!.trim(),
        if ((size ?? '').trim().isNotEmpty) size!.trim(),
      ].join(' / ');

  /// Lãi gộp dự kiến trên một đơn vị theo giá bán hiện tại.
  double? get unitMargin => price == null || costPrice == null ? null : price! - costPrice!;
}

/// Tổng quan kho của cửa hàng.
class StockOverview {
  const StockOverview({
    this.totalVariants = 0,
    this.untrackedVariants = 0,
    this.outOfStockVariants = 0,
    this.lowStockVariants = 0,
    this.totalUnits = 0,
    this.stockValue = 0,
    this.uncostedVariants = 0,
    this.retailValue = 0,
  });

  final int totalVariants;
  final int untrackedVariants;
  final int outOfStockVariants;
  final int lowStockVariants;
  final int totalUnits;

  /// Giá trị tồn theo giá vốn (chỉ các biến thể đã có giá vốn).
  final double stockValue;

  /// Biến thể còn hàng nhưng chưa có giá vốn.
  final int uncostedVariants;

  /// Giá trị tồn theo giá bán.
  final double retailValue;
}

enum StockMovementType {
  imported('Nhập hàng'),
  sale('Bán hàng'),
  returned('Hoàn kho'),
  adjust('Điều chỉnh');

  const StockMovementType(this.label);

  final String label;

  static StockMovementType fromString(String? value) => switch (value) {
        'IMPORT' => imported,
        'SALE' => sale,
        'RETURN' => returned,
        _ => adjust,
      };
}

/// Một dòng thẻ kho.
class StockMovement {
  const StockMovement({
    required this.id,
    required this.type,
    required this.quantityChange,
    this.balanceAfter,
    this.unitCost,
    this.refType,
    this.refId,
    this.refCode,
    this.note,
    this.createdByName,
    this.createdAt,
  });

  final int id;
  final StockMovementType type;

  /// Có dấu: nhập / hoàn dương, bán âm.
  final int quantityChange;
  final int? balanceAfter;
  final double? unitCost;

  /// ORDER hoặc PURCHASE_ORDER.
  final String? refType;
  final int? refId;
  final String? refCode;
  final String? note;
  final String? createdByName;
  final DateTime? createdAt;

  bool get isOrder => refType == 'ORDER';

  bool get isPurchase => refType == 'PURCHASE_ORDER';
}

enum PurchaseStatus {
  draft(0, 'Nháp', StatusTone.warning),
  received(1, 'Đã nhập kho', StatusTone.success),
  cancelled(2, 'Đã huỷ', StatusTone.neutral);

  const PurchaseStatus(this.value, this.label, this.tone);

  final int value;
  final String label;
  final StatusTone tone;

  static PurchaseStatus fromValue(int? value) => switch (value) {
        1 => received,
        2 => cancelled,
        _ => draft,
      };
}

/// Một dòng của phiếu nhập.
class PurchaseLine {
  const PurchaseLine({
    required this.variantId,
    required this.productName,
    required this.quantity,
    required this.unitPrice,
    this.productId,
    this.color,
    this.size,
    this.sku,
    this.imageUrl,
    this.currentStock,
    this.costPrice,
  });

  final int variantId;
  final int? productId;
  final String productName;
  final String? color;
  final String? size;
  final String? sku;
  final String? imageUrl;
  final int quantity;

  /// Giá nhập một đơn vị.
  final double unitPrice;

  /// Tồn kho hiện tại; `null` = chưa theo dõi kho.
  final int? currentStock;

  /// Giá vốn bình quân hiện tại.
  final double? costPrice;

  double get lineTotal => unitPrice * quantity;

  String get options => [
        if ((color ?? '').trim().isNotEmpty) color!.trim(),
        if ((size ?? '').trim().isNotEmpty) size!.trim(),
      ].join(' / ');

  PurchaseLine copyWith({int? quantity, double? unitPrice}) => PurchaseLine(
        variantId: variantId,
        productId: productId,
        productName: productName,
        color: color,
        size: size,
        sku: sku,
        imageUrl: imageUrl,
        quantity: quantity ?? this.quantity,
        unitPrice: unitPrice ?? this.unitPrice,
        currentStock: currentStock,
        costPrice: costPrice,
      );

  /// Dòng mới từ một biến thể trong kho: giá nhập gợi ý = giá vốn hiện tại.
  factory PurchaseLine.fromStock(StockItem item) => PurchaseLine(
        variantId: item.variantId,
        productId: item.productId,
        productName: item.productName,
        color: item.color,
        size: item.size,
        sku: item.sku,
        imageUrl: item.imageUrl,
        quantity: 1,
        unitPrice: item.costPrice ?? 0,
        currentStock: item.quantity,
        costPrice: item.costPrice,
      );
}

/// Phiếu nhập hàng.
class PurchaseOrder {
  const PurchaseOrder({
    required this.id,
    required this.code,
    required this.status,
    required this.totalAmount,
    this.supplierId,
    this.supplierName,
    this.note,
    this.totalQuantity = 0,
    this.itemCount = 0,
    this.createdByName,
    this.createdAt,
    this.receivedAt,
    this.lines,
  });

  final int id;
  final String code;
  final PurchaseStatus status;
  final int? supplierId;
  final String? supplierName;
  final String? note;
  final double totalAmount;
  final int totalQuantity;
  final int itemCount;
  final String? createdByName;
  final DateTime? createdAt;
  final DateTime? receivedAt;

  /// Chỉ có ở màn chi tiết.
  final List<PurchaseLine>? lines;

  bool get isDraft => status == PurchaseStatus.draft;

  /// Phiếu đã nhập kho là chứng từ của thẻ kho — không xoá được.
  bool get canDelete => status != PurchaseStatus.received;
}

/// Nội dung gửi lên khi tạo / sửa phiếu nháp.
class PurchaseDraft {
  const PurchaseDraft({required this.lines, this.supplierId, this.note});

  final int? supplierId;
  final String? note;
  final List<PurchaseLine> lines;

  double get total => lines.fold(0, (sum, line) => sum + line.lineTotal);

  int get totalQuantity => lines.fold(0, (sum, line) => sum + line.quantity);
}

/// Nhà cung cấp để chọn trên phiếu nhập.
class SupplierOption {
  const SupplierOption({required this.id, required this.name, this.phone});

  final int id;
  final String name;
  final String? phone;
}
