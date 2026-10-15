import 'package:injectable/injectable.dart';

import '../../../core/bloc/load_state.dart';
import '../../../core/utils/image_file_picker.dart';
import '../domain/product_image.dart';

/// Bộ ảnh của một sản phẩm và các thao tác thêm / gỡ / đổi ảnh đại diện.
@injectable
class ProductImagesCubit extends LoadCubit<List<ProductImage>> {
  ProductImagesCubit(this._repository);

  final ProductImageRepository _repository;
  late int _productId;

  ProductImagesCubit init(int productId) {
    _productId = productId;
    return this;
  }

  @override
  Future<void> load() => guard(() => _repository.images(_productId));

  Future<ActionResult<List<ProductImage>>> upload(List<PickedImage> files) async {
    final result = await _apply(() => _repository.upload(_productId, files));
    // Tải từng ảnh một: lỗi giữa chừng thì những ảnh trước đã lên, tải lại để thấy đúng.
    if (!result.isSuccess) await _refreshQuietly();
    return result;
  }

  Future<ActionResult<List<ProductImage>>> setCover(ProductImage image) =>
      _apply(() => _repository.setCover(_productId, image.id));

  Future<ActionResult<List<ProductImage>>> delete(ProductImage image) =>
      _apply(() => _repository.delete(_productId, image.id));

  Future<ActionResult<List<ProductImage>>> _apply(Future<List<ProductImage>> Function() task) async {
    final result = await runAction(task);
    if (result.isSuccess && !isClosed) emit(state.toSuccess(result.value!));
    return result;
  }

  Future<void> _refreshQuietly() async {
    try {
      final images = await _repository.images(_productId);
      if (!isClosed) emit(state.toSuccess(images));
    } catch (_) {
      // Giữ danh sách cũ; lỗi đã được báo bởi thao tác tải ảnh.
    }
  }
}
