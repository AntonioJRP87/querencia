// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'map_rules.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MapRules {

 int get tileWidth; int get tileHeight; int get renderScale; double get testObjectBaseTiles; double get cameraMarginTiles; double get cameraMarginVerticalTiles;
/// Create a copy of MapRules
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MapRulesCopyWith<MapRules> get copyWith => _$MapRulesCopyWithImpl<MapRules>(this as MapRules, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MapRules&&(identical(other.tileWidth, tileWidth) || other.tileWidth == tileWidth)&&(identical(other.tileHeight, tileHeight) || other.tileHeight == tileHeight)&&(identical(other.renderScale, renderScale) || other.renderScale == renderScale)&&(identical(other.testObjectBaseTiles, testObjectBaseTiles) || other.testObjectBaseTiles == testObjectBaseTiles)&&(identical(other.cameraMarginTiles, cameraMarginTiles) || other.cameraMarginTiles == cameraMarginTiles)&&(identical(other.cameraMarginVerticalTiles, cameraMarginVerticalTiles) || other.cameraMarginVerticalTiles == cameraMarginVerticalTiles));
}


@override
int get hashCode => Object.hash(runtimeType,tileWidth,tileHeight,renderScale,testObjectBaseTiles,cameraMarginTiles,cameraMarginVerticalTiles);

@override
String toString() {
  return 'MapRules(tileWidth: $tileWidth, tileHeight: $tileHeight, renderScale: $renderScale, testObjectBaseTiles: $testObjectBaseTiles, cameraMarginTiles: $cameraMarginTiles, cameraMarginVerticalTiles: $cameraMarginVerticalTiles)';
}


}

/// @nodoc
abstract mixin class $MapRulesCopyWith<$Res>  {
  factory $MapRulesCopyWith(MapRules value, $Res Function(MapRules) _then) = _$MapRulesCopyWithImpl;
@useResult
$Res call({
 int tileWidth, int tileHeight, int renderScale, double testObjectBaseTiles, double cameraMarginTiles, double cameraMarginVerticalTiles
});




}
/// @nodoc
class _$MapRulesCopyWithImpl<$Res>
    implements $MapRulesCopyWith<$Res> {
  _$MapRulesCopyWithImpl(this._self, this._then);

  final MapRules _self;
  final $Res Function(MapRules) _then;

/// Create a copy of MapRules
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? tileWidth = null,Object? tileHeight = null,Object? renderScale = null,Object? testObjectBaseTiles = null,Object? cameraMarginTiles = null,Object? cameraMarginVerticalTiles = null,}) {
  return _then(_self.copyWith(
tileWidth: null == tileWidth ? _self.tileWidth : tileWidth // ignore: cast_nullable_to_non_nullable
as int,tileHeight: null == tileHeight ? _self.tileHeight : tileHeight // ignore: cast_nullable_to_non_nullable
as int,renderScale: null == renderScale ? _self.renderScale : renderScale // ignore: cast_nullable_to_non_nullable
as int,testObjectBaseTiles: null == testObjectBaseTiles ? _self.testObjectBaseTiles : testObjectBaseTiles // ignore: cast_nullable_to_non_nullable
as double,cameraMarginTiles: null == cameraMarginTiles ? _self.cameraMarginTiles : cameraMarginTiles // ignore: cast_nullable_to_non_nullable
as double,cameraMarginVerticalTiles: null == cameraMarginVerticalTiles ? _self.cameraMarginVerticalTiles : cameraMarginVerticalTiles // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [MapRules].
extension MapRulesPatterns on MapRules {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MapRules value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MapRules() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MapRules value)  $default,){
final _that = this;
switch (_that) {
case _MapRules():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MapRules value)?  $default,){
final _that = this;
switch (_that) {
case _MapRules() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int tileWidth,  int tileHeight,  int renderScale,  double testObjectBaseTiles,  double cameraMarginTiles,  double cameraMarginVerticalTiles)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MapRules() when $default != null:
return $default(_that.tileWidth,_that.tileHeight,_that.renderScale,_that.testObjectBaseTiles,_that.cameraMarginTiles,_that.cameraMarginVerticalTiles);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int tileWidth,  int tileHeight,  int renderScale,  double testObjectBaseTiles,  double cameraMarginTiles,  double cameraMarginVerticalTiles)  $default,) {final _that = this;
switch (_that) {
case _MapRules():
return $default(_that.tileWidth,_that.tileHeight,_that.renderScale,_that.testObjectBaseTiles,_that.cameraMarginTiles,_that.cameraMarginVerticalTiles);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int tileWidth,  int tileHeight,  int renderScale,  double testObjectBaseTiles,  double cameraMarginTiles,  double cameraMarginVerticalTiles)?  $default,) {final _that = this;
switch (_that) {
case _MapRules() when $default != null:
return $default(_that.tileWidth,_that.tileHeight,_that.renderScale,_that.testObjectBaseTiles,_that.cameraMarginTiles,_that.cameraMarginVerticalTiles);case _:
  return null;

}
}

}

