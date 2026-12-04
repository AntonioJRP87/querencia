// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'world_map.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$WorldMap {

 String get fileName; int get widthInTiles; int get heightInTiles; MapRules get rules; List<MapObject> get objects; List<CollisionShape> get collisions; MapPoint? get start; WalkableArea? get walkable; ScreenRect? get drawing;
/// Create a copy of WorldMap
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WorldMapCopyWith<WorldMap> get copyWith => _$WorldMapCopyWithImpl<WorldMap>(this as WorldMap, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WorldMap&&(identical(other.fileName, fileName) || other.fileName == fileName)&&(identical(other.widthInTiles, widthInTiles) || other.widthInTiles == widthInTiles)&&(identical(other.heightInTiles, heightInTiles) || other.heightInTiles == heightInTiles)&&(identical(other.rules, rules) || other.rules == rules)&&const DeepCollectionEquality().equals(other.objects, objects)&&const DeepCollectionEquality().equals(other.collisions, collisions)&&(identical(other.start, start) || other.start == start)&&(identical(other.walkable, walkable) || other.walkable == walkable)&&(identical(other.drawing, drawing) || other.drawing == drawing));
}


@override
int get hashCode => Object.hash(runtimeType,fileName,widthInTiles,heightInTiles,rules,const DeepCollectionEquality().hash(objects),const DeepCollectionEquality().hash(collisions),start,walkable,drawing);

@override
String toString() {
  return 'WorldMap(fileName: $fileName, widthInTiles: $widthInTiles, heightInTiles: $heightInTiles, rules: $rules, objects: $objects, collisions: $collisions, start: $start, walkable: $walkable, drawing: $drawing)';
}


}

/// @nodoc
abstract mixin class $WorldMapCopyWith<$Res>  {
  factory $WorldMapCopyWith(WorldMap value, $Res Function(WorldMap) _then) = _$WorldMapCopyWithImpl;
@useResult
$Res call({
 String fileName, int widthInTiles, int heightInTiles, MapRules rules, List<MapObject> objects, List<CollisionShape> collisions, MapPoint? start, WalkableArea? walkable, ScreenRect? drawing
});


$MapRulesCopyWith<$Res> get rules;$MapPointCopyWith<$Res>? get start;$WalkableAreaCopyWith<$Res>? get walkable;$ScreenRectCopyWith<$Res>? get drawing;

}
/// @nodoc
class _$WorldMapCopyWithImpl<$Res>
    implements $WorldMapCopyWith<$Res> {
  _$WorldMapCopyWithImpl(this._self, this._then);

  final WorldMap _self;
  final $Res Function(WorldMap) _then;

/// Create a copy of WorldMap
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? fileName = null,Object? widthInTiles = null,Object? heightInTiles = null,Object? rules = null,Object? objects = null,Object? collisions = null,Object? start = freezed,Object? walkable = freezed,Object? drawing = freezed,}) {
  return _then(_self.copyWith(
fileName: null == fileName ? _self.fileName : fileName // ignore: cast_nullable_to_non_nullable
as String,widthInTiles: null == widthInTiles ? _self.widthInTiles : widthInTiles // ignore: cast_nullable_to_non_nullable
as int,heightInTiles: null == heightInTiles ? _self.heightInTiles : heightInTiles // ignore: cast_nullable_to_non_nullable
as int,rules: null == rules ? _self.rules : rules // ignore: cast_nullable_to_non_nullable
as MapRules,objects: null == objects ? _self.objects : objects // ignore: cast_nullable_to_non_nullable
as List<MapObject>,collisions: null == collisions ? _self.collisions : collisions // ignore: cast_nullable_to_non_nullable
as List<CollisionShape>,start: freezed == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as MapPoint?,walkable: freezed == walkable ? _self.walkable : walkable // ignore: cast_nullable_to_non_nullable
as WalkableArea?,drawing: freezed == drawing ? _self.drawing : drawing // ignore: cast_nullable_to_non_nullable
as ScreenRect?,
  ));
}
/// Create a copy of WorldMap
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MapRulesCopyWith<$Res> get rules {
  
  return $MapRulesCopyWith<$Res>(_self.rules, (value) {
    return _then(_self.copyWith(rules: value));
  });
}/// Create a copy of WorldMap
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MapPointCopyWith<$Res>? get start {
    if (_self.start == null) {
    return null;
  }

  return $MapPointCopyWith<$Res>(_self.start!, (value) {
    return _then(_self.copyWith(start: value));
  });
}/// Create a copy of WorldMap
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WalkableAreaCopyWith<$Res>? get walkable {
    if (_self.walkable == null) {
    return null;
  }

  return $WalkableAreaCopyWith<$Res>(_self.walkable!, (value) {
    return _then(_self.copyWith(walkable: value));
  });
}/// Create a copy of WorldMap
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ScreenRectCopyWith<$Res>? get drawing {
    if (_self.drawing == null) {
    return null;
  }

  return $ScreenRectCopyWith<$Res>(_self.drawing!, (value) {
    return _then(_self.copyWith(drawing: value));
  });
}
}


