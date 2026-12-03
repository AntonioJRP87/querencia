// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'find_path.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$FindPathParams {

 WorldMap get map; MapPoint get from; MapPoint get tapped; MapPoint? get tappedObjectBase;
/// Create a copy of FindPathParams
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FindPathParamsCopyWith<FindPathParams> get copyWith => _$FindPathParamsCopyWithImpl<FindPathParams>(this as FindPathParams, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FindPathParams&&(identical(other.map, map) || other.map == map)&&(identical(other.from, from) || other.from == from)&&(identical(other.tapped, tapped) || other.tapped == tapped)&&(identical(other.tappedObjectBase, tappedObjectBase) || other.tappedObjectBase == tappedObjectBase));
}


@override
int get hashCode => Object.hash(runtimeType,map,from,tapped,tappedObjectBase);

@override
String toString() {
  return 'FindPathParams(map: $map, from: $from, tapped: $tapped, tappedObjectBase: $tappedObjectBase)';
}


}

/// @nodoc
abstract mixin class $FindPathParamsCopyWith<$Res>  {
  factory $FindPathParamsCopyWith(FindPathParams value, $Res Function(FindPathParams) _then) = _$FindPathParamsCopyWithImpl;
@useResult
$Res call({
 WorldMap map, MapPoint from, MapPoint tapped, MapPoint? tappedObjectBase
});


$WorldMapCopyWith<$Res> get map;$MapPointCopyWith<$Res> get from;$MapPointCopyWith<$Res> get tapped;$MapPointCopyWith<$Res>? get tappedObjectBase;

}
/// @nodoc
class _$FindPathParamsCopyWithImpl<$Res>
    implements $FindPathParamsCopyWith<$Res> {
  _$FindPathParamsCopyWithImpl(this._self, this._then);

  final FindPathParams _self;
  final $Res Function(FindPathParams) _then;

/// Create a copy of FindPathParams
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? map = null,Object? from = null,Object? tapped = null,Object? tappedObjectBase = freezed,}) {
  return _then(_self.copyWith(
map: null == map ? _self.map : map // ignore: cast_nullable_to_non_nullable
as WorldMap,from: null == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as MapPoint,tapped: null == tapped ? _self.tapped : tapped // ignore: cast_nullable_to_non_nullable
as MapPoint,tappedObjectBase: freezed == tappedObjectBase ? _self.tappedObjectBase : tappedObjectBase // ignore: cast_nullable_to_non_nullable
as MapPoint?,
  ));
}
/// Create a copy of FindPathParams
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WorldMapCopyWith<$Res> get map {
  
  return $WorldMapCopyWith<$Res>(_self.map, (value) {
    return _then(_self.copyWith(map: value));
  });
}/// Create a copy of FindPathParams
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MapPointCopyWith<$Res> get from {
  
  return $MapPointCopyWith<$Res>(_self.from, (value) {
    return _then(_self.copyWith(from: value));
  });
}/// Create a copy of FindPathParams
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MapPointCopyWith<$Res> get tapped {
  
  return $MapPointCopyWith<$Res>(_self.tapped, (value) {
    return _then(_self.copyWith(tapped: value));
  });
}/// Create a copy of FindPathParams
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MapPointCopyWith<$Res>? get tappedObjectBase {
    if (_self.tappedObjectBase == null) {
    return null;
  }

  return $MapPointCopyWith<$Res>(_self.tappedObjectBase!, (value) {
    return _then(_self.copyWith(tappedObjectBase: value));
  });
}
}


