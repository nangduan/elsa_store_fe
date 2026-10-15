import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../core/storage/app_preferences.dart';
import '../home/data/models/product_response.dart';

/// Sản phẩm khách đã mở gần đây, lưu trên máy (không cần đăng nhập). Giữ đủ thông tin để hiện thẻ và mở lại trang
/// chi tiết — giá và tồn kho mới nhất do trang chi tiết tải lại từ BE.
@lazySingleton
class RecentlyViewedStore {
  RecentlyViewedStore(this._prefs);

  static const _key = 'recent.products';
  static const max = 20;

  final AppPreferences _prefs;

  List<ProductResponse> read() => _prefs
      .getJsonList(_key)
      .map(_fromJson)
      .where((p) => p.id != null)
      .toList();

  /// Mới xem lên đầu, mỗi sản phẩm một lần, tối đa [max].
  Future<List<ProductResponse>> add(ProductResponse product) async {
    if (product.id == null) return read();
    final next = [product, ...read().where((p) => p.id != product.id)].take(max).toList();
    await _prefs.setJsonList(_key, next.map(_toJson).toList());
    return next;
  }

  Future<List<ProductResponse>> remove(int productId) async {
    final next = read().where((p) => p.id != productId).toList();
    await _prefs.setJsonList(_key, next.map(_toJson).toList());
    return next;
  }

  Future<void> clear() => _prefs.remove(_key);

  static Map<String, dynamic> _toJson(ProductResponse p) => {
        'id': p.id,
        'name': p.name,
        'imageUrl': p.imageUrl,
        'basePrice': p.basePrice,
        'salePrice': p.salePrice,
        'discountPercent': p.discountPercent,
        'storeId': p.storeId,
        'storeName': p.storeName,
        'ratingAverage': p.ratingAverage,
        'ratingCount': p.ratingCount,
      };

  static ProductResponse _fromJson(Map<String, dynamic> json) => ProductResponse.fromJson(json);
}

/// Danh sách "Đã xem gần đây" dùng chung cả app: trang chi tiết ghi vào, trang chủ hiện ra ngay.
@lazySingleton
class RecentlyViewedCubit extends Cubit<List<ProductResponse>> {
  RecentlyViewedCubit(this._store) : super(_store.read());

  final RecentlyViewedStore _store;

  Future<void> record(ProductResponse product) async {
    if (product.id == null) return;
    emit(await _store.add(product));
  }

  Future<void> remove(int productId) async => emit(await _store.remove(productId));

  Future<void> clear() async {
    await _store.clear();
    emit(const []);
  }
}
