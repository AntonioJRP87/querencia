// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'walkable_area.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$WalkableArea {

 ScreenRect get screenRect; MapPoint get a; MapPoint get b; MapPoint get c; MapPoint get d;
/// Create a copy of WalkableArea
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WalkableAreaCopyWith<WalkableArea> get copyWith => _$WalkableAreaCopyWithImpl<WalkableArea>(this as WalkableArea, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WalkableArea&&(identical(other.screenRect, screenRect) || other.screenRect == screenRect)&&(identical(other.a, a) || other.a == a)&&(identical(other.b, b) || other.b == b)&&(identical(other.c, c) || other.c == c)&&(identical(other.d, d) || other.d == d));
}


@override
int get hashCode => Object.hash(runtimeType,screenRect,a,b,c,d);

@override
String toString() {
  return 'WalkableArea(screenRect: $screenRect, a: $a, b: $b, c: $c, d: $d)';
}


}

/// @nodoc
abstract mixin class $WalkableAreaCopyWith<$Res>  {
  factory $WalkableAreaCopyWith(WalkableArea value, $Res Function(WalkableArea) _then) = _$WalkableAreaCopyWithImpl;
@useResult
$Res call({
 ScreenRect screenRect, MapPoint a, MapPoint b, MapPoint c, MapPoint d
});


$ScreenRectCopyWith<$Res> get screenRect;$MapPointCopyWith<$Res> get a;$MapPointCopyWith<$Res> get b;$MapPointCopyWith<$Res> get c;$MapPointCopyWith<$Res> get d;

}
/// @nodoc
class _$WalkableAreaCopyWithImpl<$Res>
    implements $WalkableAreaCopyWith<$Res> {
  _$WalkableAreaCopyWithImpl(this._self, this._then);

  final WalkableArea _self;
  final $Res Function(WalkableArea) _then;

/// Create a copy of WalkableArea
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? screenRect = null,Object? a = null,Object? b = null,Object? c = null,Object? d = null,}) {
  return _then(_self.copyWith(
screenRect: null == screenRect ? _self.screenRect : screenRect // ignore: cast_nullable_to_non_nullable
as ScreenRect,a: null == a ? _self.a : a // ignore: cast_nullable_to_non_nullable
as MapPoint,b: null == b ? _self.b : b // ignore: cast_nullable_to_non_nullable
as MapPoint,c: null == c ? _self.c : c // ignore: cast_nullable_to_non_nullable
as MapPoint,d: null == d ? _self.d : d // ignore: cast_nullable_to_non_nullable
as MapPoint,
  ));
}
/// Create a copy of WalkableArea
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ScreenRectCopyWith<$Res> get screenRect {
  
  return $ScreenRectCopyWith<$Res>(_self.screenRect, (value) {
    return _then(_self.copyWith(screenRect: value));
  });
}/// Create a copy of WalkableArea
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MapPointCopyWith<$Res> get a {
  
  return $MapPointCopyWith<$Res>(_self.a, (value) {
    return _then(_self.copyWith(a: value));
  });
}/// Create a copy of WalkableArea
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MapPointCopyWith<$Res> get b {
  
  return $MapPointCopyWith<$Res>(_self.b, (value) {
    return _then(_self.copyWith(b: value));
  });
}/// Create a copy of WalkableArea
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MapPointCopyWith<$Res> get c {
  
  return $MapPointCopyWith<$Res>(_self.c, (value) {
    return _then(_self.copyWith(c: value));
  });
}/// Create a copy of WalkableArea
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MapPointCopyWith<$Res> get d {
  
  return $MapPointCopyWith<$Res>(_self.d, (value) {
    return _then(_self.copyWith(d: value));
  });
}
}


/// Adds pattern-matching-related methods to [WalkableArea].
extension WalkableAreaPatterns on WalkableArea {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WalkableArea value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WalkableArea() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WalkableArea value)  $default,){
final _that = this;
switch (_that) {
case _WalkableArea():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WalkableArea value)?  $default,){
final _that = this;
switch (_that) {
case _WalkableArea() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ScreenRect screenRect,  MapPoint a,  MapPoint b,  MapPoint c,  MapPoint d)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WalkableArea() when $default != null:
return $default(_that.screenRect,_that.a,_that.b,_that.c,_that.d);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ScreenRect screenRect,  MapPoint a,  MapPoint b,  MapPoint c,  MapPoint d)  $default,) {final _that = this;
switch (_that) {
case _WalkableArea():
return $default(_that.screenRect,_that.a,_that.b,_that.c,_that.d);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ScreenRect screenRect,  MapPoint a,  MapPoint b,  MapPoint c,  MapPoint d)?  $default,) {final _that = this;
switch (_that) {
case _WalkableArea() when $default != null:
return $default(_that.screenRect,_that.a,_that.b,_that.c,_that.d);case _:
  return null;

}
}

}

