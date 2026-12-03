// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'debug_menu_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DebugMenuState {

 int get speed; bool get absenceSimulated; bool get failed;
/// Create a copy of DebugMenuState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DebugMenuStateCopyWith<DebugMenuState> get copyWith => _$DebugMenuStateCopyWithImpl<DebugMenuState>(this as DebugMenuState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DebugMenuState&&(identical(other.speed, speed) || other.speed == speed)&&(identical(other.absenceSimulated, absenceSimulated) || other.absenceSimulated == absenceSimulated)&&(identical(other.failed, failed) || other.failed == failed));
}


@override
int get hashCode => Object.hash(runtimeType,speed,absenceSimulated,failed);

@override
String toString() {
  return 'DebugMenuState(speed: $speed, absenceSimulated: $absenceSimulated, failed: $failed)';
}


}

/// @nodoc
abstract mixin class $DebugMenuStateCopyWith<$Res>  {
  factory $DebugMenuStateCopyWith(DebugMenuState value, $Res Function(DebugMenuState) _then) = _$DebugMenuStateCopyWithImpl;
@useResult
$Res call({
 int speed, bool absenceSimulated, bool failed
});




}
/// @nodoc
class _$DebugMenuStateCopyWithImpl<$Res>
    implements $DebugMenuStateCopyWith<$Res> {
  _$DebugMenuStateCopyWithImpl(this._self, this._then);

  final DebugMenuState _self;
  final $Res Function(DebugMenuState) _then;

/// Create a copy of DebugMenuState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? speed = null,Object? absenceSimulated = null,Object? failed = null,}) {
  return _then(_self.copyWith(
speed: null == speed ? _self.speed : speed // ignore: cast_nullable_to_non_nullable
as int,absenceSimulated: null == absenceSimulated ? _self.absenceSimulated : absenceSimulated // ignore: cast_nullable_to_non_nullable
as bool,failed: null == failed ? _self.failed : failed // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [DebugMenuState].
extension DebugMenuStatePatterns on DebugMenuState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DebugMenuState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DebugMenuState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DebugMenuState value)  $default,){
final _that = this;
switch (_that) {
case _DebugMenuState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DebugMenuState value)?  $default,){
final _that = this;
switch (_that) {
case _DebugMenuState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int speed,  bool absenceSimulated,  bool failed)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DebugMenuState() when $default != null:
return $default(_that.speed,_that.absenceSimulated,_that.failed);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int speed,  bool absenceSimulated,  bool failed)  $default,) {final _that = this;
switch (_that) {
case _DebugMenuState():
return $default(_that.speed,_that.absenceSimulated,_that.failed);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int speed,  bool absenceSimulated,  bool failed)?  $default,) {final _that = this;
switch (_that) {
case _DebugMenuState() when $default != null:
return $default(_that.speed,_that.absenceSimulated,_that.failed);case _:
  return null;

}
}

}

/// @nodoc


class _DebugMenuState implements DebugMenuState {
  const _DebugMenuState({this.speed = 1, this.absenceSimulated = false, this.failed = false});
  

@override@JsonKey() final  int speed;
@override@JsonKey() final  bool absenceSimulated;
@override@JsonKey() final  bool failed;

/// Create a copy of DebugMenuState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DebugMenuStateCopyWith<_DebugMenuState> get copyWith => __$DebugMenuStateCopyWithImpl<_DebugMenuState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DebugMenuState&&(identical(other.speed, speed) || other.speed == speed)&&(identical(other.absenceSimulated, absenceSimulated) || other.absenceSimulated == absenceSimulated)&&(identical(other.failed, failed) || other.failed == failed));
}


@override
int get hashCode => Object.hash(runtimeType,speed,absenceSimulated,failed);

@override
String toString() {
  return 'DebugMenuState(speed: $speed, absenceSimulated: $absenceSimulated, failed: $failed)';
}


}

/// @nodoc
abstract mixin class _$DebugMenuStateCopyWith<$Res> implements $DebugMenuStateCopyWith<$Res> {
  factory _$DebugMenuStateCopyWith(_DebugMenuState value, $Res Function(_DebugMenuState) _then) = __$DebugMenuStateCopyWithImpl;
@override @useResult
$Res call({
 int speed, bool absenceSimulated, bool failed
});




}
/// @nodoc
class __$DebugMenuStateCopyWithImpl<$Res>
    implements _$DebugMenuStateCopyWith<$Res> {
  __$DebugMenuStateCopyWithImpl(this._self, this._then);

  final _DebugMenuState _self;
  final $Res Function(_DebugMenuState) _then;

/// Create a copy of DebugMenuState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? speed = null,Object? absenceSimulated = null,Object? failed = null,}) {
  return _then(_DebugMenuState(
speed: null == speed ? _self.speed : speed // ignore: cast_nullable_to_non_nullable
as int,absenceSimulated: null == absenceSimulated ? _self.absenceSimulated : absenceSimulated // ignore: cast_nullable_to_non_nullable
as bool,failed: null == failed ? _self.failed : failed // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
