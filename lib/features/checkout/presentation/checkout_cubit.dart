import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../core/bloc/load_state.dart';
import '../../../core/network/app_exception.dart';
import '../../orders/data/models/order_response.dart';
import '../domain/entities/checkout.dart';
import '../domain/usecases/checkout_usecases.dart';

class CheckoutState extends Equatable {
  const CheckoutState({
    this.quote = const LoadState<Quote>(),
    this.address,
    this.addressesLoaded = false,
    this.method = PaymentMethod.cod,
    this.couponError,
    this.applyingCoupon = false,
  });

  /// Báo giá hiện tại (BE tính giá, khuyến mãi, mã giảm giá, tồn kho).
  final LoadState<Quote> quote;
  final ShippingAddress? address;
  final bool addressesLoaded;
  final PaymentMethod method;
  final String? couponError;
  final bool applyingCoupon;

  /// Mã giảm giá đang áp (lấy từ báo giá — BE đã chấp nhận).
  String? get couponCode => quote.data?.couponCode;

  bool get canPlace => quote.data != null && !quote.data!.stockProblem && address != null && !quote.isLoading;

  CheckoutState copyWith({
    LoadState<Quote>? quote,
    ShippingAddress? address,
    bool? addressesLoaded,
    PaymentMethod? method,
    String? couponError,
    bool clearCouponError = false,
    bool? applyingCoupon,
  }) {
    return CheckoutState(
      quote: quote ?? this.quote,
      address: address ?? this.address,
      addressesLoaded: addressesLoaded ?? this.addressesLoaded,
      method: method ?? this.method,
      couponError: clearCouponError ? null : couponError ?? this.couponError,
      applyingCoupon: applyingCoupon ?? this.applyingCoupon,
    );
  }

  @override
  List<Object?> get props => [quote, address, addressesLoaded, method, couponError, applyingCoupon];
}

@injectable
class CheckoutCubit extends Cubit<CheckoutState> {
  CheckoutCubit(this._quote, this._addresses, this._place) : super(const CheckoutState());

  final QuoteCheckout _quote;
  final GetAddresses _addresses;
  final PlaceOrder _place;

  List<CheckoutLine> _lines = const [];
  bool _fromCart = false;

  CheckoutCubit init(List<CheckoutLine> lines, {bool fromCart = false}) {
    _lines = lines;
    _fromCart = fromCart;
    return this;
  }

  List<CheckoutLine> get lines => _lines;

  Future<void> load() => Future.wait([refreshQuote(), loadAddresses()]);

  /// Báo giá lại (giữ mã giảm giá đang áp).
  Future<void> refreshQuote() async {
    emit(state.copyWith(quote: state.quote.toLoading()));
    try {
      final quote = await _quote(_lines, couponCode: state.couponCode);
      if (!isClosed) emit(state.copyWith(quote: state.quote.toSuccess(quote)));
    } catch (error) {
      if (!isClosed) emit(state.copyWith(quote: state.quote.toError(error)));
    }
  }

  /// Chọn địa chỉ mặc định (hoặc địa chỉ đầu tiên) nếu chưa chọn.
  Future<void> loadAddresses({int? preferId}) async {
    try {
      final list = await _addresses();
      if (isClosed) return;
      ShippingAddress? chosen;
      if (preferId != null) {
        chosen = list.where((a) => a.id == preferId).firstOrNull;
      }
      chosen ??= state.address == null
          ? (list.where((a) => a.isDefault).firstOrNull ?? list.firstOrNull)
          : list.where((a) => a.id == state.address!.id).firstOrNull ?? list.firstOrNull;
      emit(CheckoutState(
        quote: state.quote,
        address: chosen,
        addressesLoaded: true,
        method: state.method,
        couponError: state.couponError,
        applyingCoupon: state.applyingCoupon,
      ));
    } catch (_) {
      // Sổ địa chỉ lỗi không chặn màn: khách vẫn thêm được địa chỉ mới.
      if (!isClosed) emit(state.copyWith(addressesLoaded: true));
    }
  }

  void selectAddress(ShippingAddress address) => emit(state.copyWith(address: address));

  void selectMethod(PaymentMethod method) => emit(state.copyWith(method: method));

  /// Áp mã; sai / hết hạn / chưa đủ điều kiện thì giữ báo giá cũ và hiện lý do dưới ô nhập.
  Future<bool> applyCoupon(String code) async {
    final trimmed = code.trim();
    if (trimmed.isEmpty) return false;
    emit(state.copyWith(applyingCoupon: true, clearCouponError: true));
    try {
      final quote = await _quote(_lines, couponCode: trimmed);
      if (!isClosed) {
        emit(state.copyWith(quote: state.quote.toSuccess(quote), applyingCoupon: false));
      }
      return true;
    } catch (error) {
      if (!isClosed) {
        emit(state.copyWith(applyingCoupon: false, couponError: AppException.from(error).message));
      }
      return false;
    }
  }

  Future<void> removeCoupon() async {
    emit(state.copyWith(applyingCoupon: true, clearCouponError: true));
    try {
      final quote = await _quote(_lines);
      if (!isClosed) emit(state.copyWith(quote: state.quote.toSuccess(quote), applyingCoupon: false));
    } catch (error) {
      if (!isClosed) emit(state.copyWith(applyingCoupon: false, couponError: AppException.from(error).message));
    }
  }

  Future<ActionResult<OrderResponse>> place({String? note}) {
    final address = state.address;
    if (address == null) {
      return Future.value(const ActionResult.failure('Hãy thêm địa chỉ giao hàng trước khi đặt.'));
    }
    return runAction(() => _place(
          lines: _lines,
          address: address,
          method: state.method,
          couponCode: state.couponCode,
          note: note,
          fromCart: _fromCart,
        ));
  }
}
