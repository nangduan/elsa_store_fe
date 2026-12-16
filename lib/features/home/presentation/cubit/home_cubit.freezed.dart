// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'home_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$HomeState {

 HomeStatus get status; List<CategoryResponse> get categories; List<ProductResponse> get products; int? get selectedCategoryId;/// Trang sản phẩm đã tải gần nhất (từ 0), còn trang sau không, đang tải thêm không.
 int get page; bool get hasMore; bool get loadingMore;/// Lỗi lúc mở trang (chưa có gì để hiện): cả trang hiện component lỗi theo nhóm lỗi, có nút tải lại.
 AppException? get loadError;/// Lỗi khi đổi danh mục: chỉ khối "Hàng mới" hiện lỗi, phần còn lại của trang giữ nguyên.
 AppException? get productsError;
/// Create a copy of HomeState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HomeStateCopyWith<HomeState> get copyWith => _$HomeStateCopyWithImpl<HomeState>(this as HomeState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HomeState&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.categories, categories)&&const DeepCollectionEquality().equals(other.products, products)&&(identical(other.selectedCategoryId, selectedCategoryId) || other.selectedCategoryId == selectedCategoryId)&&(identical(other.page, page) || other.page == page)&&(identical(other.hasMore, hasMore) || other.hasMore == hasMore)&&(identical(other.loadingMore, loadingMore) || other.loadingMore == loadingMore)&&(identical(other.loadError, loadError) || other.loadError == loadError)&&(identical(other.productsError, productsError) || other.productsError == productsError));
}


@override
int get hashCode => Object.hash(runtimeType,status,const DeepCollectionEquality().hash(categories),const DeepCollectionEquality().hash(products),selectedCategoryId,page,hasMore,loadingMore,loadError,productsError);

@override
String toString() {
  return 'HomeState(status: $status, categories: $categories, products: $products, selectedCategoryId: $selectedCategoryId, page: $page, hasMore: $hasMore, loadingMore: $loadingMore, loadError: $loadError, productsError: $productsError)';
}


}

/// @nodoc
abstract mixin class $HomeStateCopyWith<$Res>  {
  factory $HomeStateCopyWith(HomeState value, $Res Function(HomeState) _then) = _$HomeStateCopyWithImpl;
@useResult
$Res call({
 HomeStatus status, List<CategoryResponse> categories, List<ProductResponse> products, int? selectedCategoryId, int page, bool hasMore, bool loadingMore, AppException? loadError, AppException? productsError
});




}
/// @nodoc
class _$HomeStateCopyWithImpl<$Res>
    implements $HomeStateCopyWith<$Res> {
  _$HomeStateCopyWithImpl(this._self, this._then);

  final HomeState _self;
  final $Res Function(HomeState) _then;

/// Create a copy of HomeState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? categories = null,Object? products = null,Object? selectedCategoryId = freezed,Object? page = null,Object? hasMore = null,Object? loadingMore = null,Object? loadError = freezed,Object? productsError = freezed,}) {
  return _then(_self.copyWith(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as HomeStatus,categories: null == categories ? _self.categories : categories // ignore: cast_nullable_to_non_nullable
as List<CategoryResponse>,products: null == products ? _self.products : products // ignore: cast_nullable_to_non_nullable
as List<ProductResponse>,selectedCategoryId: freezed == selectedCategoryId ? _self.selectedCategoryId : selectedCategoryId // ignore: cast_nullable_to_non_nullable
as int?,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,loadingMore: null == loadingMore ? _self.loadingMore : loadingMore // ignore: cast_nullable_to_non_nullable
as bool,loadError: freezed == loadError ? _self.loadError : loadError // ignore: cast_nullable_to_non_nullable
as AppException?,productsError: freezed == productsError ? _self.productsError : productsError // ignore: cast_nullable_to_non_nullable
as AppException?,
  ));
}

}


