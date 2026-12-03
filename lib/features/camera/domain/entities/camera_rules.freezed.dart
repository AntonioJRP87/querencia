// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'camera_rules.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CameraRules {

/// Zoom of the camera, which does not change while playing.
 double get zoom;/// Time the camera takes to cover 98 % of the way to what it follows.
 double get settleSeconds;/// Part, from above 0 up to 1, of the width and of the height of the
/// screen that the central zone takes.
 double get centralZoneFraction;/// Distance, in logical pixels, under which the camera is set exactly on
/// what it follows.
 double get snapDp;/// Weight of the dog in the point that the camera follows, from 0 to 1;
/// the player has the rest.
 double get followerWeight;
/// Create a copy of CameraRules
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CameraRulesCopyWith<CameraRules> get copyWith => _$CameraRulesCopyWithImpl<CameraRules>(this as CameraRules, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CameraRules&&(identical(other.zoom, zoom) || other.zoom == zoom)&&(identical(other.settleSeconds, settleSeconds) || other.settleSeconds == settleSeconds)&&(identical(other.centralZoneFraction, centralZoneFraction) || other.centralZoneFraction == centralZoneFraction)&&(identical(other.snapDp, snapDp) || other.snapDp == snapDp)&&(identical(other.followerWeight, followerWeight) || other.followerWeight == followerWeight));
}


@override
int get hashCode => Object.hash(runtimeType,zoom,settleSeconds,centralZoneFraction,snapDp,followerWeight);

@override
String toString() {
  return 'CameraRules(zoom: $zoom, settleSeconds: $settleSeconds, centralZoneFraction: $centralZoneFraction, snapDp: $snapDp, followerWeight: $followerWeight)';
}


}

/// @nodoc
abstract mixin class $CameraRulesCopyWith<$Res>  {
  factory $CameraRulesCopyWith(CameraRules value, $Res Function(CameraRules) _then) = _$CameraRulesCopyWithImpl;
@useResult
$Res call({
 double zoom, double settleSeconds, double centralZoneFraction, double snapDp, double followerWeight
});




}
/// @nodoc
class _$CameraRulesCopyWithImpl<$Res>
    implements $CameraRulesCopyWith<$Res> {
  _$CameraRulesCopyWithImpl(this._self, this._then);

  final CameraRules _self;
  final $Res Function(CameraRules) _then;

/// Create a copy of CameraRules
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? zoom = null,Object? settleSeconds = null,Object? centralZoneFraction = null,Object? snapDp = null,Object? followerWeight = null,}) {
  return _then(_self.copyWith(
zoom: null == zoom ? _self.zoom : zoom // ignore: cast_nullable_to_non_nullable
as double,settleSeconds: null == settleSeconds ? _self.settleSeconds : settleSeconds // ignore: cast_nullable_to_non_nullable
as double,centralZoneFraction: null == centralZoneFraction ? _self.centralZoneFraction : centralZoneFraction // ignore: cast_nullable_to_non_nullable
as double,snapDp: null == snapDp ? _self.snapDp : snapDp // ignore: cast_nullable_to_non_nullable
as double,followerWeight: null == followerWeight ? _self.followerWeight : followerWeight // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [CameraRules].
extension CameraRulesPatterns on CameraRules {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CameraRules value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CameraRules() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CameraRules value)  $default,){
final _that = this;
switch (_that) {
case _CameraRules():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CameraRules value)?  $default,){
final _that = this;
switch (_that) {
case _CameraRules() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( double zoom,  double settleSeconds,  double centralZoneFraction,  double snapDp,  double followerWeight)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CameraRules() when $default != null:
return $default(_that.zoom,_that.settleSeconds,_that.centralZoneFraction,_that.snapDp,_that.followerWeight);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( double zoom,  double settleSeconds,  double centralZoneFraction,  double snapDp,  double followerWeight)  $default,) {final _that = this;
switch (_that) {
case _CameraRules():
return $default(_that.zoom,_that.settleSeconds,_that.centralZoneFraction,_that.snapDp,_that.followerWeight);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( double zoom,  double settleSeconds,  double centralZoneFraction,  double snapDp,  double followerWeight)?  $default,) {final _that = this;
switch (_that) {
case _CameraRules() when $default != null:
return $default(_that.zoom,_that.settleSeconds,_that.centralZoneFraction,_that.snapDp,_that.followerWeight);case _:
  return null;

}
}

}

/// @nodoc


class _CameraRules implements CameraRules {
  const _CameraRules({required this.zoom, required this.settleSeconds, required this.centralZoneFraction, required this.snapDp, required this.followerWeight});
  

/// Zoom of the camera, which does not change while playing.
@override final  double zoom;
/// Time the camera takes to cover 98 % of the way to what it follows.
@override final  double settleSeconds;
/// Part, from above 0 up to 1, of the width and of the height of the
/// screen that the central zone takes.
@override final  double centralZoneFraction;
/// Distance, in logical pixels, under which the camera is set exactly on
/// what it follows.
@override final  double snapDp;
/// Weight of the dog in the point that the camera follows, from 0 to 1;
/// the player has the rest.
@override final  double followerWeight;

/// Create a copy of CameraRules
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CameraRulesCopyWith<_CameraRules> get copyWith => __$CameraRulesCopyWithImpl<_CameraRules>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CameraRules&&(identical(other.zoom, zoom) || other.zoom == zoom)&&(identical(other.settleSeconds, settleSeconds) || other.settleSeconds == settleSeconds)&&(identical(other.centralZoneFraction, centralZoneFraction) || other.centralZoneFraction == centralZoneFraction)&&(identical(other.snapDp, snapDp) || other.snapDp == snapDp)&&(identical(other.followerWeight, followerWeight) || other.followerWeight == followerWeight));
}


@override
int get hashCode => Object.hash(runtimeType,zoom,settleSeconds,centralZoneFraction,snapDp,followerWeight);

@override
String toString() {
  return 'CameraRules(zoom: $zoom, settleSeconds: $settleSeconds, centralZoneFraction: $centralZoneFraction, snapDp: $snapDp, followerWeight: $followerWeight)';
}


}

/// @nodoc
abstract mixin class _$CameraRulesCopyWith<$Res> implements $CameraRulesCopyWith<$Res> {
  factory _$CameraRulesCopyWith(_CameraRules value, $Res Function(_CameraRules) _then) = __$CameraRulesCopyWithImpl;
@override @useResult
$Res call({
 double zoom, double settleSeconds, double centralZoneFraction, double snapDp, double followerWeight
});




}
/// @nodoc
class __$CameraRulesCopyWithImpl<$Res>
    implements _$CameraRulesCopyWith<$Res> {
  __$CameraRulesCopyWithImpl(this._self, this._then);

  final _CameraRules _self;
  final $Res Function(_CameraRules) _then;

/// Create a copy of CameraRules
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? zoom = null,Object? settleSeconds = null,Object? centralZoneFraction = null,Object? snapDp = null,Object? followerWeight = null,}) {
  return _then(_CameraRules(
zoom: null == zoom ? _self.zoom : zoom // ignore: cast_nullable_to_non_nullable
as double,settleSeconds: null == settleSeconds ? _self.settleSeconds : settleSeconds // ignore: cast_nullable_to_non_nullable
as double,centralZoneFraction: null == centralZoneFraction ? _self.centralZoneFraction : centralZoneFraction // ignore: cast_nullable_to_non_nullable
as double,snapDp: null == snapDp ? _self.snapDp : snapDp // ignore: cast_nullable_to_non_nullable
as double,followerWeight: null == followerWeight ? _self.followerWeight : followerWeight // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

// dart format on
