import '../entities/promotion.dart';

abstract interface class PromotionRepository {
  Future<List<Promotion>> promotions();

  /// Tạo ([id] null) hoặc sửa; danh sách sản phẩm lưu cùng một lần gọi.
  Future<Promotion> save(PromotionDraft draft, {int? id});

  Future<void> delete(int id);

  /// Sản phẩm của cửa hàng (kể cả đang ẩn) để chọn áp khuyến mãi.
  Future<List<ProductOption>> products();
}
