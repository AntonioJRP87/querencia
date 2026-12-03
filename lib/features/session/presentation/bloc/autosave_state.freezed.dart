// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'autosave_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AutosaveState {

 AutosaveStatus get status; DateTime? get lastSavedAt;
/// Create a copy of AutosaveState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AutosaveStateCopyWith<AutosaveState> get copyWith => _$AutosaveStateCopyWithImpl<AutosaveState>(this as AutosaveState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AutosaveState&&(identical(other.status, status) || other.status == status)&&(identical(other.lastSavedAt, lastSavedAt) || other.lastSavedAt == lastSavedAt));
}


@override
int get hashCode => Object.hash(runtimeType,status,lastSavedAt);

@override
String toString() {
  return 'AutosaveState(status: $status, lastSavedAt: $lastSavedAt)';
}


}

/// @nodoc
abstract mixin class $AutosaveStateCopyWith<$Res>  {
  factory $AutosaveStateCopyWith(AutosaveState value, $Res Function(AutosaveState) _then) = _$AutosaveStateCopyWithImpl;
@useResult
$Res call({
 AutosaveStatus status, DateTime? lastSavedAt
});




}
/// @nodoc
class _$AutosaveStateCopyWithImpl<$Res>
    implements $AutosaveStateCopyWith<$Res> {
  _$AutosaveStateCopyWithImpl(this._self, this._then);

  final AutosaveState _self;
  final $Res Function(AutosaveState) _then;

/// Create a copy of AutosaveState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? lastSavedAt = freezed,}) {
  return _then(_self.copyWith(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AutosaveStatus,lastSavedAt: freezed == lastSavedAt ? _self.lastSavedAt : lastSavedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [AutosaveState].
extension AutosaveStatePatterns on AutosaveState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AutosaveState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AutosaveState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AutosaveState value)  $default,){
final _that = this;
switch (_that) {
case _AutosaveState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AutosaveState value)?  $default,){
final _that = this;
switch (_that) {
case _AutosaveState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AutosaveStatus status,  DateTime? lastSavedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AutosaveState() when $default != null:
return $default(_that.status,_that.lastSavedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AutosaveStatus status,  DateTime? lastSavedAt)  $default,) {final _that = this;
switch (_that) {
case _AutosaveState():
return $default(_that.status,_that.lastSavedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AutosaveStatus status,  DateTime? lastSavedAt)?  $default,) {final _that = this;
switch (_that) {
case _AutosaveState() when $default != null:
return $default(_that.status,_that.lastSavedAt);case _:
  return null;

}
}

}

/// @nodoc


class _AutosaveState implements AutosaveState {
  const _AutosaveState({this.status = AutosaveStatus.idle, this.lastSavedAt});
  

@override@JsonKey() final  AutosaveStatus status;
@override final  DateTime? lastSavedAt;

/// Create a copy of AutosaveState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AutosaveStateCopyWith<_AutosaveState> get copyWith => __$AutosaveStateCopyWithImpl<_AutosaveState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AutosaveState&&(identical(other.status, status) || other.status == status)&&(identical(other.lastSavedAt, lastSavedAt) || other.lastSavedAt == lastSavedAt));
}


@override
int get hashCode => Object.hash(runtimeType,status,lastSavedAt);

@override
String toString() {
  return 'AutosaveState(status: $status, lastSavedAt: $lastSavedAt)';
}


}

/// @nodoc
abstract mixin class _$AutosaveStateCopyWith<$Res> implements $AutosaveStateCopyWith<$Res> {
  factory _$AutosaveStateCopyWith(_AutosaveState value, $Res Function(_AutosaveState) _then) = __$AutosaveStateCopyWithImpl;
@override @useResult
$Res call({
 AutosaveStatus status, DateTime? lastSavedAt
});




}
/// @nodoc
class __$AutosaveStateCopyWithImpl<$Res>
    implements _$AutosaveStateCopyWith<$Res> {
  __$AutosaveStateCopyWithImpl(this._self, this._then);

  final _AutosaveState _self;
  final $Res Function(_AutosaveState) _then;

/// Create a copy of AutosaveState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? lastSavedAt = freezed,}) {
  return _then(_AutosaveState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AutosaveStatus,lastSavedAt: freezed == lastSavedAt ? _self.lastSavedAt : lastSavedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
