// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'catch_up.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CatchUp {

 DateTime? get previousLastPlayedAt; Duration get elapsed; int get steps; bool get wasCapped; bool get clockWentBack;
/// Create a copy of CatchUp
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CatchUpCopyWith<CatchUp> get copyWith => _$CatchUpCopyWithImpl<CatchUp>(this as CatchUp, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CatchUp&&(identical(other.previousLastPlayedAt, previousLastPlayedAt) || other.previousLastPlayedAt == previousLastPlayedAt)&&(identical(other.elapsed, elapsed) || other.elapsed == elapsed)&&(identical(other.steps, steps) || other.steps == steps)&&(identical(other.wasCapped, wasCapped) || other.wasCapped == wasCapped)&&(identical(other.clockWentBack, clockWentBack) || other.clockWentBack == clockWentBack));
}


@override
int get hashCode => Object.hash(runtimeType,previousLastPlayedAt,elapsed,steps,wasCapped,clockWentBack);

@override
String toString() {
  return 'CatchUp(previousLastPlayedAt: $previousLastPlayedAt, elapsed: $elapsed, steps: $steps, wasCapped: $wasCapped, clockWentBack: $clockWentBack)';
}


}

/// @nodoc
abstract mixin class $CatchUpCopyWith<$Res>  {
  factory $CatchUpCopyWith(CatchUp value, $Res Function(CatchUp) _then) = _$CatchUpCopyWithImpl;
@useResult
$Res call({
 DateTime? previousLastPlayedAt, Duration elapsed, int steps, bool wasCapped, bool clockWentBack
});




}
/// @nodoc
class _$CatchUpCopyWithImpl<$Res>
    implements $CatchUpCopyWith<$Res> {
  _$CatchUpCopyWithImpl(this._self, this._then);

  final CatchUp _self;
  final $Res Function(CatchUp) _then;

/// Create a copy of CatchUp
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? previousLastPlayedAt = freezed,Object? elapsed = null,Object? steps = null,Object? wasCapped = null,Object? clockWentBack = null,}) {
  return _then(_self.copyWith(
previousLastPlayedAt: freezed == previousLastPlayedAt ? _self.previousLastPlayedAt : previousLastPlayedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,elapsed: null == elapsed ? _self.elapsed : elapsed // ignore: cast_nullable_to_non_nullable
as Duration,steps: null == steps ? _self.steps : steps // ignore: cast_nullable_to_non_nullable
as int,wasCapped: null == wasCapped ? _self.wasCapped : wasCapped // ignore: cast_nullable_to_non_nullable
as bool,clockWentBack: null == clockWentBack ? _self.clockWentBack : clockWentBack // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [CatchUp].
extension CatchUpPatterns on CatchUp {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CatchUp value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CatchUp() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CatchUp value)  $default,){
final _that = this;
switch (_that) {
case _CatchUp():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CatchUp value)?  $default,){
final _that = this;
switch (_that) {
case _CatchUp() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime? previousLastPlayedAt,  Duration elapsed,  int steps,  bool wasCapped,  bool clockWentBack)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CatchUp() when $default != null:
return $default(_that.previousLastPlayedAt,_that.elapsed,_that.steps,_that.wasCapped,_that.clockWentBack);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime? previousLastPlayedAt,  Duration elapsed,  int steps,  bool wasCapped,  bool clockWentBack)  $default,) {final _that = this;
switch (_that) {
case _CatchUp():
return $default(_that.previousLastPlayedAt,_that.elapsed,_that.steps,_that.wasCapped,_that.clockWentBack);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime? previousLastPlayedAt,  Duration elapsed,  int steps,  bool wasCapped,  bool clockWentBack)?  $default,) {final _that = this;
switch (_that) {
case _CatchUp() when $default != null:
return $default(_that.previousLastPlayedAt,_that.elapsed,_that.steps,_that.wasCapped,_that.clockWentBack);case _:
  return null;

}
}

}

/// @nodoc


class _CatchUp extends CatchUp {
  const _CatchUp({required this.previousLastPlayedAt, required this.elapsed, required this.steps, required this.wasCapped, required this.clockWentBack}): super._();
  

@override final  DateTime? previousLastPlayedAt;
@override final  Duration elapsed;
@override final  int steps;
@override final  bool wasCapped;
@override final  bool clockWentBack;

/// Create a copy of CatchUp
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CatchUpCopyWith<_CatchUp> get copyWith => __$CatchUpCopyWithImpl<_CatchUp>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CatchUp&&(identical(other.previousLastPlayedAt, previousLastPlayedAt) || other.previousLastPlayedAt == previousLastPlayedAt)&&(identical(other.elapsed, elapsed) || other.elapsed == elapsed)&&(identical(other.steps, steps) || other.steps == steps)&&(identical(other.wasCapped, wasCapped) || other.wasCapped == wasCapped)&&(identical(other.clockWentBack, clockWentBack) || other.clockWentBack == clockWentBack));
}


@override
int get hashCode => Object.hash(runtimeType,previousLastPlayedAt,elapsed,steps,wasCapped,clockWentBack);

@override
String toString() {
  return 'CatchUp(previousLastPlayedAt: $previousLastPlayedAt, elapsed: $elapsed, steps: $steps, wasCapped: $wasCapped, clockWentBack: $clockWentBack)';
}


}

/// @nodoc
abstract mixin class _$CatchUpCopyWith<$Res> implements $CatchUpCopyWith<$Res> {
  factory _$CatchUpCopyWith(_CatchUp value, $Res Function(_CatchUp) _then) = __$CatchUpCopyWithImpl;
@override @useResult
$Res call({
 DateTime? previousLastPlayedAt, Duration elapsed, int steps, bool wasCapped, bool clockWentBack
});




}
/// @nodoc
class __$CatchUpCopyWithImpl<$Res>
    implements _$CatchUpCopyWith<$Res> {
  __$CatchUpCopyWithImpl(this._self, this._then);

  final _CatchUp _self;
  final $Res Function(_CatchUp) _then;

/// Create a copy of CatchUp
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? previousLastPlayedAt = freezed,Object? elapsed = null,Object? steps = null,Object? wasCapped = null,Object? clockWentBack = null,}) {
  return _then(_CatchUp(
previousLastPlayedAt: freezed == previousLastPlayedAt ? _self.previousLastPlayedAt : previousLastPlayedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,elapsed: null == elapsed ? _self.elapsed : elapsed // ignore: cast_nullable_to_non_nullable
as Duration,steps: null == steps ? _self.steps : steps // ignore: cast_nullable_to_non_nullable
as int,wasCapped: null == wasCapped ? _self.wasCapped : wasCapped // ignore: cast_nullable_to_non_nullable
as bool,clockWentBack: null == clockWentBack ? _self.clockWentBack : clockWentBack // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
