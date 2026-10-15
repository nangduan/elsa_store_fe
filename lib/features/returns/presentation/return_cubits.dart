import 'package:injectable/injectable.dart';

import '../../../core/bloc/load_state.dart';
import '../../../core/bloc/paged_cubit.dart';
import '../../../core/network/paged.dart';
import '../domain/return_request.dart';

/// Danh sách yêu cầu trả hàng: của khách đang đăng nhập, hoặc gửi tới cửa hàng ([storeSide]) lọc theo [status].
@injectable
class ReturnsCubit extends PagedCubit<ReturnRequest> {
  ReturnsCubit(this._repository) : super(pageSize: 20);

  final ReturnRepository _repository;
  bool storeSide = false;
  ReturnStatus? status;

  ReturnsCubit init({required bool storeSide, ReturnStatus? status}) {
    this.storeSide = storeSide;
    this.status = status;
    return this;
  }

  @override
  Future<Paged<ReturnRequest>> fetch({required int page, required int size}) => storeSide
      ? _repository.forStore(status: status, page: page, size: size)
      : _repository.mine(page: page, size: size);

  /// [status] bọc trong hàm để phân biệt "không đổi" với "bỏ lọc".
  Future<void> filter(ReturnStatus? Function() status) {
    this.status = status();
    return load();
  }
}

/// Một yêu cầu trả hàng và các thao tác trên nó.
@injectable
class ReturnDetailCubit extends LoadCubit<ReturnRequest> {
  ReturnDetailCubit(this._repository);

  final ReturnRepository _repository;
  int? _id;

  ReturnDetailCubit init(int id) {
    _id = id;
    return this;
  }

  @override
  Future<void> load() => guard(() => _repository.get(_id!));

  Future<ActionResult<ReturnRequest>> cancel() => _apply(() => _repository.cancel(_id!));

  Future<ActionResult<ReturnRequest>> approve(String? note) => _apply(() => _repository.approve(_id!, note: note));

  Future<ActionResult<ReturnRequest>> reject(String note) => _apply(() => _repository.reject(_id!, note: note));

  Future<ActionResult<ReturnRequest>> refund({double? amount, String? note}) =>
      _apply(() => _repository.refund(_id!, amount: amount, note: note));

  Future<ActionResult<ReturnRequest>> _apply(Future<ReturnRequest> Function() task) async {
    final result = await runAction(task);
    if (result.isSuccess && !isClosed) emit(state.toSuccess(result.value!));
    return result;
  }
}
