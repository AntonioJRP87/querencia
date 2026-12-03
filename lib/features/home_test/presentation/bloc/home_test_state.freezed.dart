// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'home_test_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$HomeTestState {

 DateTime get now; DateTime? get previousLastPlayedAt; int get steps; bool get wasCapped; bool get clockWentBack;
/// Create a copy of HomeTestState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HomeTestStateCopyWith<HomeTestState> get copyWith => _$HomeTestStateCopyWithImpl<HomeTestState>(this as HomeTestState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HomeTestState&&(identical(other.now, now) || other.now == now)&&(identical(other.previousLastPlayedAt, previousLastPlayedAt) || other.previousLastPlayedAt == previousLastPlayedAt)&&(identical(other.steps, steps) || other.steps == steps)&&(identical(other.wasCapped, wasCapped) || other.wasCapped == wasCapped)&&(identical(other.clockWentBack, clockWentBack) || other.clockWentBack == clockWentBack));
}


@override
int get hashCode => Object.hash(runtimeType,now,previousLastPlayedAt,steps,wasCapped,clockWentBack);

@override
String toString() {
  return 'HomeTestState(now: $now, previousLastPlayedAt: $previousLastPlayedAt, steps: $steps, wasCapped: $wasCapped, clockWentBack: $clockWentBack)';
}


}

/// @nodoc
abstract mixin class $HomeTestStateCopyWith<$Res>  {
  factory $HomeTestStateCopyWith(HomeTestState value, $Res Function(HomeTestState) _then) = _$HomeTestStateCopyWithImpl;
@useResult
$Res call({
 DateTime now, DateTime? previousLastPlayedAt, int steps, bool wasCapped, bool clockWentBack
});




}
/// @nodoc
class _$HomeTestStateCopyWithImpl<$Res>
    implements $HomeTestStateCopyWith<$Res> {
  _$HomeTestStateCopyWithImpl(this._self, this._then);

  final HomeTestState _self;
  final $Res Function(HomeTestState) _then;

/// Create a copy of HomeTestState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? now = null,Object? previousLastPlayedAt = freezed,Object? steps = null,Object? wasCapped = null,Object? clockWentBack = null,}) {
  return _then(_self.copyWith(
now: null == now ? _self.now : now // ignore: cast_nullable_to_non_nullable
as DateTime,previousLastPlayedAt: freezed == previousLastPlayedAt ? _self.previousLastPlayedAt : previousLastPlayedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,steps: null == steps ? _self.steps : steps // ignore: cast_nullable_to_non_nullable
as int,wasCapped: null == wasCapped ? _self.wasCapped : wasCapped // ignore: cast_nullable_to_non_nullable
as bool,clockWentBack: null == clockWentBack ? _self.clockWentBack : clockWentBack // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [HomeTestState].
extension HomeTestStatePatterns on HomeTestState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HomeTestState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HomeTestState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HomeTestState value)  $default,){
final _that = this;
switch (_that) {
case _HomeTestState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HomeTestState value)?  $default,){
final _that = this;
switch (_that) {
case _HomeTestState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime now,  DateTime? previousLastPlayedAt,  int steps,  bool wasCapped,  bool clockWentBack)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HomeTestState() when $default != null:
return $default(_that.now,_that.previousLastPlayedAt,_that.steps,_that.wasCapped,_that.clockWentBack);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime now,  DateTime? previousLastPlayedAt,  int steps,  bool wasCapped,  bool clockWentBack)  $default,) {final _that = this;
switch (_that) {
case _HomeTestState():
return $default(_that.now,_that.previousLastPlayedAt,_that.steps,_that.wasCapped,_that.clockWentBack);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime now,  DateTime? previousLastPlayedAt,  int steps,  bool wasCapped,  bool clockWentBack)?  $default,) {final _that = this;
switch (_that) {
case _HomeTestState() when $default != null:
return $default(_that.now,_that.previousLastPlayedAt,_that.steps,_that.wasCapped,_that.clockWentBack);case _:
  return null;

}
}

}

/// @nodoc


class _HomeTestState implements HomeTestState {
  const _HomeTestState({required this.now, this.previousLastPlayedAt, this.steps = 0, this.wasCapped = false, this.clockWentBack = false});
  

@override final  DateTime now;
@override final  DateTime? previousLastPlayedAt;
@override@JsonKey() final  int steps;
@override@JsonKey() final  bool wasCapped;
@override@JsonKey() final  bool clockWentBack;

/// Create a copy of HomeTestState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HomeTestStateCopyWith<_HomeTestState> get copyWith => __$HomeTestStateCopyWithImpl<_HomeTestState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _HomeTestState&&(identical(other.now, now) || other.now == now)&&(identical(other.previousLastPlayedAt, previousLastPlayedAt) || other.previousLastPlayedAt == previousLastPlayedAt)&&(identical(other.steps, steps) || other.steps == steps)&&(identical(other.wasCapped, wasCapped) || other.wasCapped == wasCapped)&&(identical(other.clockWentBack, clockWentBack) || other.clockWentBack == clockWentBack));
}


@override
int get hashCode => Object.hash(runtimeType,now,previousLastPlayedAt,steps,wasCapped,clockWentBack);

@override
String toString() {
  return 'HomeTestState(now: $now, previousLastPlayedAt: $previousLastPlayedAt, steps: $steps, wasCapped: $wasCapped, clockWentBack: $clockWentBack)';
}


}

/// @nodoc
abstract mixin class _$HomeTestStateCopyWith<$Res> implements $HomeTestStateCopyWith<$Res> {
  factory _$HomeTestStateCopyWith(_HomeTestState value, $Res Function(_HomeTestState) _then) = __$HomeTestStateCopyWithImpl;
@override @useResult
$Res call({
 DateTime now, DateTime? previousLastPlayedAt, int steps, bool wasCapped, bool clockWentBack
});




}
/// @nodoc
class __$HomeTestStateCopyWithImpl<$Res>
    implements _$HomeTestStateCopyWith<$Res> {
  __$HomeTestStateCopyWithImpl(this._self, this._then);

  final _HomeTestState _self;
  final $Res Function(_HomeTestState) _then;

/// Create a copy of HomeTestState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? now = null,Object? previousLastPlayedAt = freezed,Object? steps = null,Object? wasCapped = null,Object? clockWentBack = null,}) {
  return _then(_HomeTestState(
now: null == now ? _self.now : now // ignore: cast_nullable_to_non_nullable
as DateTime,previousLastPlayedAt: freezed == previousLastPlayedAt ? _self.previousLastPlayedAt : previousLastPlayedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,steps: null == steps ? _self.steps : steps // ignore: cast_nullable_to_non_nullable
as int,wasCapped: null == wasCapped ? _self.wasCapped : wasCapped // ignore: cast_nullable_to_non_nullable
as bool,clockWentBack: null == clockWentBack ? _self.clockWentBack : clockWentBack // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