/// Adds pattern-matching-related methods to [HomeState].
extension HomeStatePatterns on HomeState {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Initial value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Initial() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Initial value)  $default,){
final _that = this;
switch (_that) {
case _Initial():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Initial value)?  $default,){
final _that = this;
switch (_that) {
case _Initial() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( HomeStatus status,  List<CategoryResponse> categories,  List<ProductResponse> products,  int? selectedCategoryId,  int page,  bool hasMore,  bool loadingMore,  AppException? loadError,  AppException? productsError)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Initial() when $default != null:
return $default(_that.status,_that.categories,_that.products,_that.selectedCategoryId,_that.page,_that.hasMore,_that.loadingMore,_that.loadError,_that.productsError);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( HomeStatus status,  List<CategoryResponse> categories,  List<ProductResponse> products,  int? selectedCategoryId,  int page,  bool hasMore,  bool loadingMore,  AppException? loadError,  AppException? productsError)  $default,) {final _that = this;
switch (_that) {
case _Initial():
return $default(_that.status,_that.categories,_that.products,_that.selectedCategoryId,_that.page,_that.hasMore,_that.loadingMore,_that.loadError,_that.productsError);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( HomeStatus status,  List<CategoryResponse> categories,  List<ProductResponse> products,  int? selectedCategoryId,  int page,  bool hasMore,  bool loadingMore,  AppException? loadError,  AppException? productsError)?  $default,) {final _that = this;
switch (_that) {
case _Initial() when $default != null:
return $default(_that.status,_that.categories,_that.products,_that.selectedCategoryId,_that.page,_that.hasMore,_that.loadingMore,_that.loadError,_that.productsError);case _:
  return null;

}
}

}

/// @nodoc


class _Initial implements HomeState {
  const _Initial({this.status = HomeStatus.initial, final  List<CategoryResponse> categories = const [], final  List<ProductResponse> products = const [], this.selectedCategoryId, this.page = 0, this.hasMore = false, this.loadingMore = false, this.loadError, this.productsError}): _categories = categories,_products = products;
  

@override@JsonKey() final  HomeStatus status;
 final  List<CategoryResponse> _categories;
@override@JsonKey() List<CategoryResponse> get categories {
  if (_categories is EqualUnmodifiableListView) return _categories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_categories);
}

 final  List<ProductResponse> _products;
@override@JsonKey() List<ProductResponse> get products {
  if (_products is EqualUnmodifiableListView) return _products;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_products);
}

@override final  int? selectedCategoryId;
/// Trang sản phẩm đã tải gần nhất (từ 0), còn trang sau không, đang tải thêm không.
@override@JsonKey() final  int page;
@override@JsonKey() final  bool hasMore;
@override@JsonKey() final  bool loadingMore;
/// Lỗi lúc mở trang (chưa có gì để hiện): cả trang hiện component lỗi theo nhóm lỗi, có nút tải lại.
@override final  AppException? loadError;
/// Lỗi khi đổi danh mục: chỉ khối "Hàng mới" hiện lỗi, phần còn lại của trang giữ nguyên.
@override final  AppException? productsError;

/// Create a copy of HomeState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InitialCopyWith<_Initial> get copyWith => __$InitialCopyWithImpl<_Initial>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Initial&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other._categories, _categories)&&const DeepCollectionEquality().equals(other._products, _products)&&(identical(other.selectedCategoryId, selectedCategoryId) || other.selectedCategoryId == selectedCategoryId)&&(identical(other.page, page) || other.page == page)&&(identical(other.hasMore, hasMore) || other.hasMore == hasMore)&&(identical(other.loadingMore, loadingMore) || other.loadingMore == loadingMore)&&(identical(other.loadError, loadError) || other.loadError == loadError)&&(identical(other.productsError, productsError) || other.productsError == productsError));
}


@override
int get hashCode => Object.hash(runtimeType,status,const DeepCollectionEquality().hash(_categories),const DeepCollectionEquality().hash(_products),selectedCategoryId,page,hasMore,loadingMore,loadError,productsError);

@override
String toString() {
  return 'HomeState(status: $status, categories: $categories, products: $products, selectedCategoryId: $selectedCategoryId, page: $page, hasMore: $hasMore, loadingMore: $loadingMore, loadError: $loadError, productsError: $productsError)';
}


}

/// @nodoc
abstract mixin class _$InitialCopyWith<$Res> implements $HomeStateCopyWith<$Res> {
  factory _$InitialCopyWith(_Initial value, $Res Function(_Initial) _then) = __$InitialCopyWithImpl;
@override @useResult
$Res call({
 HomeStatus status, List<CategoryResponse> categories, List<ProductResponse> products, int? selectedCategoryId, int page, bool hasMore, bool loadingMore, AppException? loadError, AppException? productsError
});




}
/// @nodoc
class __$InitialCopyWithImpl<$Res>
    implements _$InitialCopyWith<$Res> {
  __$InitialCopyWithImpl(this._self, this._then);

  final _Initial _self;
  final $Res Function(_Initial) _then;

/// Create a copy of HomeState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? categories = null,Object? products = null,Object? selectedCategoryId = freezed,Object? page = null,Object? hasMore = null,Object? loadingMore = null,Object? loadError = freezed,Object? productsError = freezed,}) {
  return _then(_Initial(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as HomeStatus,categories: null == categories ? _self._categories : categories // ignore: cast_nullable_to_non_nullable
as List<CategoryResponse>,products: null == products ? _self._products : products // ignore: cast_nullable_to_non_nullable
as List<ProductResponse>,selectedCategoryId: freezed == selectedCategoryId ? _self.selectedCategoryId : selectedCategoryId // ignore: cast_nullable_to_non_nullable
as int?,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,loadingMore: null == loadingMore ? _self.loadingMore : loadingMore // ignore: cast_nullable_to_non_nullable
as bool,loadError: freezed == loadError ? _self.loadError : loadError // ignore: cast_nullable_to_non_nullable
as AppException?,productsError: freezed == productsError ? _self.productsError : productsError // ignore: cast_nullable_to_non_nullable
as AppException?,
  ));
}


}

// dart format on
