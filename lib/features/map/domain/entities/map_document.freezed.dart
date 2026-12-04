// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'map_document.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MapDocument {

 String get fileName; MapOrientation get orientation; int get tileWidth; int get tileHeight; int get widthInTiles; int get heightInTiles; List<MapLayerInfo> get layers; List<MapObject> get objects; List<CollisionShape> get collisions; List<String> get missingImages; MapPoint? get start; MapStaggerAxis? get staggerAxis; ScreenRect? get walkableRect; List<String> get badAlignments;
/// Create a copy of MapDocument
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MapDocumentCopyWith<MapDocument> get copyWith => _$MapDocumentCopyWithImpl<MapDocument>(this as MapDocument, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MapDocument&&(identical(other.fileName, fileName) || other.fileName == fileName)&&(identical(other.orientation, orientation) || other.orientation == orientation)&&(identical(other.tileWidth, tileWidth) || other.tileWidth == tileWidth)&&(identical(other.tileHeight, tileHeight) || other.tileHeight == tileHeight)&&(identical(other.widthInTiles, widthInTiles) || other.widthInTiles == widthInTiles)&&(identical(other.heightInTiles, heightInTiles) || other.heightInTiles == heightInTiles)&&const DeepCollectionEquality().equals(other.layers, layers)&&const DeepCollectionEquality().equals(other.objects, objects)&&const DeepCollectionEquality().equals(other.collisions, collisions)&&const DeepCollectionEquality().equals(other.missingImages, missingImages)&&(identical(other.start, start) || other.start == start)&&(identical(other.staggerAxis, staggerAxis) || other.staggerAxis == staggerAxis)&&(identical(other.walkableRect, walkableRect) || other.walkableRect == walkableRect)&&const DeepCollectionEquality().equals(other.badAlignments, badAlignments));
}


@override
int get hashCode => Object.hash(runtimeType,fileName,orientation,tileWidth,tileHeight,widthInTiles,heightInTiles,const DeepCollectionEquality().hash(layers),const DeepCollectionEquality().hash(objects),const DeepCollectionEquality().hash(collisions),const DeepCollectionEquality().hash(missingImages),start,staggerAxis,walkableRect,const DeepCollectionEquality().hash(badAlignments));

@override
String toString() {
  return 'MapDocument(fileName: $fileName, orientation: $orientation, tileWidth: $tileWidth, tileHeight: $tileHeight, widthInTiles: $widthInTiles, heightInTiles: $heightInTiles, layers: $layers, objects: $objects, collisions: $collisions, missingImages: $missingImages, start: $start, staggerAxis: $staggerAxis, walkableRect: $walkableRect, badAlignments: $badAlignments)';
}


}

