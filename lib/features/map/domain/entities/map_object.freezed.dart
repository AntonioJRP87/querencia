// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'map_object.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MapObject {

 int get id; String get name; MapPoint get base; int get order; int? get graphicId; CollisionShape? get footprint;
/// Create a copy of MapObject
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MapObjectCopyWith<MapObject> get copyWith => _$MapObjectCopyWithImpl<MapObject>(this as MapObject, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MapObject&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.base, base) || other.base == base)&&(identical(other.order, order) || other.order == order)&&(identical(other.graphicId, graphicId) || other.graphicId == graphicId)&&(identical(other.footprint, footprint) || other.footprint == footprint));
}


@override
int get hashCode => Object.hash(runtimeType,id,name,base,order,graphicId,footprint);

@override
String toString() {
  return 'MapObject(id: $id, name: $name, base: $base, order: $order, graphicId: $graphicId, footprint: $footprint)';
}


}

/// @nodoc
abstract mixin class $MapObjectCopyWith<$Res>  {
  factory $MapObjectCopyWith(MapObject value, $Res Function(MapObject) _then) = _$MapObjectCopyWithImpl;
@useResult
$Res call({
 int id, String name, MapPoint base, int order, int? graphicId, CollisionShape? footprint
});


$MapPointCopyWith<$Res> get base;$CollisionShapeCopyWith<$Res>? get footprint;

}
/// @nodoc
class _$MapObjectCopyWithImpl<$Res>
    implements $MapObjectCopyWith<$Res> {
  _$MapObjectCopyWithImpl(this._self, this._then);

  final MapObject _self;
  final $Res Function(MapObject) _then;

/// Create a copy of MapObject
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? base = null,Object? order = null,Object? graphicId = freezed,Object? footprint = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,base: null == base ? _self.base : base // ignore: cast_nullable_to_non_nullable
as MapPoint,order: null == order ? _self.order : order // ignore: cast_nullable_to_non_nullable
as int,graphicId: freezed == graphicId ? _self.graphicId : graphicId // ignore: cast_nullable_to_non_nullable
as int?,footprint: freezed == footprint ? _self.footprint : footprint // ignore: cast_nullable_to_non_nullable
as CollisionShape?,
  ));
}
/// Create a copy of MapObject
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MapPointCopyWith<$Res> get base {
  
  return $MapPointCopyWith<$Res>(_self.base, (value) {
    return _then(_self.copyWith(base: value));
  });
}/// Create a copy of MapObject
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CollisionShapeCopyWith<$Res>? get footprint {
    if (_self.footprint == null) {
    return null;
  }

  return $CollisionShapeCopyWith<$Res>(_self.footprint!, (value) {
    return _then(_self.copyWith(footprint: value));
  });
}
}


/// Adds pattern-matching-related methods to [MapObject].
extension MapObjectPatterns on MapObject {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MapObject value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MapObject() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MapObject value)  $default,){
final _that = this;
switch (_that) {
case _MapObject():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MapObject value)?  $default,){
final _that = this;
switch (_that) {
case _MapObject() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String name,  MapPoint base,  int order,  int? graphicId,  CollisionShape? footprint)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MapObject() when $default != null:
return $default(_that.id,_that.name,_that.base,_that.order,_that.graphicId,_that.footprint);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String name,  MapPoint base,  int order,  int? graphicId,  CollisionShape? footprint)  $default,) {final _that = this;
switch (_that) {
case _MapObject():
return $default(_that.id,_that.name,_that.base,_that.order,_that.graphicId,_that.footprint);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String name,  MapPoint base,  int order,  int? graphicId,  CollisionShape? footprint)?  $default,) {final _that = this;
switch (_that) {
case _MapObject() when $default != null:
return $default(_that.id,_that.name,_that.base,_that.order,_that.graphicId,_that.footprint);case _:
  return null;

}
}

}

/// @nodoc


class _MapObject implements MapObject {
  const _MapObject({required this.id, required this.name, required this.base, required this.order, this.graphicId, this.footprint});
  

@override final  int id;
@override final  String name;
@override final  MapPoint base;
@override final  int order;
@override final  int? graphicId;
@override final  CollisionShape? footprint;

/// Create a copy of MapObject
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MapObjectCopyWith<_MapObject> get copyWith => __$MapObjectCopyWithImpl<_MapObject>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MapObject&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.base, base) || other.base == base)&&(identical(other.order, order) || other.order == order)&&(identical(other.graphicId, graphicId) || other.graphicId == graphicId)&&(identical(other.footprint, footprint) || other.footprint == footprint));
}


@override
int get hashCode => Object.hash(runtimeType,id,name,base,order,graphicId,footprint);

@override
String toString() {
  return 'MapObject(id: $id, name: $name, base: $base, order: $order, graphicId: $graphicId, footprint: $footprint)';
}


}

/// @nodoc
abstract mixin class _$MapObjectCopyWith<$Res> implements $MapObjectCopyWith<$Res> {
  factory _$MapObjectCopyWith(_MapObject value, $Res Function(_MapObject) _then) = __$MapObjectCopyWithImpl;
@override @useResult
$Res call({
 int id, String name, MapPoint base, int order, int? graphicId, CollisionShape? footprint
});


@override $MapPointCopyWith<$Res> get base;@override $CollisionShapeCopyWith<$Res>? get footprint;

}
/// @nodoc
class __$MapObjectCopyWithImpl<$Res>
    implements _$MapObjectCopyWith<$Res> {
  __$MapObjectCopyWithImpl(this._self, this._then);

  final _MapObject _self;
  final $Res Function(_MapObject) _then;

/// Create a copy of MapObject
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? base = null,Object? order = null,Object? graphicId = freezed,Object? footprint = freezed,}) {
  return _then(_MapObject(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,base: null == base ? _self.base : base // ignore: cast_nullable_to_non_nullable
as MapPoint,order: null == order ? _self.order : order // ignore: cast_nullable_to_non_nullable
as int,graphicId: freezed == graphicId ? _self.graphicId : graphicId // ignore: cast_nullable_to_non_nullable
as int?,footprint: freezed == footprint ? _self.footprint : footprint // ignore: cast_nullable_to_non_nullable
as CollisionShape?,
  ));
}

/// Create a copy of MapObject
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MapPointCopyWith<$Res> get base {
  
  return $MapPointCopyWith<$Res>(_self.base, (value) {
    return _then(_self.copyWith(base: value));
  });
}/// Create a copy of MapObject
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CollisionShapeCopyWith<$Res>? get footprint {
    if (_self.footprint == null) {
    return null;
  }

  return $CollisionShapeCopyWith<$Res>(_self.footprint!, (value) {
    return _then(_self.copyWith(footprint: value));
  });
}
}

// dart format on