/// Adds pattern-matching-related methods to [WorldMap].
extension WorldMapPatterns on WorldMap {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WorldMap value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WorldMap() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WorldMap value)  $default,){
final _that = this;
switch (_that) {
case _WorldMap():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WorldMap value)?  $default,){
final _that = this;
switch (_that) {
case _WorldMap() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String fileName,  int widthInTiles,  int heightInTiles,  MapRules rules,  List<MapObject> objects,  List<CollisionShape> collisions,  MapPoint? start,  WalkableArea? walkable,  ScreenRect? drawing)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WorldMap() when $default != null:
return $default(_that.fileName,_that.widthInTiles,_that.heightInTiles,_that.rules,_that.objects,_that.collisions,_that.start,_that.walkable,_that.drawing);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String fileName,  int widthInTiles,  int heightInTiles,  MapRules rules,  List<MapObject> objects,  List<CollisionShape> collisions,  MapPoint? start,  WalkableArea? walkable,  ScreenRect? drawing)  $default,) {final _that = this;
switch (_that) {
case _WorldMap():
return $default(_that.fileName,_that.widthInTiles,_that.heightInTiles,_that.rules,_that.objects,_that.collisions,_that.start,_that.walkable,_that.drawing);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String fileName,  int widthInTiles,  int heightInTiles,  MapRules rules,  List<MapObject> objects,  List<CollisionShape> collisions,  MapPoint? start,  WalkableArea? walkable,  ScreenRect? drawing)?  $default,) {final _that = this;
switch (_that) {
case _WorldMap() when $default != null:
return $default(_that.fileName,_that.widthInTiles,_that.heightInTiles,_that.rules,_that.objects,_that.collisions,_that.start,_that.walkable,_that.drawing);case _:
  return null;

}
}

}

/// @nodoc


class _WorldMap extends WorldMap {
  const _WorldMap({required this.fileName, required this.widthInTiles, required this.heightInTiles, required this.rules, required final  List<MapObject> objects, required final  List<CollisionShape> collisions, this.start, this.walkable, this.drawing}): _objects = objects,_collisions = collisions,super._();
  

@override final  String fileName;
@override final  int widthInTiles;
@override final  int heightInTiles;
@override final  MapRules rules;
 final  List<MapObject> _objects;
@override List<MapObject> get objects {
  if (_objects is EqualUnmodifiableListView) return _objects;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_objects);
}

 final  List<CollisionShape> _collisions;
@override List<CollisionShape> get collisions {
  if (_collisions is EqualUnmodifiableListView) return _collisions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_collisions);
}

@override final  MapPoint? start;
@override final  WalkableArea? walkable;
@override final  ScreenRect? drawing;

/// Create a copy of WorldMap
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WorldMapCopyWith<_WorldMap> get copyWith => __$WorldMapCopyWithImpl<_WorldMap>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WorldMap&&(identical(other.fileName, fileName) || other.fileName == fileName)&&(identical(other.widthInTiles, widthInTiles) || other.widthInTiles == widthInTiles)&&(identical(other.heightInTiles, heightInTiles) || other.heightInTiles == heightInTiles)&&(identical(other.rules, rules) || other.rules == rules)&&const DeepCollectionEquality().equals(other._objects, _objects)&&const DeepCollectionEquality().equals(other._collisions, _collisions)&&(identical(other.start, start) || other.start == start)&&(identical(other.walkable, walkable) || other.walkable == walkable)&&(identical(other.drawing, drawing) || other.drawing == drawing));
}


