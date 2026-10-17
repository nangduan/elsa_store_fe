// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'home_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$HomeState {
  HomeStatus get status => throw _privateConstructorUsedError;
  List<CategoryResponse> get categories => throw _privateConstructorUsedError;
  List<ProductResponse> get products => throw _privateConstructorUsedError;
  int? get selectedCategoryId => throw _privateConstructorUsedError;

  /// Lỗi lúc mở trang (chưa có gì để hiện): cả trang hiện component lỗi theo nhóm lỗi, có nút tải lại.
  AppException? get loadError => throw _privateConstructorUsedError;

  /// Lỗi khi đổi danh mục: chỉ khối "Hàng mới" hiện lỗi, phần còn lại của trang giữ nguyên.
  AppException? get productsError => throw _privateConstructorUsedError;

  /// Create a copy of HomeState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $HomeStateCopyWith<HomeState> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $HomeStateCopyWith<$Res> {
  factory $HomeStateCopyWith(HomeState value, $Res Function(HomeState) then) =
      _$HomeStateCopyWithImpl<$Res, HomeState>;
  @useResult
  $Res call({
    HomeStatus status,
    List<CategoryResponse> categories,
    List<ProductResponse> products,
    int? selectedCategoryId,
    AppException? loadError,
    AppException? productsError,
  });
}

