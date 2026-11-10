// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'supplier_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SupplierState {

 SupplierStatus get status; List<SupplierResponse> get suppliers; String? get errorMessage;/// Lỗi khi tải danh sách (khác lỗi thao tác thêm / sửa / xoá): chưa có dữ liệu thì màn hiện component lỗi.
 AppException? get loadError;
/// Create a copy of SupplierState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SupplierStateCopyWith<SupplierState> get copyWith => _$SupplierStateCopyWithImpl<SupplierState>(this as SupplierState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SupplierState&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.suppliers, suppliers)&&(identical(other.errorMessage, errorMessage) || other.errorMessage == errorMessage)&&(identical(other.loadError, loadError) || other.loadError == loadError));
}


@override
int get hashCode => Object.hash(runtimeType,status,const DeepCollectionEquality().hash(suppliers),errorMessage,loadError);

@override
String toString() {
  return 'SupplierState(status: $status, suppliers: $suppliers, errorMessage: $errorMessage, loadError: $loadError)';
}


}

/// @nodoc
abstract mixin class $SupplierStateCopyWith<$Res>  {
  factory $SupplierStateCopyWith(SupplierState value, $Res Function(SupplierState) _then) = _$SupplierStateCopyWithImpl;
@useResult
$Res call({
 SupplierStatus status, List<SupplierResponse> suppliers, String? errorMessage, AppException? loadError
});




}
/// @nodoc
class _$SupplierStateCopyWithImpl<$Res>
    implements $SupplierStateCopyWith<$Res> {
  _$SupplierStateCopyWithImpl(this._self, this._then);

  final SupplierState _self;
  final $Res Function(SupplierState) _then;

/// Create a copy of SupplierState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? suppliers = null,Object? errorMessage = freezed,Object? loadError = freezed,}) {
  return _then(_self.copyWith(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as SupplierStatus,suppliers: null == suppliers ? _self.suppliers : suppliers // ignore: cast_nullable_to_non_nullable
as List<SupplierResponse>,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,loadError: freezed == loadError ? _self.loadError : loadError // ignore: cast_nullable_to_non_nullable
as AppException?,
  ));
}

}


/// Adds pattern-matching-related methods to [SupplierState].
extension SupplierStatePatterns on SupplierState {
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( SupplierStatus status,  List<SupplierResponse> suppliers,  String? errorMessage,  AppException? loadError)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Initial() when $default != null:
return $default(_that.status,_that.suppliers,_that.errorMessage,_that.loadError);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( SupplierStatus status,  List<SupplierResponse> suppliers,  String? errorMessage,  AppException? loadError)  $default,) {final _that = this;
switch (_that) {
case _Initial():
return $default(_that.status,_that.suppliers,_that.errorMessage,_that.loadError);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( SupplierStatus status,  List<SupplierResponse> suppliers,  String? errorMessage,  AppException? loadError)?  $default,) {final _that = this;
switch (_that) {
case _Initial() when $default != null:
return $default(_that.status,_that.suppliers,_that.errorMessage,_that.loadError);case _:
  return null;

}
}

}

/// @nodoc


class _Initial implements SupplierState {
  const _Initial({this.status = SupplierStatus.initial, final  List<SupplierResponse> suppliers = const [], this.errorMessage, this.loadError}): _suppliers = suppliers;
  

@override@JsonKey() final  SupplierStatus status;
 final  List<SupplierResponse> _suppliers;
@override@JsonKey() List<SupplierResponse> get suppliers {
  if (_suppliers is EqualUnmodifiableListView) return _suppliers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_suppliers);
}

@override final  String? errorMessage;
/// Lỗi khi tải danh sách (khác lỗi thao tác thêm / sửa / xoá): chưa có dữ liệu thì màn hiện component lỗi.
@override final  AppException? loadError;

/// Create a copy of SupplierState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InitialCopyWith<_Initial> get copyWith => __$InitialCopyWithImpl<_Initial>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Initial&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other._suppliers, _suppliers)&&(identical(other.errorMessage, errorMessage) || other.errorMessage == errorMessage)&&(identical(other.loadError, loadError) || other.loadError == loadError));
}


@override
int get hashCode => Object.hash(runtimeType,status,const DeepCollectionEquality().hash(_suppliers),errorMessage,loadError);

@override
String toString() {
  return 'SupplierState(status: $status, suppliers: $suppliers, errorMessage: $errorMessage, loadError: $loadError)';
}


}

/// @nodoc
abstract mixin class _$InitialCopyWith<$Res> implements $SupplierStateCopyWith<$Res> {
  factory _$InitialCopyWith(_Initial value, $Res Function(_Initial) _then) = __$InitialCopyWithImpl;
@override @useResult
$Res call({
 SupplierStatus status, List<SupplierResponse> suppliers, String? errorMessage, AppException? loadError
});




}
/// @nodoc
class __$InitialCopyWithImpl<$Res>
    implements _$InitialCopyWith<$Res> {
  __$InitialCopyWithImpl(this._self, this._then);

  final _Initial _self;
  final $Res Function(_Initial) _then;

/// Create a copy of SupplierState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? suppliers = null,Object? errorMessage = freezed,Object? loadError = freezed,}) {
  return _then(_Initial(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as SupplierStatus,suppliers: null == suppliers ? _self._suppliers : suppliers // ignore: cast_nullable_to_non_nullable
as List<SupplierResponse>,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,loadError: freezed == loadError ? _self.loadError : loadError // ignore: cast_nullable_to_non_nullable
as AppException?,
  ));
}


}

// dart format on