/// @nodoc
abstract mixin class $MapDocumentCopyWith<$Res>  {
  factory $MapDocumentCopyWith(MapDocument value, $Res Function(MapDocument) _then) = _$MapDocumentCopyWithImpl;
@useResult
$Res call({
 String fileName, MapOrientation orientation, int tileWidth, int tileHeight, int widthInTiles, int heightInTiles, List<MapLayerInfo> layers, List<MapObject> objects, List<CollisionShape> collisions, List<String> missingImages, MapPoint? start, MapStaggerAxis? staggerAxis, ScreenRect? walkableRect, List<String> badAlignments
});


$MapPointCopyWith<$Res>? get start;$ScreenRectCopyWith<$Res>? get walkableRect;

}
/// @nodoc
class _$MapDocumentCopyWithImpl<$Res>
    implements $MapDocumentCopyWith<$Res> {
  _$MapDocumentCopyWithImpl(this._self, this._then);

  final MapDocument _self;
  final $Res Function(MapDocument) _then;

/// Create a copy of MapDocument
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? fileName = null,Object? orientation = null,Object? tileWidth = null,Object? tileHeight = null,Object? widthInTiles = null,Object? heightInTiles = null,Object? layers = null,Object? objects = null,Object? collisions = null,Object? missingImages = null,Object? start = freezed,Object? staggerAxis = freezed,Object? walkableRect = freezed,Object? badAlignments = null,}) {
  return _then(_self.copyWith(
fileName: null == fileName ? _self.fileName : fileName // ignore: cast_nullable_to_non_nullable
as String,orientation: null == orientation ? _self.orientation : orientation // ignore: cast_nullable_to_non_nullable
as MapOrientation,tileWidth: null == tileWidth ? _self.tileWidth : tileWidth // ignore: cast_nullable_to_non_nullable
as int,tileHeight: null == tileHeight ? _self.tileHeight : tileHeight // ignore: cast_nullable_to_non_nullable
as int,widthInTiles: null == widthInTiles ? _self.widthInTiles : widthInTiles // ignore: cast_nullable_to_non_nullable
as int,heightInTiles: null == heightInTiles ? _self.heightInTiles : heightInTiles // ignore: cast_nullable_to_non_nullable
as int,layers: null == layers ? _self.layers : layers // ignore: cast_nullable_to_non_nullable
as List<MapLayerInfo>,objects: null == objects ? _self.objects : objects // ignore: cast_nullable_to_non_nullable
as List<MapObject>,collisions: null == collisions ? _self.collisions : collisions // ignore: cast_nullable_to_non_nullable
as List<CollisionShape>,missingImages: null == missingImages ? _self.missingImages : missingImages // ignore: cast_nullable_to_non_nullable
as List<String>,start: freezed == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as MapPoint?,staggerAxis: freezed == staggerAxis ? _self.staggerAxis : staggerAxis // ignore: cast_nullable_to_non_nullable
as MapStaggerAxis?,walkableRect: freezed == walkableRect ? _self.walkableRect : walkableRect // ignore: cast_nullable_to_non_nullable
as ScreenRect?,badAlignments: null == badAlignments ? _self.badAlignments : badAlignments // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}
/// Create a copy of MapDocument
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
}/// Create a copy of MapDocument
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ScreenRectCopyWith<$Res>? get walkableRect {
    if (_self.walkableRect == null) {
    return null;
  }

  return $ScreenRectCopyWith<$Res>(_self.walkableRect!, (value) {
    return _then(_self.copyWith(walkableRect: value));
  });
}
}


/// Adds pattern-matching-related methods to [MapDocument].
extension MapDocumentPatterns on MapDocument {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MapDocument value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MapDocument() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MapDocument value)  $default,){
final _that = this;
switch (_that) {
case _MapDocument():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MapDocument value)?  $default,){
final _that = this;
switch (_that) {
case _MapDocument() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String fileName,  MapOrientation orientation,  int tileWidth,  int tileHeight,  int widthInTiles,  int heightInTiles,  List<MapLayerInfo> layers,  List<MapObject> objects,  List<CollisionShape> collisions,  List<String> missingImages,  MapPoint? start,  MapStaggerAxis? staggerAxis,  ScreenRect? walkableRect,  List<String> badAlignments)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MapDocument() when $default != null:
return $default(_that.fileName,_that.orientation,_that.tileWidth,_that.tileHeight,_that.widthInTiles,_that.heightInTiles,_that.layers,_that.objects,_that.collisions,_that.missingImages,_that.start,_that.staggerAxis,_that.walkableRect,_that.badAlignments);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String fileName,  MapOrientation orientation,  int tileWidth,  int tileHeight,  int widthInTiles,  int heightInTiles,  List<MapLayerInfo> layers,  List<MapObject> objects,  List<CollisionShape> collisions,  List<String> missingImages,  MapPoint? start,  MapStaggerAxis? staggerAxis,  ScreenRect? walkableRect,  List<String> badAlignments)  $default,) {final _that = this;
switch (_that) {
case _MapDocument():
return $default(_that.fileName,_that.orientation,_that.tileWidth,_that.tileHeight,_that.widthInTiles,_that.heightInTiles,_that.layers,_that.objects,_that.collisions,_that.missingImages,_that.start,_that.staggerAxis,_that.walkableRect,_that.badAlignments);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String fileName,  MapOrientation orientation,  int tileWidth,  int tileHeight,  int widthInTiles,  int heightInTiles,  List<MapLayerInfo> layers,  List<MapObject> objects,  List<CollisionShape> collisions,  List<String> missingImages,  MapPoint? start,  MapStaggerAxis? staggerAxis,  ScreenRect? walkableRect,  List<String> badAlignments)?  $default,) {final _that = this;
switch (_that) {
case _MapDocument() when $default != null:
return $default(_that.fileName,_that.orientation,_that.tileWidth,_that.tileHeight,_that.widthInTiles,_that.heightInTiles,_that.layers,_that.objects,_that.collisions,_that.missingImages,_that.start,_that.staggerAxis,_that.walkableRect,_that.badAlignments);case _:
  return null;

}
}

}

