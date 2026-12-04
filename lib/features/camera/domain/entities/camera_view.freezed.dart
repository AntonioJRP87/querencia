// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'camera_view.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CameraView {

 ScreenPoint get center; double get width; double get height;
/// Create a copy of CameraView
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CameraViewCopyWith<CameraView> get copyWith => _$CameraViewCopyWithImpl<CameraView>(this as CameraView, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CameraView&&(identical(other.center, center) || other.center == center)&&(identical(other.width, width) || other.width == width)&&(identical(other.height, height) || other.height == height));
}


@override
int get hashCode => Object.hash(runtimeType,center,width,height);

@override
String toString() {
  return 'CameraView(center: $center, width: $width, height: $height)';
}


}

/// @nodoc
abstract mixin class $CameraViewCopyWith<$Res>  {
  factory $CameraViewCopyWith(CameraView value, $Res Function(CameraView) _then) = _$CameraViewCopyWithImpl;
@useResult
$Res call({
 ScreenPoint center, double width, double height
});


$ScreenPointCopyWith<$Res> get center;

}
/// @nodoc
class _$CameraViewCopyWithImpl<$Res>
    implements $CameraViewCopyWith<$Res> {
  _$CameraViewCopyWithImpl(this._self, this._then);

  final CameraView _self;
  final $Res Function(CameraView) _then;

/// Create a copy of CameraView
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? center = null,Object? width = null,Object? height = null,}) {
  return _then(_self.copyWith(
center: null == center ? _self.center : center // ignore: cast_nullable_to_non_nullable
as ScreenPoint,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as double,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as double,
  ));
}
/// Create a copy of CameraView
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ScreenPointCopyWith<$Res> get center {
  
  return $ScreenPointCopyWith<$Res>(_self.center, (value) {
    return _then(_self.copyWith(center: value));
  });
}
}


/// Adds pattern-matching-related methods to [CameraView].
extension CameraViewPatterns on CameraView {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CameraView value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CameraView() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CameraView value)  $default,){
final _that = this;
switch (_that) {
case _CameraView():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CameraView value)?  $default,){
final _that = this;
switch (_that) {
case _CameraView() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ScreenPoint center,  double width,  double height)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CameraView() when $default != null:
return $default(_that.center,_that.width,_that.height);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ScreenPoint center,  double width,  double height)  $default,) {final _that = this;
switch (_that) {
case _CameraView():
return $default(_that.center,_that.width,_that.height);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ScreenPoint center,  double width,  double height)?  $default,) {final _that = this;
switch (_that) {
case _CameraView() when $default != null:
return $default(_that.center,_that.width,_that.height);case _:
  return null;

}
}

}

/// @nodoc


class _CameraView extends CameraView {
  const _CameraView({required this.center, required this.width, required this.height}): super._();
  

@override final  ScreenPoint center;
@override final  double width;
@override final  double height;

/// Create a copy of CameraView
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CameraViewCopyWith<_CameraView> get copyWith => __$CameraViewCopyWithImpl<_CameraView>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CameraView&&(identical(other.center, center) || other.center == center)&&(identical(other.width, width) || other.width == width)&&(identical(other.height, height) || other.height == height));
}


@override
int get hashCode => Object.hash(runtimeType,center,width,height);

@override
String toString() {
  return 'CameraView(center: $center, width: $width, height: $height)';
}


}

/// @nodoc
abstract mixin class _$CameraViewCopyWith<$Res> implements $CameraViewCopyWith<$Res> {
  factory _$CameraViewCopyWith(_CameraView value, $Res Function(_CameraView) _then) = __$CameraViewCopyWithImpl;
@override @useResult
$Res call({
 ScreenPoint center, double width, double height
});


@override $ScreenPointCopyWith<$Res> get center;

}
/// @nodoc
class __$CameraViewCopyWithImpl<$Res>
    implements _$CameraViewCopyWith<$Res> {
  __$CameraViewCopyWithImpl(this._self, this._then);

  final _CameraView _self;
  final $Res Function(_CameraView) _then;

/// Create a copy of CameraView
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? center = null,Object? width = null,Object? height = null,}) {
  return _then(_CameraView(
center: null == center ? _self.center : center // ignore: cast_nullable_to_non_nullable
as ScreenPoint,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as double,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

/// Create a copy of CameraView
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ScreenPointCopyWith<$Res> get center {
  
  return $ScreenPointCopyWith<$Res>(_self.center, (value) {
    return _then(_self.copyWith(center: value));
  });
}
}

// dart format on
