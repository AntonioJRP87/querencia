// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'camera_bounds.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CameraBounds {

 ScreenRect get rect;
/// Create a copy of CameraBounds
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CameraBoundsCopyWith<CameraBounds> get copyWith => _$CameraBoundsCopyWithImpl<CameraBounds>(this as CameraBounds, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CameraBounds&&(identical(other.rect, rect) || other.rect == rect));
}


@override
int get hashCode => Object.hash(runtimeType,rect);

@override
String toString() {
  return 'CameraBounds(rect: $rect)';
}


}

/// @nodoc
abstract mixin class $CameraBoundsCopyWith<$Res>  {
  factory $CameraBoundsCopyWith(CameraBounds value, $Res Function(CameraBounds) _then) = _$CameraBoundsCopyWithImpl;
@useResult
$Res call({
 ScreenRect rect
});


$ScreenRectCopyWith<$Res> get rect;

}
/// @nodoc
class _$CameraBoundsCopyWithImpl<$Res>
    implements $CameraBoundsCopyWith<$Res> {
  _$CameraBoundsCopyWithImpl(this._self, this._then);

  final CameraBounds _self;
  final $Res Function(CameraBounds) _then;

/// Create a copy of CameraBounds
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? rect = null,}) {
  return _then(_self.copyWith(
rect: null == rect ? _self.rect : rect // ignore: cast_nullable_to_non_nullable
as ScreenRect,
  ));
}
/// Create a copy of CameraBounds
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ScreenRectCopyWith<$Res> get rect {
  
  return $ScreenRectCopyWith<$Res>(_self.rect, (value) {
    return _then(_self.copyWith(rect: value));
  });
}
}


/// Adds pattern-matching-related methods to [CameraBounds].
extension CameraBoundsPatterns on CameraBounds {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CameraBounds value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CameraBounds() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CameraBounds value)  $default,){
final _that = this;
switch (_that) {
case _CameraBounds():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CameraBounds value)?  $default,){
final _that = this;
switch (_that) {
case _CameraBounds() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ScreenRect rect)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CameraBounds() when $default != null:
return $default(_that.rect);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ScreenRect rect)  $default,) {final _that = this;
switch (_that) {
case _CameraBounds():
return $default(_that.rect);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ScreenRect rect)?  $default,) {final _that = this;
switch (_that) {
case _CameraBounds() when $default != null:
return $default(_that.rect);case _:
  return null;

}
}

}

/// @nodoc


class _CameraBounds extends CameraBounds {
  const _CameraBounds(this.rect): super._();
  

@override final  ScreenRect rect;

/// Create a copy of CameraBounds
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CameraBoundsCopyWith<_CameraBounds> get copyWith => __$CameraBoundsCopyWithImpl<_CameraBounds>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CameraBounds&&(identical(other.rect, rect) || other.rect == rect));
}


@override
int get hashCode => Object.hash(runtimeType,rect);

@override
String toString() {
  return 'CameraBounds(rect: $rect)';
}


}

/// @nodoc
abstract mixin class _$CameraBoundsCopyWith<$Res> implements $CameraBoundsCopyWith<$Res> {
  factory _$CameraBoundsCopyWith(_CameraBounds value, $Res Function(_CameraBounds) _then) = __$CameraBoundsCopyWithImpl;
@override @useResult
$Res call({
 ScreenRect rect
});


@override $ScreenRectCopyWith<$Res> get rect;

}
/// @nodoc
class __$CameraBoundsCopyWithImpl<$Res>
    implements _$CameraBoundsCopyWith<$Res> {
  __$CameraBoundsCopyWithImpl(this._self, this._then);

  final _CameraBounds _self;
  final $Res Function(_CameraBounds) _then;

/// Create a copy of CameraBounds
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? rect = null,}) {
  return _then(_CameraBounds(
null == rect ? _self.rect : rect // ignore: cast_nullable_to_non_nullable
as ScreenRect,
  ));
}

/// Create a copy of CameraBounds
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ScreenRectCopyWith<$Res> get rect {
  
  return $ScreenRectCopyWith<$Res>(_self.rect, (value) {
    return _then(_self.copyWith(rect: value));
  });
}
}

// dart format on
