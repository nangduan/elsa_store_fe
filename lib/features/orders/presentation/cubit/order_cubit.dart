import 'package:injectable/injectable.dart';

import '../../../../core/bloc/load_state.dart';
import '../../../../core/bloc/paged_cubit.dart';
import '../../../../core/network/paged.dart';
import '../../data/models/order_response.dart';
import '../../domain/repositories/order_repository.dart';

/// Danh sách đơn có phân trang theo vai trò (BE tự lọc): khách thấy đơn của mình, cửa hàng thấy đơn của cửa hàng, ADMIN
/// thấy tất cả. Lọc theo trạng thái ([status] là tên enum của BE, `null` = tất cả) và từ khoá (mã đơn, tên / SĐT).
@injectable
class OrdersCubit extends PagedCubit<OrderResponse> {
  OrdersCubit(this._repository) : super(pageSize: 20);

  final OrderRepository _repository;

  String? status;
  String keyword = '';

  @override
  Future<Paged<OrderResponse>> fetch({required int page, required int size}) {
    final text = keyword.trim();
    return _repository.page(status: status, keyword: text.isEmpty ? null : text, page: page, size: size);
  }

  /// [status] bọc trong hàm để phân biệt "không đổi" với "bỏ lọc" (`() => null`).
  Future<void> filter({String? Function()? status, String? keyword}) {
    if (status != null) this.status = status();
    if (keyword != null) this.keyword = keyword;
    return load();
  }
}

/// Số đơn theo trạng thái (khoá là tên enum của BE, `ALL` = tổng) để hiện trên các bộ lọc.
@injectable
class OrderCountsCubit extends LoadCubit<Map<String, int>> {
  OrderCountsCubit(this._repository);

  final OrderRepository _repository;

  @override
  Future<void> load() => guard(_repository.counts);
}