@override
int get hashCode => Object.hash(runtimeType,fileName,widthInTiles,heightInTiles,rules,const DeepCollectionEquality().hash(_objects),const DeepCollectionEquality().hash(_collisions),start,walkable,drawing);

@override
String toString() {
  return 'WorldMap(fileName: $fileName, widthInTiles: $widthInTiles, heightInTiles: $heightInTiles, rules: $rules, objects: $objects, collisions: $collisions, start: $start, walkable: $walkable, drawing: $drawing)';
}


}

/// @nodoc
abstract mixin class _$WorldMapCopyWith<$Res> implements $WorldMapCopyWith<$Res> {
  factory _$WorldMapCopyWith(_WorldMap value, $Res Function(_WorldMap) _then) = __$WorldMapCopyWithImpl;
@override @useResult
$Res call({
 String fileName, int widthInTiles, int heightInTiles, MapRules rules, List<MapObject> objects, List<CollisionShape> collisions, MapPoint? start, WalkableArea? walkable, ScreenRect? drawing
});


@override $MapRulesCopyWith<$Res> get rules;@override $MapPointCopyWith<$Res>? get start;@override $WalkableAreaCopyWith<$Res>? get walkable;@override $ScreenRectCopyWith<$Res>? get drawing;

}
/// @nodoc
class __$WorldMapCopyWithImpl<$Res>
    implements _$WorldMapCopyWith<$Res> {
  __$WorldMapCopyWithImpl(this._self, this._then);

  final _WorldMap _self;
  final $Res Function(_WorldMap) _then;

/// Create a copy of WorldMap
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? fileName = null,Object? widthInTiles = null,Object? heightInTiles = null,Object? rules = null,Object? objects = null,Object? collisions = null,Object? start = freezed,Object? walkable = freezed,Object? drawing = freezed,}) {
  return _then(_WorldMap(
fileName: null == fileName ? _self.fileName : fileName // ignore: cast_nullable_to_non_nullable
as String,widthInTiles: null == widthInTiles ? _self.widthInTiles : widthInTiles // ignore: cast_nullable_to_non_nullable
as int,heightInTiles: null == heightInTiles ? _self.heightInTiles : heightInTiles // ignore: cast_nullable_to_non_nullable
as int,rules: null == rules ? _self.rules : rules // ignore: cast_nullable_to_non_nullable
as MapRules,objects: null == objects ? _self._objects : objects // ignore: cast_nullable_to_non_nullable
as List<MapObject>,collisions: null == collisions ? _self._collisions : collisions // ignore: cast_nullable_to_non_nullable
as List<CollisionShape>,start: freezed == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as MapPoint?,walkable: freezed == walkable ? _self.walkable : walkable // ignore: cast_nullable_to_non_nullable
as WalkableArea?,drawing: freezed == drawing ? _self.drawing : drawing // ignore: cast_nullable_to_non_nullable
as ScreenRect?,
  ));
}

/// Create a copy of WorldMap
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MapRulesCopyWith<$Res> get rules {
  
  return $MapRulesCopyWith<$Res>(_self.rules, (value) {
    return _then(_self.copyWith(rules: value));
  });
}/// Create a copy of WorldMap
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MapPointCopyWith<$Res>? get start {
    if (_self.start == null) {
    return null;
  }

  return $MapPointCopyWith<$Res>(_self.start!, (value) {
    return _then(_self.copyWith(start: value));
  });
}/// Create a copy of WorldMap
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WalkableAreaCopyWith<$Res>? get walkable {
    if (_self.walkable == null) {
    return null;
  }

  return $WalkableAreaCopyWith<$Res>(_self.walkable!, (value) {
    return _then(_self.copyWith(walkable: value));
  });
}/// Create a copy of WorldMap
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ScreenRectCopyWith<$Res>? get drawing {
    if (_self.drawing == null) {
    return null;
  }

  return $ScreenRectCopyWith<$Res>(_self.drawing!, (value) {
    return _then(_self.copyWith(drawing: value));
  });
}
}

// dart format on
