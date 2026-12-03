// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'collision_shape.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CollisionShape {

 List<MapPoint> get points;
/// Create a copy of CollisionShape
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CollisionShapeCopyWith<CollisionShape> get copyWith => _$CollisionShapeCopyWithImpl<CollisionShape>(this as CollisionShape, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CollisionShape&&const DeepCollectionEquality().equals(other.points, points));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(points));

@override
String toString() {
  return 'CollisionShape(points: $points)';
}


}

/// @nodoc
abstract mixin class $CollisionShapeCopyWith<$Res>  {
  factory $CollisionShapeCopyWith(CollisionShape value, $Res Function(CollisionShape) _then) = _$CollisionShapeCopyWithImpl;
@useResult
$Res call({
 List<MapPoint> points
});




}
/// @nodoc
class _$CollisionShapeCopyWithImpl<$Res>
    implements $CollisionShapeCopyWith<$Res> {
  _$CollisionShapeCopyWithImpl(this._self, this._then);

  final CollisionShape _self;
  final $Res Function(CollisionShape) _then;

/// Create a copy of CollisionShape
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? points = null,}) {
  return _then(_self.copyWith(
points: null == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as List<MapPoint>,
  ));
}

}


/// Adds pattern-matching-related methods to [CollisionShape].
extension CollisionShapePatterns on CollisionShape {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CollisionShape value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CollisionShape() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CollisionShape value)  $default,){
final _that = this;
switch (_that) {
case _CollisionShape():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CollisionShape value)?  $default,){
final _that = this;
switch (_that) {
case _CollisionShape() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<MapPoint> points)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CollisionShape() when $default != null:
return $default(_that.points);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<MapPoint> points)  $default,) {final _that = this;
switch (_that) {
case _CollisionShape():
return $default(_that.points);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<MapPoint> points)?  $default,) {final _that = this;
switch (_that) {
case _CollisionShape() when $default != null:
return $default(_that.points);case _:
  return null;

}
}

}

/// @nodoc


class _CollisionShape implements CollisionShape {
  const _CollisionShape({required final  List<MapPoint> points}): _points = points;
  

 final  List<MapPoint> _points;
@override List<MapPoint> get points {
  if (_points is EqualUnmodifiableListView) return _points;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_points);
}


/// Create a copy of CollisionShape
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CollisionShapeCopyWith<_CollisionShape> get copyWith => __$CollisionShapeCopyWithImpl<_CollisionShape>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CollisionShape&&const DeepCollectionEquality().equals(other._points, _points));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_points));

@override
String toString() {
  return 'CollisionShape(points: $points)';
}


}

/// @nodoc
abstract mixin class _$CollisionShapeCopyWith<$Res> implements $CollisionShapeCopyWith<$Res> {
  factory _$CollisionShapeCopyWith(_CollisionShape value, $Res Function(_CollisionShape) _then) = __$CollisionShapeCopyWithImpl;
@override @useResult
$Res call({
 List<MapPoint> points
});




}
/// @nodoc
class __$CollisionShapeCopyWithImpl<$Res>
    implements _$CollisionShapeCopyWith<$Res> {
  __$CollisionShapeCopyWithImpl(this._self, this._then);

  final _CollisionShape _self;
  final $Res Function(_CollisionShape) _then;

/// Create a copy of CollisionShape
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? points = null,}) {
  return _then(_CollisionShape(
points: null == points ? _self._points : points // ignore: cast_nullable_to_non_nullable
as List<MapPoint>,
  ));
}


}

// dart format on
