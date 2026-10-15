import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:retrofit/retrofit.dart';

import '../../core/bloc/load_state.dart';
import '../../core/enums/app_enums.dart';
import '../../core/network/api_response.dart';
import '../home/data/models/product_response.dart';
import '../auth/presentation/session/session_cubit.dart';

part 'wishlist.g.dart';

@RestApi()
abstract class WishlistApi {
  factory WishlistApi(Dio dio, {String? baseUrl}) = _WishlistApi;

  @GET('/wishlist')
  Future<ApiResponse> list();

  @GET('/wishlist/ids')
  Future<ApiResponse> ids();

  @POST('/wishlist/{id}')
  Future<ApiResponse> add(@Path('id') int productId);

  @DELETE('/wishlist/{id}')
  Future<ApiResponse> remove(@Path('id') int productId);
}

@module
abstract class WishlistApiModule {
  @lazySingleton
  WishlistApi wishlistApi(Dio dio) => WishlistApi(dio);
}

abstract interface class WishlistRepository {
  Future<List<ProductResponse>> products();

  Future<Set<int>> ids();

  Future<Set<int>> add(int productId);

  Future<Set<int>> remove(int productId);
}

@LazySingleton(as: WishlistRepository)
class WishlistRepositoryImpl implements WishlistRepository {
  WishlistRepositoryImpl(this._api);

  final WishlistApi _api;

  static Set<int> _ids(ApiResponse response) {
    response.ensureSuccess();
    final data = response.data;
    return data is List ? {for (final id in data) if (id is num) id.toInt()} : <int>{};
  }

  @override
  Future<List<ProductResponse>> products() async => (await _api.list()).parseList(ProductResponse.fromJson);

  @override
  Future<Set<int>> ids() async => _ids(await _api.ids());

  @override
  Future<Set<int>> add(int productId) async => _ids(await _api.add(productId));

  @override
  Future<Set<int>> remove(int productId) async => _ids(await _api.remove(productId));
}

/// Id sản phẩm khách đã thả tim — dùng chung toàn app để mọi thẻ sản phẩm tô đúng trái tim. Tự tải khi khách hàng đăng
/// nhập, tự xoá khi đăng xuất / đổi sang tài khoản không phải khách.
@lazySingleton
class WishlistCubit extends Cubit<Set<int>> {
  WishlistCubit(WishlistRepository repository, SessionCubit session)
      : this.watching(repository, session.stream.map((s) => s.session?.role), session.session?.role);

  /// Theo dõi vai trò người dùng hiện tại (tách ra để test không phải dựng cả SessionCubit).
  WishlistCubit.watching(this._repository, Stream<Role?> roles, Role? current) : super(const {}) {
    _roles = roles.listen(_sync);
    _sync(current);
  }

  final WishlistRepository _repository;
  late final StreamSubscription<Role?> _roles;
  bool _enabled = false;

  /// Chỉ tài khoản khách hàng có danh sách yêu thích.
  bool get enabled => _enabled;

  void _sync(Role? role) {
    _enabled = role?.isCustomer ?? false;
    if (_enabled) {
      load();
    } else if (state.isNotEmpty && !isClosed) {
      emit(const {});
    }
  }

  Future<void> load() async {
    try {
      final ids = await _repository.ids();
      if (!isClosed) emit(ids);
    } catch (_) {
      // Không tải được thì để trái tim rỗng; lần thả tim sau sẽ đồng bộ lại.
    }
  }

  bool contains(int? productId) => productId != null && state.contains(productId);

  /// Thả / bỏ tim: đổi ngay trên giao diện, lỗi thì trả lại như cũ.
  Future<ActionResult<Set<int>>> toggle(int productId) async {
    final before = state;
    final liked = before.contains(productId);
    emit(liked ? ({...before}..remove(productId)) : {...before, productId});
    final result = await runAction(() => liked ? _repository.remove(productId) : _repository.add(productId));
    if (isClosed) return result;
    emit(result.isSuccess ? result.value! : before);
    return result;
  }

  @override
  Future<void> close() async {
    await _roles.cancel();
    return super.close();
  }
}

/// Danh sách sản phẩm yêu thích (màn "Sản phẩm yêu thích").
@injectable
class WishlistProductsCubit extends LoadCubit<List<ProductResponse>> {
  WishlistProductsCubit(this._repository);

  final WishlistRepository _repository;

  @override
  Future<void> load() => guard(_repository.products);
}
