// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'map_bounds.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MapBounds {

 double get x0; double get y0; double get x1; double get y1;
/// Create a copy of MapBounds
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MapBoundsCopyWith<MapBounds> get copyWith => _$MapBoundsCopyWithImpl<MapBounds>(this as MapBounds, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MapBounds&&(identical(other.x0, x0) || other.x0 == x0)&&(identical(other.y0, y0) || other.y0 == y0)&&(identical(other.x1, x1) || other.x1 == x1)&&(identical(other.y1, y1) || other.y1 == y1));
}


@override
int get hashCode => Object.hash(runtimeType,x0,y0,x1,y1);

@override
String toString() {
  return 'MapBounds(x0: $x0, y0: $y0, x1: $x1, y1: $y1)';
}


}

/// @nodoc
abstract mixin class $MapBoundsCopyWith<$Res>  {
  factory $MapBoundsCopyWith(MapBounds value, $Res Function(MapBounds) _then) = _$MapBoundsCopyWithImpl;
@useResult
$Res call({
 double x0, double y0, double x1, double y1
});




}
/// @nodoc
class _$MapBoundsCopyWithImpl<$Res>
    implements $MapBoundsCopyWith<$Res> {
  _$MapBoundsCopyWithImpl(this._self, this._then);

  final MapBounds _self;
  final $Res Function(MapBounds) _then;

/// Create a copy of MapBounds
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? x0 = null,Object? y0 = null,Object? x1 = null,Object? y1 = null,}) {
  return _then(_self.copyWith(
x0: null == x0 ? _self.x0 : x0 // ignore: cast_nullable_to_non_nullable
as double,y0: null == y0 ? _self.y0 : y0 // ignore: cast_nullable_to_non_nullable
as double,x1: null == x1 ? _self.x1 : x1 // ignore: cast_nullable_to_non_nullable
as double,y1: null == y1 ? _self.y1 : y1 // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [MapBounds].
extension MapBoundsPatterns on MapBounds {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MapBounds value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MapBounds() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MapBounds value)  $default,){
final _that = this;
switch (_that) {
case _MapBounds():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MapBounds value)?  $default,){
final _that = this;
switch (_that) {
case _MapBounds() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( double x0,  double y0,  double x1,  double y1)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MapBounds() when $default != null:
return $default(_that.x0,_that.y0,_that.x1,_that.y1);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( double x0,  double y0,  double x1,  double y1)  $default,) {final _that = this;
switch (_that) {
case _MapBounds():
return $default(_that.x0,_that.y0,_that.x1,_that.y1);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( double x0,  double y0,  double x1,  double y1)?  $default,) {final _that = this;
switch (_that) {
case _MapBounds() when $default != null:
return $default(_that.x0,_that.y0,_that.x1,_that.y1);case _:
  return null;

}
}

}

/// @nodoc


class _MapBounds extends MapBounds {
  const _MapBounds({required this.x0, required this.y0, required this.x1, required this.y1}): super._();
  

@override final  double x0;
@override final  double y0;
@override final  double x1;
@override final  double y1;

/// Create a copy of MapBounds
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MapBoundsCopyWith<_MapBounds> get copyWith => __$MapBoundsCopyWithImpl<_MapBounds>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MapBounds&&(identical(other.x0, x0) || other.x0 == x0)&&(identical(other.y0, y0) || other.y0 == y0)&&(identical(other.x1, x1) || other.x1 == x1)&&(identical(other.y1, y1) || other.y1 == y1));
}


@override
int get hashCode => Object.hash(runtimeType,x0,y0,x1,y1);

@override
String toString() {
  return 'MapBounds(x0: $x0, y0: $y0, x1: $x1, y1: $y1)';
}


}

/// @nodoc
abstract mixin class _$MapBoundsCopyWith<$Res> implements $MapBoundsCopyWith<$Res> {
  factory _$MapBoundsCopyWith(_MapBounds value, $Res Function(_MapBounds) _then) = __$MapBoundsCopyWithImpl;
@override @useResult
$Res call({
 double x0, double y0, double x1, double y1
});




}
/// @nodoc
class __$MapBoundsCopyWithImpl<$Res>
    implements _$MapBoundsCopyWith<$Res> {
  __$MapBoundsCopyWithImpl(this._self, this._then);

  final _MapBounds _self;
  final $Res Function(_MapBounds) _then;

/// Create a copy of MapBounds
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? x0 = null,Object? y0 = null,Object? x1 = null,Object? y1 = null,}) {
  return _then(_MapBounds(
x0: null == x0 ? _self.x0 : x0 // ignore: cast_nullable_to_non_nullable
as double,y0: null == y0 ? _self.y0 : y0 // ignore: cast_nullable_to_non_nullable
as double,x1: null == x1 ? _self.x1 : x1 // ignore: cast_nullable_to_non_nullable
as double,y1: null == y1 ? _self.y1 : y1 // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

// dart format on