/// @nodoc


class _MapDocument extends MapDocument {
  const _MapDocument({required this.fileName, required this.orientation, required this.tileWidth, required this.tileHeight, required this.widthInTiles, required this.heightInTiles, required final  List<MapLayerInfo> layers, required final  List<MapObject> objects, required final  List<CollisionShape> collisions, final  List<String> missingImages = const [], this.start, this.staggerAxis, this.walkableRect, final  List<String> badAlignments = const []}): _layers = layers,_objects = objects,_collisions = collisions,_missingImages = missingImages,_badAlignments = badAlignments,super._();
  

@override final  String fileName;
@override final  MapOrientation orientation;
@override final  int tileWidth;
@override final  int tileHeight;
@override final  int widthInTiles;
@override final  int heightInTiles;
 final  List<MapLayerInfo> _layers;
@override List<MapLayerInfo> get layers {
  if (_layers is EqualUnmodifiableListView) return _layers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_layers);
}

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

 final  List<String> _missingImages;
@override@JsonKey() List<String> get missingImages {
  if (_missingImages is EqualUnmodifiableListView) return _missingImages;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_missingImages);
}

@override final  MapPoint? start;
@override final  MapStaggerAxis? staggerAxis;
@override final  ScreenRect? walkableRect;
 final  List<String> _badAlignments;
@override@JsonKey() List<String> get badAlignments {
  if (_badAlignments is EqualUnmodifiableListView) return _badAlignments;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_badAlignments);
}


/// Create a copy of MapDocument
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MapDocumentCopyWith<_MapDocument> get copyWith => __$MapDocumentCopyWithImpl<_MapDocument>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MapDocument&&(identical(other.fileName, fileName) || other.fileName == fileName)&&(identical(other.orientation, orientation) || other.orientation == orientation)&&(identical(other.tileWidth, tileWidth) || other.tileWidth == tileWidth)&&(identical(other.tileHeight, tileHeight) || other.tileHeight == tileHeight)&&(identical(other.widthInTiles, widthInTiles) || other.widthInTiles == widthInTiles)&&(identical(other.heightInTiles, heightInTiles) || other.heightInTiles == heightInTiles)&&const DeepCollectionEquality().equals(other._layers, _layers)&&const DeepCollectionEquality().equals(other._objects, _objects)&&const DeepCollectionEquality().equals(other._collisions, _collisions)&&const DeepCollectionEquality().equals(other._missingImages, _missingImages)&&(identical(other.start, start) || other.start == start)&&(identical(other.staggerAxis, staggerAxis) || other.staggerAxis == staggerAxis)&&(identical(other.walkableRect, walkableRect) || other.walkableRect == walkableRect)&&const DeepCollectionEquality().equals(other._badAlignments, _badAlignments));
}


@override
int get hashCode => Object.hash(runtimeType,fileName,orientation,tileWidth,tileHeight,widthInTiles,heightInTiles,const DeepCollectionEquality().hash(_layers),const DeepCollectionEquality().hash(_objects),const DeepCollectionEquality().hash(_collisions),const DeepCollectionEquality().hash(_missingImages),start,staggerAxis,walkableRect,const DeepCollectionEquality().hash(_badAlignments));

