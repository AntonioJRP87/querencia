// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'dev_time_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DevTimeState {

 int get speed; Duration get offset;
/// Create a copy of DevTimeState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DevTimeStateCopyWith<DevTimeState> get copyWith => _$DevTimeStateCopyWithImpl<DevTimeState>(this as DevTimeState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DevTimeState&&(identical(other.speed, speed) || other.speed == speed)&&(identical(other.offset, offset) || other.offset == offset));
}


@override
int get hashCode => Object.hash(runtimeType,speed,offset);

@override
String toString() {
  return 'DevTimeState(speed: $speed, offset: $offset)';
}


}

/// @nodoc
abstract mixin class $DevTimeStateCopyWith<$Res>  {
  factory $DevTimeStateCopyWith(DevTimeState value, $Res Function(DevTimeState) _then) = _$DevTimeStateCopyWithImpl;
@useResult
$Res call({
 int speed, Duration offset
});




}
/// @nodoc
class _$DevTimeStateCopyWithImpl<$Res>
    implements $DevTimeStateCopyWith<$Res> {
  _$DevTimeStateCopyWithImpl(this._self, this._then);

  final DevTimeState _self;
  final $Res Function(DevTimeState) _then;

/// Create a copy of DevTimeState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? speed = null,Object? offset = null,}) {
  return _then(_self.copyWith(
speed: null == speed ? _self.speed : speed // ignore: cast_nullable_to_non_nullable
as int,offset: null == offset ? _self.offset : offset // ignore: cast_nullable_to_non_nullable
as Duration,
  ));
}

}


/// Adds pattern-matching-related methods to [DevTimeState].
extension DevTimeStatePatterns on DevTimeState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DevTimeState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DevTimeState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DevTimeState value)  $default,){
final _that = this;
switch (_that) {
case _DevTimeState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DevTimeState value)?  $default,){
final _that = this;
switch (_that) {
case _DevTimeState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int speed,  Duration offset)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DevTimeState() when $default != null:
return $default(_that.speed,_that.offset);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int speed,  Duration offset)  $default,) {final _that = this;
switch (_that) {
case _DevTimeState():
return $default(_that.speed,_that.offset);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int speed,  Duration offset)?  $default,) {final _that = this;
switch (_that) {
case _DevTimeState() when $default != null:
return $default(_that.speed,_that.offset);case _:
  return null;

}
}

}

/// @nodoc


class _DevTimeState extends DevTimeState {
  const _DevTimeState({required this.speed, required this.offset}): super._();
  

@override final  int speed;
@override final  Duration offset;

/// Create a copy of DevTimeState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DevTimeStateCopyWith<_DevTimeState> get copyWith => __$DevTimeStateCopyWithImpl<_DevTimeState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DevTimeState&&(identical(other.speed, speed) || other.speed == speed)&&(identical(other.offset, offset) || other.offset == offset));
}


@override
int get hashCode => Object.hash(runtimeType,speed,offset);

@override
String toString() {
  return 'DevTimeState(speed: $speed, offset: $offset)';
}


}

/// @nodoc
abstract mixin class _$DevTimeStateCopyWith<$Res> implements $DevTimeStateCopyWith<$Res> {
  factory _$DevTimeStateCopyWith(_DevTimeState value, $Res Function(_DevTimeState) _then) = __$DevTimeStateCopyWithImpl;
@override @useResult
$Res call({
 int speed, Duration offset
});




}
/// @nodoc
class __$DevTimeStateCopyWithImpl<$Res>
    implements _$DevTimeStateCopyWith<$Res> {
  __$DevTimeStateCopyWithImpl(this._self, this._then);

  final _DevTimeState _self;
  final $Res Function(_DevTimeState) _then;

/// Create a copy of DevTimeState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? speed = null,Object? offset = null,}) {
  return _then(_DevTimeState(
speed: null == speed ? _self.speed : speed // ignore: cast_nullable_to_non_nullable
as int,offset: null == offset ? _self.offset : offset // ignore: cast_nullable_to_non_nullable
as Duration,
  ));
}


}

// dart format on
