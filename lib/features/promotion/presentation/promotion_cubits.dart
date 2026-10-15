import 'package:injectable/injectable.dart';

import '../../../core/bloc/load_state.dart';
import '../domain/entities/promotion.dart';
import '../domain/repositories/promotion_repository.dart';

/// Danh sách khuyến mãi; lọc theo tình trạng làm tại chỗ.
@injectable
class PromotionsCubit extends LoadCubit<List<Promotion>> {
  PromotionsCubit(this._repository);

  final PromotionRepository _repository;

  @override
  Future<void> load() => guard(_repository.promotions);

  /// Tạm dừng / chạy lại: gửi lại toàn bộ khuyến mãi với công tắc đã đổi (giữ nguyên sản phẩm).
  Future<ActionResult<Promotion>> toggle(Promotion promotion) async {
    final draft = PromotionDraft.from(promotion).copyWith(enabled: !promotion.enabled);
    final result = await runAction(() => _repository.save(draft, id: promotion.id));
    if (result.isSuccess) await load();
    return result;
  }

  Future<ActionResult<void>> remove(Promotion promotion) async {
    final result = await runAction(() => _repository.delete(promotion.id));
    if (result.isSuccess) await load();
    return result;
  }
}

/// Sản phẩm của cửa hàng cho form khuyến mãi; lưu khuyến mãi.
@injectable
class PromotionFormCubit extends LoadCubit<List<ProductOption>> {
  PromotionFormCubit(this._repository);

  final PromotionRepository _repository;

  @override
  Future<void> load() => guard(_repository.products);

  Future<ActionResult<Promotion>> save(PromotionDraft draft, {int? id}) {
    final error = draft.error;
    if (error != null) return Future.value(ActionResult.failure(error));
    return runAction(() => _repository.save(draft, id: id));
  }
}