/// @nodoc
class _$HomeStateCopyWithImpl<$Res, $Val extends HomeState>
    implements $HomeStateCopyWith<$Res> {
  _$HomeStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of HomeState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? status = null,
    Object? categories = null,
    Object? products = null,
    Object? selectedCategoryId = freezed,
    Object? loadError = freezed,
    Object? productsError = freezed,
  }) {
    return _then(
      _value.copyWith(
            status: null == status
                ? _value.status
                : status // ignore: cast_nullable_to_non_nullable
                      as HomeStatus,
            categories: null == categories
                ? _value.categories
                : categories // ignore: cast_nullable_to_non_nullable
                      as List<CategoryResponse>,
            products: null == products
                ? _value.products
                : products // ignore: cast_nullable_to_non_nullable
                      as List<ProductResponse>,
            selectedCategoryId: freezed == selectedCategoryId
                ? _value.selectedCategoryId
                : selectedCategoryId // ignore: cast_nullable_to_non_nullable
                      as int?,
            loadError: freezed == loadError
                ? _value.loadError
                : loadError // ignore: cast_nullable_to_non_nullable
                      as AppException?,
            productsError: freezed == productsError
                ? _value.productsError
                : productsError // ignore: cast_nullable_to_non_nullable
                      as AppException?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$InitialImplCopyWith<$Res>
    implements $HomeStateCopyWith<$Res> {
  factory _$$InitialImplCopyWith(
    _$InitialImpl value,
    $Res Function(_$InitialImpl) then,
  ) = __$$InitialImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    HomeStatus status,
    List<CategoryResponse> categories,
    List<ProductResponse> products,
    int? selectedCategoryId,
    AppException? loadError,
    AppException? productsError,
  });
}

/// @nodoc
class __$$InitialImplCopyWithImpl<$Res>
    extends _$HomeStateCopyWithImpl<$Res, _$InitialImpl>
    implements _$$InitialImplCopyWith<$Res> {
  __$$InitialImplCopyWithImpl(
    _$InitialImpl _value,
    $Res Function(_$InitialImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of HomeState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? status = null,
    Object? categories = null,
    Object? products = null,
    Object? selectedCategoryId = freezed,
    Object? loadError = freezed,
    Object? productsError = freezed,
  }) {
    return _then(
      _$InitialImpl(
        status: null == status
            ? _value.status
            : status // ignore: cast_nullable_to_non_nullable
                  as HomeStatus,
        categories: null == categories
            ? _value._categories
            : categories // ignore: cast_nullable_to_non_nullable
                  as List<CategoryResponse>,
        products: null == products
            ? _value._products
            : products // ignore: cast_nullable_to_non_nullable
                  as List<ProductResponse>,
        selectedCategoryId: freezed == selectedCategoryId
            ? _value.selectedCategoryId
            : selectedCategoryId // ignore: cast_nullable_to_non_nullable
                  as int?,
        loadError: freezed == loadError
            ? _value.loadError
            : loadError // ignore: cast_nullable_to_non_nullable
                  as AppException?,
        productsError: freezed == productsError
            ? _value.productsError
            : productsError // ignore: cast_nullable_to_non_nullable
                  as AppException?,
      ),
    );
  }
}

/// @nodoc

class _$InitialImpl implements _Initial {
  const _$InitialImpl({
    this.status = HomeStatus.initial,
    final List<CategoryResponse> categories = const [],
    final List<ProductResponse> products = const [],
    this.selectedCategoryId,
    this.loadError,
    this.productsError,
  }) : _categories = categories,
       _products = products;

  @override
  @JsonKey()
  final HomeStatus status;
  final List<CategoryResponse> _categories;
  @override
  @JsonKey()
  List<CategoryResponse> get categories {
    if (_categories is EqualUnmodifiableListView) return _categories;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_categories);
  }

  final List<ProductResponse> _products;
  @override
  @JsonKey()
  List<ProductResponse> get products {
    if (_products is EqualUnmodifiableListView) return _products;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_products);
  }

  @override
  final int? selectedCategoryId;

  /// Lỗi lúc mở trang (chưa có gì để hiện): cả trang hiện component lỗi theo nhóm lỗi, có nút tải lại.
  @override
  final AppException? loadError;

  /// Lỗi khi đổi danh mục: chỉ khối "Hàng mới" hiện lỗi, phần còn lại của trang giữ nguyên.
  @override
  final AppException? productsError;

  @override
  String toString() {
    return 'HomeState(status: $status, categories: $categories, products: $products, selectedCategoryId: $selectedCategoryId, loadError: $loadError, productsError: $productsError)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$InitialImpl &&
            (identical(other.status, status) || other.status == status) &&
            const DeepCollectionEquality().equals(
              other._categories,
              _categories,
            ) &&
            const DeepCollectionEquality().equals(other._products, _products) &&
            (identical(other.selectedCategoryId, selectedCategoryId) ||
                other.selectedCategoryId == selectedCategoryId) &&
            (identical(other.loadError, loadError) ||
                other.loadError == loadError) &&
            (identical(other.productsError, productsError) ||
                other.productsError == productsError));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    status,
    const DeepCollectionEquality().hash(_categories),
    const DeepCollectionEquality().hash(_products),
    selectedCategoryId,
    loadError,
    productsError,
  );

  /// Create a copy of HomeState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$InitialImplCopyWith<_$InitialImpl> get copyWith =>
      __$$InitialImplCopyWithImpl<_$InitialImpl>(this, _$identity);
}

abstract class _Initial implements HomeState {
  const factory _Initial({
    final HomeStatus status,
    final List<CategoryResponse> categories,
    final List<ProductResponse> products,
    final int? selectedCategoryId,
    final AppException? loadError,
    final AppException? productsError,
  }) = _$InitialImpl;

  @override
  HomeStatus get status;
  @override
  List<CategoryResponse> get categories;
  @override
  List<ProductResponse> get products;
  @override
  int? get selectedCategoryId;

  /// Lỗi lúc mở trang (chưa có gì để hiện): cả trang hiện component lỗi theo nhóm lỗi, có nút tải lại.
  @override
  AppException? get loadError;

  /// Lỗi khi đổi danh mục: chỉ khối "Hàng mới" hiện lỗi, phần còn lại của trang giữ nguyên.
  @override
  AppException? get productsError;

  /// Create a copy of HomeState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$InitialImplCopyWith<_$InitialImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
