// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'move_on_map.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MoveParams {

 WorldMap get map; MapPoint get from; MapPoint get to;
/// Create a copy of MoveParams
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MoveParamsCopyWith<MoveParams> get copyWith => _$MoveParamsCopyWithImpl<MoveParams>(this as MoveParams, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MoveParams&&(identical(other.map, map) || other.map == map)&&(identical(other.from, from) || other.from == from)&&(identical(other.to, to) || other.to == to));
}


@override
int get hashCode => Object.hash(runtimeType,map,from,to);

@override
String toString() {
  return 'MoveParams(map: $map, from: $from, to: $to)';
}


}

/// @nodoc
abstract mixin class $MoveParamsCopyWith<$Res>  {
  factory $MoveParamsCopyWith(MoveParams value, $Res Function(MoveParams) _then) = _$MoveParamsCopyWithImpl;
@useResult
$Res call({
 WorldMap map, MapPoint from, MapPoint to
});


$WorldMapCopyWith<$Res> get map;$MapPointCopyWith<$Res> get from;$MapPointCopyWith<$Res> get to;

}
/// @nodoc
class _$MoveParamsCopyWithImpl<$Res>
    implements $MoveParamsCopyWith<$Res> {
  _$MoveParamsCopyWithImpl(this._self, this._then);

  final MoveParams _self;
  final $Res Function(MoveParams) _then;

/// Create a copy of MoveParams
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? map = null,Object? from = null,Object? to = null,}) {
  return _then(_self.copyWith(
map: null == map ? _self.map : map // ignore: cast_nullable_to_non_nullable
as WorldMap,from: null == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as MapPoint,to: null == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as MapPoint,
  ));
}
/// Create a copy of MoveParams
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WorldMapCopyWith<$Res> get map {
  
  return $WorldMapCopyWith<$Res>(_self.map, (value) {
    return _then(_self.copyWith(map: value));
  });
}/// Create a copy of MoveParams
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MapPointCopyWith<$Res> get from {
  
  return $MapPointCopyWith<$Res>(_self.from, (value) {
    return _then(_self.copyWith(from: value));
  });
}/// Create a copy of MoveParams
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MapPointCopyWith<$Res> get to {
  
  return $MapPointCopyWith<$Res>(_self.to, (value) {
    return _then(_self.copyWith(to: value));
  });
}
}


/// Adds pattern-matching-related methods to [MoveParams].
extension MoveParamsPatterns on MoveParams {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MoveParams value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MoveParams() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MoveParams value)  $default,){
final _that = this;
switch (_that) {
case _MoveParams():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MoveParams value)?  $default,){
final _that = this;
switch (_that) {
case _MoveParams() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( WorldMap map,  MapPoint from,  MapPoint to)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MoveParams() when $default != null:
return $default(_that.map,_that.from,_that.to);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( WorldMap map,  MapPoint from,  MapPoint to)  $default,) {final _that = this;
switch (_that) {
case _MoveParams():
return $default(_that.map,_that.from,_that.to);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( WorldMap map,  MapPoint from,  MapPoint to)?  $default,) {final _that = this;
switch (_that) {
case _MoveParams() when $default != null:
return $default(_that.map,_that.from,_that.to);case _:
  return null;

}
}

}

/// @nodoc


class _MoveParams implements MoveParams {
  const _MoveParams({required this.map, required this.from, required this.to});
  

@override final  WorldMap map;
@override final  MapPoint from;
@override final  MapPoint to;

/// Create a copy of MoveParams
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MoveParamsCopyWith<_MoveParams> get copyWith => __$MoveParamsCopyWithImpl<_MoveParams>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MoveParams&&(identical(other.map, map) || other.map == map)&&(identical(other.from, from) || other.from == from)&&(identical(other.to, to) || other.to == to));
}


@override
int get hashCode => Object.hash(runtimeType,map,from,to);

@override
String toString() {
  return 'MoveParams(map: $map, from: $from, to: $to)';
}


}

/// @nodoc
abstract mixin class _$MoveParamsCopyWith<$Res> implements $MoveParamsCopyWith<$Res> {
  factory _$MoveParamsCopyWith(_MoveParams value, $Res Function(_MoveParams) _then) = __$MoveParamsCopyWithImpl;
@override @useResult
$Res call({
 WorldMap map, MapPoint from, MapPoint to
});


@override $WorldMapCopyWith<$Res> get map;@override $MapPointCopyWith<$Res> get from;@override $MapPointCopyWith<$Res> get to;

}
/// @nodoc
class __$MoveParamsCopyWithImpl<$Res>
    implements _$MoveParamsCopyWith<$Res> {
  __$MoveParamsCopyWithImpl(this._self, this._then);

  final _MoveParams _self;
  final $Res Function(_MoveParams) _then;

/// Create a copy of MoveParams
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? map = null,Object? from = null,Object? to = null,}) {
  return _then(_MoveParams(
map: null == map ? _self.map : map // ignore: cast_nullable_to_non_nullable
as WorldMap,from: null == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as MapPoint,to: null == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as MapPoint,
  ));
}

/// Create a copy of MoveParams
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WorldMapCopyWith<$Res> get map {
  
  return $WorldMapCopyWith<$Res>(_self.map, (value) {
    return _then(_self.copyWith(map: value));
  });
}/// Create a copy of MoveParams
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MapPointCopyWith<$Res> get from {
  
  return $MapPointCopyWith<$Res>(_self.from, (value) {
    return _then(_self.copyWith(from: value));
  });
}/// Create a copy of MoveParams
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MapPointCopyWith<$Res> get to {
  
  return $MapPointCopyWith<$Res>(_self.to, (value) {
    return _then(_self.copyWith(to: value));
  });
}
}

// dart format on