@override
String toString() {
  return 'MapDocument(fileName: $fileName, orientation: $orientation, tileWidth: $tileWidth, tileHeight: $tileHeight, widthInTiles: $widthInTiles, heightInTiles: $heightInTiles, layers: $layers, objects: $objects, collisions: $collisions, missingImages: $missingImages, start: $start, staggerAxis: $staggerAxis, walkableRect: $walkableRect, badAlignments: $badAlignments)';
}


}

/// @nodoc
abstract mixin class _$MapDocumentCopyWith<$Res> implements $MapDocumentCopyWith<$Res> {
  factory _$MapDocumentCopyWith(_MapDocument value, $Res Function(_MapDocument) _then) = __$MapDocumentCopyWithImpl;
@override @useResult
$Res call({
 String fileName, MapOrientation orientation, int tileWidth, int tileHeight, int widthInTiles, int heightInTiles, List<MapLayerInfo> layers, List<MapObject> objects, List<CollisionShape> collisions, List<String> missingImages, MapPoint? start, MapStaggerAxis? staggerAxis, ScreenRect? walkableRect, List<String> badAlignments
});


@override $MapPointCopyWith<$Res>? get start;@override $ScreenRectCopyWith<$Res>? get walkableRect;

}
/// @nodoc
class __$MapDocumentCopyWithImpl<$Res>
    implements _$MapDocumentCopyWith<$Res> {
  __$MapDocumentCopyWithImpl(this._self, this._then);

  final _MapDocument _self;
  final $Res Function(_MapDocument) _then;

/// Create a copy of MapDocument
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? fileName = null,Object? orientation = null,Object? tileWidth = null,Object? tileHeight = null,Object? widthInTiles = null,Object? heightInTiles = null,Object? layers = null,Object? objects = null,Object? collisions = null,Object? missingImages = null,Object? start = freezed,Object? staggerAxis = freezed,Object? walkableRect = freezed,Object? badAlignments = null,}) {
  return _then(_MapDocument(
fileName: null == fileName ? _self.fileName : fileName // ignore: cast_nullable_to_non_nullable
as String,orientation: null == orientation ? _self.orientation : orientation // ignore: cast_nullable_to_non_nullable
as MapOrientation,tileWidth: null == tileWidth ? _self.tileWidth : tileWidth // ignore: cast_nullable_to_non_nullable
as int,tileHeight: null == tileHeight ? _self.tileHeight : tileHeight // ignore: cast_nullable_to_non_nullable
as int,widthInTiles: null == widthInTiles ? _self.widthInTiles : widthInTiles // ignore: cast_nullable_to_non_nullable
as int,heightInTiles: null == heightInTiles ? _self.heightInTiles : heightInTiles // ignore: cast_nullable_to_non_nullable
as int,layers: null == layers ? _self._layers : layers // ignore: cast_nullable_to_non_nullable
as List<MapLayerInfo>,objects: null == objects ? _self._objects : objects // ignore: cast_nullable_to_non_nullable
as List<MapObject>,collisions: null == collisions ? _self._collisions : collisions // ignore: cast_nullable_to_non_nullable
as List<CollisionShape>,missingImages: null == missingImages ? _self._missingImages : missingImages // ignore: cast_nullable_to_non_nullable
as List<String>,start: freezed == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as MapPoint?,staggerAxis: freezed == staggerAxis ? _self.staggerAxis : staggerAxis // ignore: cast_nullable_to_non_nullable
as MapStaggerAxis?,walkableRect: freezed == walkableRect ? _self.walkableRect : walkableRect // ignore: cast_nullable_to_non_nullable
as ScreenRect?,badAlignments: null == badAlignments ? _self._badAlignments : badAlignments // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

/// Create a copy of MapDocument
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
}/// Create a copy of MapDocument
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ScreenRectCopyWith<$Res>? get walkableRect {
    if (_self.walkableRect == null) {
    return null;
  }

  return $ScreenRectCopyWith<$Res>(_self.walkableRect!, (value) {
    return _then(_self.copyWith(walkableRect: value));
  });
}
}

// dart format on
