// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'footprint.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Footprint {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Footprint);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'Footprint()';
}


}

/// @nodoc
class $FootprintCopyWith<$Res>  {
$FootprintCopyWith(Footprint _, $Res Function(Footprint) __);
}


/// Adds pattern-matching-related methods to [Footprint].
extension FootprintPatterns on Footprint {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( PolygonFootprint value)?  polygon,TResult Function( CircleFootprint value)?  circle,required TResult orElse(),}){
final _that = this;
switch (_that) {
case PolygonFootprint() when polygon != null:
return polygon(_that);case CircleFootprint() when circle != null:
return circle(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( PolygonFootprint value)  polygon,required TResult Function( CircleFootprint value)  circle,}){
final _that = this;
switch (_that) {
case PolygonFootprint():
return polygon(_that);case CircleFootprint():
return circle(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( PolygonFootprint value)?  polygon,TResult? Function( CircleFootprint value)?  circle,}){
final _that = this;
switch (_that) {
case PolygonFootprint() when polygon != null:
return polygon(_that);case CircleFootprint() when circle != null:
return circle(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( List<MapPoint> points)?  polygon,TResult Function( MapPoint centre,  double radius)?  circle,required TResult orElse(),}) {final _that = this;
switch (_that) {
case PolygonFootprint() when polygon != null:
return polygon(_that.points);case CircleFootprint() when circle != null:
return circle(_that.centre,_that.radius);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( List<MapPoint> points)  polygon,required TResult Function( MapPoint centre,  double radius)  circle,}) {final _that = this;
switch (_that) {
case PolygonFootprint():
return polygon(_that.points);case CircleFootprint():
return circle(_that.centre,_that.radius);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( List<MapPoint> points)?  polygon,TResult? Function( MapPoint centre,  double radius)?  circle,}) {final _that = this;
switch (_that) {
case PolygonFootprint() when polygon != null:
return polygon(_that.points);case CircleFootprint() when circle != null:
return circle(_that.centre,_that.radius);case _:
  return null;

}
}

}

/// @nodoc


class PolygonFootprint extends Footprint {
  const PolygonFootprint({required final  List<MapPoint> points}): _points = points,super._();
  

 final  List<MapPoint> _points;
 List<MapPoint> get points {
  if (_points is EqualUnmodifiableListView) return _points;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_points);
}


/// Create a copy of Footprint
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PolygonFootprintCopyWith<PolygonFootprint> get copyWith => _$PolygonFootprintCopyWithImpl<PolygonFootprint>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PolygonFootprint&&const DeepCollectionEquality().equals(other._points, _points));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_points));

@override
String toString() {
  return 'Footprint.polygon(points: $points)';
}


}

/// @nodoc
abstract mixin class $PolygonFootprintCopyWith<$Res> implements $FootprintCopyWith<$Res> {
  factory $PolygonFootprintCopyWith(PolygonFootprint value, $Res Function(PolygonFootprint) _then) = _$PolygonFootprintCopyWithImpl;
@useResult
$Res call({
 List<MapPoint> points
});




}
/// @nodoc
class _$PolygonFootprintCopyWithImpl<$Res>
    implements $PolygonFootprintCopyWith<$Res> {
  _$PolygonFootprintCopyWithImpl(this._self, this._then);

  final PolygonFootprint _self;
  final $Res Function(PolygonFootprint) _then;

/// Create a copy of Footprint
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? points = null,}) {
  return _then(PolygonFootprint(
points: null == points ? _self._points : points // ignore: cast_nullable_to_non_nullable
as List<MapPoint>,
  ));
}


}

/// @nodoc


class CircleFootprint extends Footprint {
  const CircleFootprint({required this.centre, required this.radius}): super._();
  

 final  MapPoint centre;
 final  double radius;

/// Create a copy of Footprint
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CircleFootprintCopyWith<CircleFootprint> get copyWith => _$CircleFootprintCopyWithImpl<CircleFootprint>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CircleFootprint&&(identical(other.centre, centre) || other.centre == centre)&&(identical(other.radius, radius) || other.radius == radius));
}


@override
int get hashCode => Object.hash(runtimeType,centre,radius);

@override
String toString() {
  return 'Footprint.circle(centre: $centre, radius: $radius)';
}


}

/// @nodoc
abstract mixin class $CircleFootprintCopyWith<$Res> implements $FootprintCopyWith<$Res> {
  factory $CircleFootprintCopyWith(CircleFootprint value, $Res Function(CircleFootprint) _then) = _$CircleFootprintCopyWithImpl;
@useResult
$Res call({
 MapPoint centre, double radius
});


$MapPointCopyWith<$Res> get centre;

}
/// @nodoc
class _$CircleFootprintCopyWithImpl<$Res>
    implements $CircleFootprintCopyWith<$Res> {
  _$CircleFootprintCopyWithImpl(this._self, this._then);

  final CircleFootprint _self;
  final $Res Function(CircleFootprint) _then;

/// Create a copy of Footprint
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? centre = null,Object? radius = null,}) {
  return _then(CircleFootprint(
centre: null == centre ? _self.centre : centre // ignore: cast_nullable_to_non_nullable
as MapPoint,radius: null == radius ? _self.radius : radius // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

/// Create a copy of Footprint
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MapPointCopyWith<$Res> get centre {
  
  return $MapPointCopyWith<$Res>(_self.centre, (value) {
    return _then(_self.copyWith(centre: value));
  });
}
}

// dart format on
