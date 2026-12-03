// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'map_layer_info.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MapLayerInfo {

 String get name; MapLayerKind get kind;
/// Create a copy of MapLayerInfo
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MapLayerInfoCopyWith<MapLayerInfo> get copyWith => _$MapLayerInfoCopyWithImpl<MapLayerInfo>(this as MapLayerInfo, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MapLayerInfo&&(identical(other.name, name) || other.name == name)&&(identical(other.kind, kind) || other.kind == kind));
}


@override
int get hashCode => Object.hash(runtimeType,name,kind);

@override
String toString() {
  return 'MapLayerInfo(name: $name, kind: $kind)';
}


}

/// @nodoc
abstract mixin class $MapLayerInfoCopyWith<$Res>  {
  factory $MapLayerInfoCopyWith(MapLayerInfo value, $Res Function(MapLayerInfo) _then) = _$MapLayerInfoCopyWithImpl;
@useResult
$Res call({
 String name, MapLayerKind kind
});




}
/// @nodoc
class _$MapLayerInfoCopyWithImpl<$Res>
    implements $MapLayerInfoCopyWith<$Res> {
  _$MapLayerInfoCopyWithImpl(this._self, this._then);

  final MapLayerInfo _self;
  final $Res Function(MapLayerInfo) _then;

/// Create a copy of MapLayerInfo
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? kind = null,}) {
  return _then(_self.copyWith(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as MapLayerKind,
  ));
}

}


/// Adds pattern-matching-related methods to [MapLayerInfo].
extension MapLayerInfoPatterns on MapLayerInfo {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MapLayerInfo value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MapLayerInfo() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MapLayerInfo value)  $default,){
final _that = this;
switch (_that) {
case _MapLayerInfo():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MapLayerInfo value)?  $default,){
final _that = this;
switch (_that) {
case _MapLayerInfo() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  MapLayerKind kind)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MapLayerInfo() when $default != null:
return $default(_that.name,_that.kind);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  MapLayerKind kind)  $default,) {final _that = this;
switch (_that) {
case _MapLayerInfo():
return $default(_that.name,_that.kind);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  MapLayerKind kind)?  $default,) {final _that = this;
switch (_that) {
case _MapLayerInfo() when $default != null:
return $default(_that.name,_that.kind);case _:
  return null;

}
}

}

/// @nodoc


class _MapLayerInfo implements MapLayerInfo {
  const _MapLayerInfo({required this.name, required this.kind});
  

@override final  String name;
@override final  MapLayerKind kind;

/// Create a copy of MapLayerInfo
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MapLayerInfoCopyWith<_MapLayerInfo> get copyWith => __$MapLayerInfoCopyWithImpl<_MapLayerInfo>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MapLayerInfo&&(identical(other.name, name) || other.name == name)&&(identical(other.kind, kind) || other.kind == kind));
}


@override
int get hashCode => Object.hash(runtimeType,name,kind);

@override
String toString() {
  return 'MapLayerInfo(name: $name, kind: $kind)';
}


}

/// @nodoc
abstract mixin class _$MapLayerInfoCopyWith<$Res> implements $MapLayerInfoCopyWith<$Res> {
  factory _$MapLayerInfoCopyWith(_MapLayerInfo value, $Res Function(_MapLayerInfo) _then) = __$MapLayerInfoCopyWithImpl;
@override @useResult
$Res call({
 String name, MapLayerKind kind
});




}
/// @nodoc
class __$MapLayerInfoCopyWithImpl<$Res>
    implements _$MapLayerInfoCopyWith<$Res> {
  __$MapLayerInfoCopyWithImpl(this._self, this._then);

  final _MapLayerInfo _self;
  final $Res Function(_MapLayerInfo) _then;

/// Create a copy of MapLayerInfo
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? kind = null,}) {
  return _then(_MapLayerInfo(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as MapLayerKind,
  ));
}


}

// dart format on
