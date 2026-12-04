// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'joystick_reading.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$JoystickReading {

/// Where the thumb is drawn, from the centre of the base: the offset of
/// the finger, stopped at the edge of the base.
 ScreenPoint get thumbOffset;/// The direction of the finger on the screen, as a vector of length 1; it
/// is `(0, 0)` when the finger is on the centre.
 ScreenPoint get direction;/// How far the thumb is from the centre, from 0 to 1 (1 is at the edge of
/// the base).
 double get tilt;
/// Create a copy of JoystickReading
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JoystickReadingCopyWith<JoystickReading> get copyWith => _$JoystickReadingCopyWithImpl<JoystickReading>(this as JoystickReading, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is JoystickReading&&(identical(other.thumbOffset, thumbOffset) || other.thumbOffset == thumbOffset)&&(identical(other.direction, direction) || other.direction == direction)&&(identical(other.tilt, tilt) || other.tilt == tilt));
}


@override
int get hashCode => Object.hash(runtimeType,thumbOffset,direction,tilt);

@override
String toString() {
  return 'JoystickReading(thumbOffset: $thumbOffset, direction: $direction, tilt: $tilt)';
}


}

/// @nodoc
abstract mixin class $JoystickReadingCopyWith<$Res>  {
  factory $JoystickReadingCopyWith(JoystickReading value, $Res Function(JoystickReading) _then) = _$JoystickReadingCopyWithImpl;
@useResult
$Res call({
 ScreenPoint thumbOffset, ScreenPoint direction, double tilt
});


$ScreenPointCopyWith<$Res> get thumbOffset;$ScreenPointCopyWith<$Res> get direction;

}
/// @nodoc
class _$JoystickReadingCopyWithImpl<$Res>
    implements $JoystickReadingCopyWith<$Res> {
  _$JoystickReadingCopyWithImpl(this._self, this._then);

  final JoystickReading _self;
  final $Res Function(JoystickReading) _then;

/// Create a copy of JoystickReading
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? thumbOffset = null,Object? direction = null,Object? tilt = null,}) {
  return _then(_self.copyWith(
thumbOffset: null == thumbOffset ? _self.thumbOffset : thumbOffset // ignore: cast_nullable_to_non_nullable
as ScreenPoint,direction: null == direction ? _self.direction : direction // ignore: cast_nullable_to_non_nullable
as ScreenPoint,tilt: null == tilt ? _self.tilt : tilt // ignore: cast_nullable_to_non_nullable
as double,
  ));
}
/// Create a copy of JoystickReading
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ScreenPointCopyWith<$Res> get thumbOffset {
  
  return $ScreenPointCopyWith<$Res>(_self.thumbOffset, (value) {
    return _then(_self.copyWith(thumbOffset: value));
  });
}/// Create a copy of JoystickReading
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ScreenPointCopyWith<$Res> get direction {
  
  return $ScreenPointCopyWith<$Res>(_self.direction, (value) {
    return _then(_self.copyWith(direction: value));
  });
}
}


/// Adds pattern-matching-related methods to [JoystickReading].
extension JoystickReadingPatterns on JoystickReading {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _JoystickReading value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _JoystickReading() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _JoystickReading value)  $default,){
final _that = this;
switch (_that) {
case _JoystickReading():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _JoystickReading value)?  $default,){
final _that = this;
switch (_that) {
case _JoystickReading() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ScreenPoint thumbOffset,  ScreenPoint direction,  double tilt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _JoystickReading() when $default != null:
return $default(_that.thumbOffset,_that.direction,_that.tilt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ScreenPoint thumbOffset,  ScreenPoint direction,  double tilt)  $default,) {final _that = this;
switch (_that) {
case _JoystickReading():
return $default(_that.thumbOffset,_that.direction,_that.tilt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ScreenPoint thumbOffset,  ScreenPoint direction,  double tilt)?  $default,) {final _that = this;
switch (_that) {
case _JoystickReading() when $default != null:
return $default(_that.thumbOffset,_that.direction,_that.tilt);case _:
  return null;

}
}

}

/// @nodoc


class _JoystickReading implements JoystickReading {
  const _JoystickReading({required this.thumbOffset, required this.direction, required this.tilt});
  

/// Where the thumb is drawn, from the centre of the base: the offset of
/// the finger, stopped at the edge of the base.
@override final  ScreenPoint thumbOffset;
/// The direction of the finger on the screen, as a vector of length 1; it
/// is `(0, 0)` when the finger is on the centre.
@override final  ScreenPoint direction;
/// How far the thumb is from the centre, from 0 to 1 (1 is at the edge of
/// the base).
@override final  double tilt;

/// Create a copy of JoystickReading
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$JoystickReadingCopyWith<_JoystickReading> get copyWith => __$JoystickReadingCopyWithImpl<_JoystickReading>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _JoystickReading&&(identical(other.thumbOffset, thumbOffset) || other.thumbOffset == thumbOffset)&&(identical(other.direction, direction) || other.direction == direction)&&(identical(other.tilt, tilt) || other.tilt == tilt));
}


@override
int get hashCode => Object.hash(runtimeType,thumbOffset,direction,tilt);

@override
String toString() {
  return 'JoystickReading(thumbOffset: $thumbOffset, direction: $direction, tilt: $tilt)';
}


}

/// @nodoc
abstract mixin class _$JoystickReadingCopyWith<$Res> implements $JoystickReadingCopyWith<$Res> {
  factory _$JoystickReadingCopyWith(_JoystickReading value, $Res Function(_JoystickReading) _then) = __$JoystickReadingCopyWithImpl;
@override @useResult
$Res call({
 ScreenPoint thumbOffset, ScreenPoint direction, double tilt
});


@override $ScreenPointCopyWith<$Res> get thumbOffset;@override $ScreenPointCopyWith<$Res> get direction;

}
/// @nodoc
class __$JoystickReadingCopyWithImpl<$Res>
    implements _$JoystickReadingCopyWith<$Res> {
  __$JoystickReadingCopyWithImpl(this._self, this._then);

  final _JoystickReading _self;
  final $Res Function(_JoystickReading) _then;

/// Create a copy of JoystickReading
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? thumbOffset = null,Object? direction = null,Object? tilt = null,}) {
  return _then(_JoystickReading(
thumbOffset: null == thumbOffset ? _self.thumbOffset : thumbOffset // ignore: cast_nullable_to_non_nullable
as ScreenPoint,direction: null == direction ? _self.direction : direction // ignore: cast_nullable_to_non_nullable
as ScreenPoint,tilt: null == tilt ? _self.tilt : tilt // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

/// Create a copy of JoystickReading
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ScreenPointCopyWith<$Res> get thumbOffset {
  
  return $ScreenPointCopyWith<$Res>(_self.thumbOffset, (value) {
    return _then(_self.copyWith(thumbOffset: value));
  });
}/// Create a copy of JoystickReading
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ScreenPointCopyWith<$Res> get direction {
  
  return $ScreenPointCopyWith<$Res>(_self.direction, (value) {
    return _then(_self.copyWith(direction: value));
  });
}
}

// dart format on