/// Adds pattern-matching-related methods to [FindPathParams].
extension FindPathParamsPatterns on FindPathParams {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FindPathParams value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FindPathParams() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FindPathParams value)  $default,){
final _that = this;
switch (_that) {
case _FindPathParams():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FindPathParams value)?  $default,){
final _that = this;
switch (_that) {
case _FindPathParams() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( WorldMap map,  MapPoint from,  MapPoint tapped,  MapPoint? tappedObjectBase)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FindPathParams() when $default != null:
return $default(_that.map,_that.from,_that.tapped,_that.tappedObjectBase);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( WorldMap map,  MapPoint from,  MapPoint tapped,  MapPoint? tappedObjectBase)  $default,) {final _that = this;
switch (_that) {
case _FindPathParams():
return $default(_that.map,_that.from,_that.tapped,_that.tappedObjectBase);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( WorldMap map,  MapPoint from,  MapPoint tapped,  MapPoint? tappedObjectBase)?  $default,) {final _that = this;
switch (_that) {
case _FindPathParams() when $default != null:
return $default(_that.map,_that.from,_that.tapped,_that.tappedObjectBase);case _:
  return null;

}
}

}

/// @nodoc


class _FindPathParams implements FindPathParams {
  const _FindPathParams({required this.map, required this.from, required this.tapped, this.tappedObjectBase});
  

@override final  WorldMap map;
@override final  MapPoint from;
@override final  MapPoint tapped;
@override final  MapPoint? tappedObjectBase;

/// Create a copy of FindPathParams
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FindPathParamsCopyWith<_FindPathParams> get copyWith => __$FindPathParamsCopyWithImpl<_FindPathParams>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FindPathParams&&(identical(other.map, map) || other.map == map)&&(identical(other.from, from) || other.from == from)&&(identical(other.tapped, tapped) || other.tapped == tapped)&&(identical(other.tappedObjectBase, tappedObjectBase) || other.tappedObjectBase == tappedObjectBase));
}


@override
int get hashCode => Object.hash(runtimeType,map,from,tapped,tappedObjectBase);

@override
String toString() {
  return 'FindPathParams(map: $map, from: $from, tapped: $tapped, tappedObjectBase: $tappedObjectBase)';
}


}

/// @nodoc
abstract mixin class _$FindPathParamsCopyWith<$Res> implements $FindPathParamsCopyWith<$Res> {
  factory _$FindPathParamsCopyWith(_FindPathParams value, $Res Function(_FindPathParams) _then) = __$FindPathParamsCopyWithImpl;
@override @useResult
$Res call({
 WorldMap map, MapPoint from, MapPoint tapped, MapPoint? tappedObjectBase
});


@override $WorldMapCopyWith<$Res> get map;@override $MapPointCopyWith<$Res> get from;@override $MapPointCopyWith<$Res> get tapped;@override $MapPointCopyWith<$Res>? get tappedObjectBase;

}
/// @nodoc
class __$FindPathParamsCopyWithImpl<$Res>
    implements _$FindPathParamsCopyWith<$Res> {
  __$FindPathParamsCopyWithImpl(this._self, this._then);

  final _FindPathParams _self;
  final $Res Function(_FindPathParams) _then;

/// Create a copy of FindPathParams
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? map = null,Object? from = null,Object? tapped = null,Object? tappedObjectBase = freezed,}) {
  return _then(_FindPathParams(
map: null == map ? _self.map : map // ignore: cast_nullable_to_non_nullable
as WorldMap,from: null == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as MapPoint,tapped: null == tapped ? _self.tapped : tapped // ignore: cast_nullable_to_non_nullable
as MapPoint,tappedObjectBase: freezed == tappedObjectBase ? _self.tappedObjectBase : tappedObjectBase // ignore: cast_nullable_to_non_nullable
as MapPoint?,
  ));
}

/// Create a copy of FindPathParams
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WorldMapCopyWith<$Res> get map {
  
  return $WorldMapCopyWith<$Res>(_self.map, (value) {
    return _then(_self.copyWith(map: value));
  });
}/// Create a copy of FindPathParams
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MapPointCopyWith<$Res> get from {
  
  return $MapPointCopyWith<$Res>(_self.from, (value) {
    return _then(_self.copyWith(from: value));
  });
}/// Create a copy of FindPathParams
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MapPointCopyWith<$Res> get tapped {
  
  return $MapPointCopyWith<$Res>(_self.tapped, (value) {
    return _then(_self.copyWith(tapped: value));
  });
}/// Create a copy of FindPathParams
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MapPointCopyWith<$Res>? get tappedObjectBase {
    if (_self.tappedObjectBase == null) {
    return null;
  }

  return $MapPointCopyWith<$Res>(_self.tappedObjectBase!, (value) {
    return _then(_self.copyWith(tappedObjectBase: value));
  });
}
}

// dart format on
