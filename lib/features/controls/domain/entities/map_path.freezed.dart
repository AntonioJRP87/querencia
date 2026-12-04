// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'map_path.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MapPath {

/// The points to walk to, the last being the [destination]; empty if the
/// object is already there.
 List<MapPoint> get waypoints;/// Where the path ends: not always the place that was touched, but the
/// free place that the object can reach and is nearest to it.
 MapPoint get destination;
/// Create a copy of MapPath
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MapPathCopyWith<MapPath> get copyWith => _$MapPathCopyWithImpl<MapPath>(this as MapPath, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MapPath&&const DeepCollectionEquality().equals(other.waypoints, waypoints)&&(identical(other.destination, destination) || other.destination == destination));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(waypoints),destination);

@override
String toString() {
  return 'MapPath(waypoints: $waypoints, destination: $destination)';
}


}

/// @nodoc
abstract mixin class $MapPathCopyWith<$Res>  {
  factory $MapPathCopyWith(MapPath value, $Res Function(MapPath) _then) = _$MapPathCopyWithImpl;
@useResult
$Res call({
 List<MapPoint> waypoints, MapPoint destination
});


$MapPointCopyWith<$Res> get destination;

}
/// @nodoc
class _$MapPathCopyWithImpl<$Res>
    implements $MapPathCopyWith<$Res> {
  _$MapPathCopyWithImpl(this._self, this._then);

  final MapPath _self;
  final $Res Function(MapPath) _then;

/// Create a copy of MapPath
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? waypoints = null,Object? destination = null,}) {
  return _then(_self.copyWith(
waypoints: null == waypoints ? _self.waypoints : waypoints // ignore: cast_nullable_to_non_nullable
as List<MapPoint>,destination: null == destination ? _self.destination : destination // ignore: cast_nullable_to_non_nullable
as MapPoint,
  ));
}
/// Create a copy of MapPath
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MapPointCopyWith<$Res> get destination {
  
  return $MapPointCopyWith<$Res>(_self.destination, (value) {
    return _then(_self.copyWith(destination: value));
  });
}
}


/// Adds pattern-matching-related methods to [MapPath].
extension MapPathPatterns on MapPath {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MapPath value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MapPath() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MapPath value)  $default,){
final _that = this;
switch (_that) {
case _MapPath():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MapPath value)?  $default,){
final _that = this;
switch (_that) {
case _MapPath() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<MapPoint> waypoints,  MapPoint destination)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MapPath() when $default != null:
return $default(_that.waypoints,_that.destination);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<MapPoint> waypoints,  MapPoint destination)  $default,) {final _that = this;
switch (_that) {
case _MapPath():
return $default(_that.waypoints,_that.destination);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<MapPoint> waypoints,  MapPoint destination)?  $default,) {final _that = this;
switch (_that) {
case _MapPath() when $default != null:
return $default(_that.waypoints,_that.destination);case _:
  return null;

}
}

}

/// @nodoc


class _MapPath implements MapPath {
  const _MapPath({required final  List<MapPoint> waypoints, required this.destination}): _waypoints = waypoints;
  

/// The points to walk to, the last being the [destination]; empty if the
/// object is already there.
 final  List<MapPoint> _waypoints;
/// The points to walk to, the last being the [destination]; empty if the
/// object is already there.
@override List<MapPoint> get waypoints {
  if (_waypoints is EqualUnmodifiableListView) return _waypoints;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_waypoints);
}

/// Where the path ends: not always the place that was touched, but the
/// free place that the object can reach and is nearest to it.
@override final  MapPoint destination;

/// Create a copy of MapPath
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MapPathCopyWith<_MapPath> get copyWith => __$MapPathCopyWithImpl<_MapPath>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MapPath&&const DeepCollectionEquality().equals(other._waypoints, _waypoints)&&(identical(other.destination, destination) || other.destination == destination));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_waypoints),destination);

@override
String toString() {
  return 'MapPath(waypoints: $waypoints, destination: $destination)';
}


}

/// @nodoc
abstract mixin class _$MapPathCopyWith<$Res> implements $MapPathCopyWith<$Res> {
  factory _$MapPathCopyWith(_MapPath value, $Res Function(_MapPath) _then) = __$MapPathCopyWithImpl;
@override @useResult
$Res call({
 List<MapPoint> waypoints, MapPoint destination
});


@override $MapPointCopyWith<$Res> get destination;

}
/// @nodoc
class __$MapPathCopyWithImpl<$Res>
    implements _$MapPathCopyWith<$Res> {
  __$MapPathCopyWithImpl(this._self, this._then);

  final _MapPath _self;
  final $Res Function(_MapPath) _then;

/// Create a copy of MapPath
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? waypoints = null,Object? destination = null,}) {
  return _then(_MapPath(
waypoints: null == waypoints ? _self._waypoints : waypoints // ignore: cast_nullable_to_non_nullable
as List<MapPoint>,destination: null == destination ? _self.destination : destination // ignore: cast_nullable_to_non_nullable
as MapPoint,
  ));
}

/// Create a copy of MapPath
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MapPointCopyWith<$Res> get destination {
  
  return $MapPointCopyWith<$Res>(_self.destination, (value) {
    return _then(_self.copyWith(destination: value));
  });
}
}

// dart format on