/// @nodoc


class _WalkableArea extends WalkableArea {
  const _WalkableArea({required this.screenRect, required this.a, required this.b, required this.c, required this.d}): super._();
  

@override final  ScreenRect screenRect;
@override final  MapPoint a;
@override final  MapPoint b;
@override final  MapPoint c;
@override final  MapPoint d;

/// Create a copy of WalkableArea
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WalkableAreaCopyWith<_WalkableArea> get copyWith => __$WalkableAreaCopyWithImpl<_WalkableArea>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WalkableArea&&(identical(other.screenRect, screenRect) || other.screenRect == screenRect)&&(identical(other.a, a) || other.a == a)&&(identical(other.b, b) || other.b == b)&&(identical(other.c, c) || other.c == c)&&(identical(other.d, d) || other.d == d));
}


@override
int get hashCode => Object.hash(runtimeType,screenRect,a,b,c,d);

@override
String toString() {
  return 'WalkableArea(screenRect: $screenRect, a: $a, b: $b, c: $c, d: $d)';
}


}

/// @nodoc
abstract mixin class _$WalkableAreaCopyWith<$Res> implements $WalkableAreaCopyWith<$Res> {
  factory _$WalkableAreaCopyWith(_WalkableArea value, $Res Function(_WalkableArea) _then) = __$WalkableAreaCopyWithImpl;
@override @useResult
$Res call({
 ScreenRect screenRect, MapPoint a, MapPoint b, MapPoint c, MapPoint d
});


@override $ScreenRectCopyWith<$Res> get screenRect;@override $MapPointCopyWith<$Res> get a;@override $MapPointCopyWith<$Res> get b;@override $MapPointCopyWith<$Res> get c;@override $MapPointCopyWith<$Res> get d;

}
/// @nodoc
class __$WalkableAreaCopyWithImpl<$Res>
    implements _$WalkableAreaCopyWith<$Res> {
  __$WalkableAreaCopyWithImpl(this._self, this._then);

  final _WalkableArea _self;
  final $Res Function(_WalkableArea) _then;

/// Create a copy of WalkableArea
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? screenRect = null,Object? a = null,Object? b = null,Object? c = null,Object? d = null,}) {
  return _then(_WalkableArea(
screenRect: null == screenRect ? _self.screenRect : screenRect // ignore: cast_nullable_to_non_nullable
as ScreenRect,a: null == a ? _self.a : a // ignore: cast_nullable_to_non_nullable
as MapPoint,b: null == b ? _self.b : b // ignore: cast_nullable_to_non_nullable
as MapPoint,c: null == c ? _self.c : c // ignore: cast_nullable_to_non_nullable
as MapPoint,d: null == d ? _self.d : d // ignore: cast_nullable_to_non_nullable
as MapPoint,
  ));
}

/// Create a copy of WalkableArea
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ScreenRectCopyWith<$Res> get screenRect {
  
  return $ScreenRectCopyWith<$Res>(_self.screenRect, (value) {
    return _then(_self.copyWith(screenRect: value));
  });
}/// Create a copy of WalkableArea
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MapPointCopyWith<$Res> get a {
  
  return $MapPointCopyWith<$Res>(_self.a, (value) {
    return _then(_self.copyWith(a: value));
  });
}/// Create a copy of WalkableArea
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MapPointCopyWith<$Res> get b {
  
  return $MapPointCopyWith<$Res>(_self.b, (value) {
    return _then(_self.copyWith(b: value));
  });
}/// Create a copy of WalkableArea
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MapPointCopyWith<$Res> get c {
  
  return $MapPointCopyWith<$Res>(_self.c, (value) {
    return _then(_self.copyWith(c: value));
  });
}/// Create a copy of WalkableArea
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MapPointCopyWith<$Res> get d {
  
  return $MapPointCopyWith<$Res>(_self.d, (value) {
    return _then(_self.copyWith(d: value));
  });
}
}

// dart format on