/// @nodoc


class _MapRules extends MapRules {
  const _MapRules({required this.tileWidth, required this.tileHeight, required this.renderScale, required this.testObjectBaseTiles, required this.cameraMarginTiles, required this.cameraMarginVerticalTiles}): super._();
  

@override final  int tileWidth;
@override final  int tileHeight;
@override final  int renderScale;
@override final  double testObjectBaseTiles;
@override final  double cameraMarginTiles;
@override final  double cameraMarginVerticalTiles;

/// Create a copy of MapRules
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MapRulesCopyWith<_MapRules> get copyWith => __$MapRulesCopyWithImpl<_MapRules>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MapRules&&(identical(other.tileWidth, tileWidth) || other.tileWidth == tileWidth)&&(identical(other.tileHeight, tileHeight) || other.tileHeight == tileHeight)&&(identical(other.renderScale, renderScale) || other.renderScale == renderScale)&&(identical(other.testObjectBaseTiles, testObjectBaseTiles) || other.testObjectBaseTiles == testObjectBaseTiles)&&(identical(other.cameraMarginTiles, cameraMarginTiles) || other.cameraMarginTiles == cameraMarginTiles)&&(identical(other.cameraMarginVerticalTiles, cameraMarginVerticalTiles) || other.cameraMarginVerticalTiles == cameraMarginVerticalTiles));
}


@override
int get hashCode => Object.hash(runtimeType,tileWidth,tileHeight,renderScale,testObjectBaseTiles,cameraMarginTiles,cameraMarginVerticalTiles);

@override
String toString() {
  return 'MapRules(tileWidth: $tileWidth, tileHeight: $tileHeight, renderScale: $renderScale, testObjectBaseTiles: $testObjectBaseTiles, cameraMarginTiles: $cameraMarginTiles, cameraMarginVerticalTiles: $cameraMarginVerticalTiles)';
}


}

/// @nodoc
abstract mixin class _$MapRulesCopyWith<$Res> implements $MapRulesCopyWith<$Res> {
  factory _$MapRulesCopyWith(_MapRules value, $Res Function(_MapRules) _then) = __$MapRulesCopyWithImpl;
@override @useResult
$Res call({
 int tileWidth, int tileHeight, int renderScale, double testObjectBaseTiles, double cameraMarginTiles, double cameraMarginVerticalTiles
});




}
/// @nodoc
class __$MapRulesCopyWithImpl<$Res>
    implements _$MapRulesCopyWith<$Res> {
  __$MapRulesCopyWithImpl(this._self, this._then);

  final _MapRules _self;
  final $Res Function(_MapRules) _then;

/// Create a copy of MapRules
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? tileWidth = null,Object? tileHeight = null,Object? renderScale = null,Object? testObjectBaseTiles = null,Object? cameraMarginTiles = null,Object? cameraMarginVerticalTiles = null,}) {
  return _then(_MapRules(
tileWidth: null == tileWidth ? _self.tileWidth : tileWidth // ignore: cast_nullable_to_non_nullable
as int,tileHeight: null == tileHeight ? _self.tileHeight : tileHeight // ignore: cast_nullable_to_non_nullable
as int,renderScale: null == renderScale ? _self.renderScale : renderScale // ignore: cast_nullable_to_non_nullable
as int,testObjectBaseTiles: null == testObjectBaseTiles ? _self.testObjectBaseTiles : testObjectBaseTiles // ignore: cast_nullable_to_non_nullable
as double,cameraMarginTiles: null == cameraMarginTiles ? _self.cameraMarginTiles : cameraMarginTiles // ignore: cast_nullable_to_non_nullable
as double,cameraMarginVerticalTiles: null == cameraMarginVerticalTiles ? _self.cameraMarginVerticalTiles : cameraMarginVerticalTiles // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

// dart format on
