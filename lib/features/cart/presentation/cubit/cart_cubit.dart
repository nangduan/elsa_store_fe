import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/bloc/safe_emit.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/network/app_exception.dart';
import '../../data/models/cart_response.dart';
import '../../domain/usecases/add_cart_item_use_case.dart';
import '../../domain/usecases/delete_cart_item_use_case.dart';
import '../../domain/usecases/get_cart_use_case.dart';
import '../../domain/usecases/update_cart_item_quantity_use_case.dart';

enum CartStatus { initial, loading, success, failure, updating }

class CartState extends Equatable {
  final CartStatus status;
  final CartResponse? cart;

  /// Lỗi khi tải giỏ (màn hiện trạng thái lỗi).
  final String? errorMessage;
  final AppErrorKind? errorKind;

  /// Lỗi của một thao tác (thêm / sửa / xoá): giỏ vẫn giữ nguyên, màn chỉ hiện toast. [actionTick] tăng mỗi lần để
  /// cùng một lỗi lặp lại vẫn được báo.
  final String? actionError;
  final int actionTick;

  const CartState({
    this.status = CartStatus.initial,
    this.cart,
    this.errorMessage,
    this.errorKind,
    this.actionError,
    this.actionTick = 0,
  });

  bool get busy => status == CartStatus.updating;

  CartState copyWith({
    CartStatus? status,
    CartResponse? cart,
    String? errorMessage,
    AppErrorKind? errorKind,
    String? actionError,
    int? actionTick,
  }) {
    return CartState(
      status: status ?? this.status,
      cart: cart ?? this.cart,
      errorMessage: errorMessage,
      errorKind: errorKind,
      actionError: actionError,
      actionTick: actionTick ?? this.actionTick,
    );
  }

  @override
  List<Object?> get props => [status, cart, errorMessage, errorKind, actionError, actionTick];
}

@injectable
class CartCubit extends Cubit<CartState> with SafeEmit<CartState> {
  final GetCartUseCase _getCart;
  final AddCartItemUseCase _addItem;
  final UpdateCartItemQuantityUseCase _updateItem;
  final DeleteCartItemUseCase _deleteItem;
  final FlutterSecureStorage _storage;

  CartCubit(
    this._getCart,
    this._addItem,
    this._updateItem,
    this._deleteItem,
    this._storage,
  ) : super(const CartState());

  Future<void> load() async {
    emit(state.copyWith(status: state.cart == null ? CartStatus.loading : CartStatus.updating));
    final userId = await _readUserId();
    if (userId == null) {
      emit(state.copyWith(status: CartStatus.failure, errorMessage: 'Thiếu thông tin người dùng'));
      return;
    }
    try {
      final cart = await _getCart(userId);
      emit(state.copyWith(status: CartStatus.success, cart: cart));
    } catch (error) {
      final exception = AppException.from(error);
      emit(state.copyWith(
        status: CartStatus.failure,
        errorMessage: exception.message,
        errorKind: exception.kind,
      ));
    }
  }

  /// Trả `true` nếu đã thêm (để màn hiện "Đã thêm vào giỏ").
  Future<bool> addItem(int productVariantId, {int quantity = 1}) =>
      _mutate((userId) => _addItem(userId, productVariantId, quantity));

  Future<bool> updateItemQuantity(int itemId, int quantity) =>
      _mutate((userId) => _updateItem(userId, itemId, quantity));

  Future<bool> deleteItem(int itemId) => _mutate((userId) => _deleteItem(userId, itemId));

  Future<bool> _mutate(Future<CartResponse?> Function(int userId) task) async {
    emit(state.copyWith(status: CartStatus.updating));
    final userId = await _readUserId();
    if (userId == null) {
      emit(state.copyWith(status: CartStatus.failure, errorMessage: 'Thiếu thông tin người dùng'));
      return false;
    }
    try {
      final cart = await task(userId);
      emit(state.copyWith(status: CartStatus.success, cart: cart));
      return true;
    } catch (error) {
      // Giữ nguyên giỏ đang hiển thị, chỉ báo lỗi của thao tác.
      emit(state.copyWith(
        status: state.cart == null ? CartStatus.failure : CartStatus.success,
        errorMessage: state.cart == null ? AppException.from(error).message : null,
        actionError: AppException.from(error).message,
        actionTick: state.actionTick + 1,
      ));
      return false;
    }
  }

  Future<int?> _readUserId() async {
    final raw = await _storage.read(key: AppConstants.userId);
    if (raw == null) return null;
    return int.tryParse(raw);
  }
}
