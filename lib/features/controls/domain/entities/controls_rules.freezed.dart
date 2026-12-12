// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'controls_rules.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ControlsRules {

/// Diameter of the base of the joystick.
 double get joystickBaseDp;/// Diameter of the thumb of the joystick.
 double get joystickThumbDp;/// Opacity of the joystick at rest, from above 0 up to 1.
 double get joystickRestOpacity;/// Side of the corner zone where the joystick rests (and the one on the
/// other side that is kept for the action button).
 double get restZoneDp;/// Time that a finger must be down to count as a hold.
 int get holdMilliseconds;/// How far a finger can move and still count as a short tap.
 double get tapSlopDp;/// Tilt of the joystick, from above 0 up to 1, from which the player
/// runs.
 double get runTiltThreshold;/// Speed of the player walking.
 double get walkTilesPerSecond;/// Speed of the player running.
 double get runTilesPerSecond;/// Speed of the player walking without energy (spec 010, RF-4): 0.6 of
/// walking, and never faster than it.
 double get walkTiredTilesPerSecond;/// Side of a cell of the grid where paths are searched.
 double get pathCellTiles;/// Time without progress after which a route is given up.
 double get stuckSeconds;/// Nearest the test dog stays to the player.
 double get dogMinTiles;/// Furthest the test dog stays from the player.
 double get dogMaxTiles;/// Speed of the test dog.
 double get dogTilesPerSecond;/// Time between two searches of the path of the test dog.
 double get dogRepathSeconds;
/// Create a copy of ControlsRules
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ControlsRulesCopyWith<ControlsRules> get copyWith => _$ControlsRulesCopyWithImpl<ControlsRules>(this as ControlsRules, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ControlsRules&&(identical(other.joystickBaseDp, joystickBaseDp) || other.joystickBaseDp == joystickBaseDp)&&(identical(other.joystickThumbDp, joystickThumbDp) || other.joystickThumbDp == joystickThumbDp)&&(identical(other.joystickRestOpacity, joystickRestOpacity) || other.joystickRestOpacity == joystickRestOpacity)&&(identical(other.restZoneDp, restZoneDp) || other.restZoneDp == restZoneDp)&&(identical(other.holdMilliseconds, holdMilliseconds) || other.holdMilliseconds == holdMilliseconds)&&(identical(other.tapSlopDp, tapSlopDp) || other.tapSlopDp == tapSlopDp)&&(identical(other.runTiltThreshold, runTiltThreshold) || other.runTiltThreshold == runTiltThreshold)&&(identical(other.walkTilesPerSecond, walkTilesPerSecond) || other.walkTilesPerSecond == walkTilesPerSecond)&&(identical(other.runTilesPerSecond, runTilesPerSecond) || other.runTilesPerSecond == runTilesPerSecond)&&(identical(other.walkTiredTilesPerSecond, walkTiredTilesPerSecond) || other.walkTiredTilesPerSecond == walkTiredTilesPerSecond)&&(identical(other.pathCellTiles, pathCellTiles) || other.pathCellTiles == pathCellTiles)&&(identical(other.stuckSeconds, stuckSeconds) || other.stuckSeconds == stuckSeconds)&&(identical(other.dogMinTiles, dogMinTiles) || other.dogMinTiles == dogMinTiles)&&(identical(other.dogMaxTiles, dogMaxTiles) || other.dogMaxTiles == dogMaxTiles)&&(identical(other.dogTilesPerSecond, dogTilesPerSecond) || other.dogTilesPerSecond == dogTilesPerSecond)&&(identical(other.dogRepathSeconds, dogRepathSeconds) || other.dogRepathSeconds == dogRepathSeconds));
}


@override
int get hashCode => Object.hash(runtimeType,joystickBaseDp,joystickThumbDp,joystickRestOpacity,restZoneDp,holdMilliseconds,tapSlopDp,runTiltThreshold,walkTilesPerSecond,runTilesPerSecond,walkTiredTilesPerSecond,pathCellTiles,stuckSeconds,dogMinTiles,dogMaxTiles,dogTilesPerSecond,dogRepathSeconds);

@override
String toString() {
  return 'ControlsRules(joystickBaseDp: $joystickBaseDp, joystickThumbDp: $joystickThumbDp, joystickRestOpacity: $joystickRestOpacity, restZoneDp: $restZoneDp, holdMilliseconds: $holdMilliseconds, tapSlopDp: $tapSlopDp, runTiltThreshold: $runTiltThreshold, walkTilesPerSecond: $walkTilesPerSecond, runTilesPerSecond: $runTilesPerSecond, walkTiredTilesPerSecond: $walkTiredTilesPerSecond, pathCellTiles: $pathCellTiles, stuckSeconds: $stuckSeconds, dogMinTiles: $dogMinTiles, dogMaxTiles: $dogMaxTiles, dogTilesPerSecond: $dogTilesPerSecond, dogRepathSeconds: $dogRepathSeconds)';
}


}

/// @nodoc
abstract mixin class $ControlsRulesCopyWith<$Res>  {
  factory $ControlsRulesCopyWith(ControlsRules value, $Res Function(ControlsRules) _then) = _$ControlsRulesCopyWithImpl;
@useResult
$Res call({
 double joystickBaseDp, double joystickThumbDp, double joystickRestOpacity, double restZoneDp, int holdMilliseconds, double tapSlopDp, double runTiltThreshold, double walkTilesPerSecond, double runTilesPerSecond, double walkTiredTilesPerSecond, double pathCellTiles, double stuckSeconds, double dogMinTiles, double dogMaxTiles, double dogTilesPerSecond, double dogRepathSeconds
});




}
/// @nodoc
class _$ControlsRulesCopyWithImpl<$Res>
    implements $ControlsRulesCopyWith<$Res> {
  _$ControlsRulesCopyWithImpl(this._self, this._then);

  final ControlsRules _self;
  final $Res Function(ControlsRules) _then;

/// Create a copy of ControlsRules
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? joystickBaseDp = null,Object? joystickThumbDp = null,Object? joystickRestOpacity = null,Object? restZoneDp = null,Object? holdMilliseconds = null,Object? tapSlopDp = null,Object? runTiltThreshold = null,Object? walkTilesPerSecond = null,Object? runTilesPerSecond = null,Object? walkTiredTilesPerSecond = null,Object? pathCellTiles = null,Object? stuckSeconds = null,Object? dogMinTiles = null,Object? dogMaxTiles = null,Object? dogTilesPerSecond = null,Object? dogRepathSeconds = null,}) {
  return _then(_self.copyWith(
joystickBaseDp: null == joystickBaseDp ? _self.joystickBaseDp : joystickBaseDp // ignore: cast_nullable_to_non_nullable
as double,joystickThumbDp: null == joystickThumbDp ? _self.joystickThumbDp : joystickThumbDp // ignore: cast_nullable_to_non_nullable
as double,joystickRestOpacity: null == joystickRestOpacity ? _self.joystickRestOpacity : joystickRestOpacity // ignore: cast_nullable_to_non_nullable
as double,restZoneDp: null == restZoneDp ? _self.restZoneDp : restZoneDp // ignore: cast_nullable_to_non_nullable
as double,holdMilliseconds: null == holdMilliseconds ? _self.holdMilliseconds : holdMilliseconds // ignore: cast_nullable_to_non_nullable
as int,tapSlopDp: null == tapSlopDp ? _self.tapSlopDp : tapSlopDp // ignore: cast_nullable_to_non_nullable
as double,runTiltThreshold: null == runTiltThreshold ? _self.runTiltThreshold : runTiltThreshold // ignore: cast_nullable_to_non_nullable
as double,walkTilesPerSecond: null == walkTilesPerSecond ? _self.walkTilesPerSecond : walkTilesPerSecond // ignore: cast_nullable_to_non_nullable
as double,runTilesPerSecond: null == runTilesPerSecond ? _self.runTilesPerSecond : runTilesPerSecond // ignore: cast_nullable_to_non_nullable
as double,walkTiredTilesPerSecond: null == walkTiredTilesPerSecond ? _self.walkTiredTilesPerSecond : walkTiredTilesPerSecond // ignore: cast_nullable_to_non_nullable
as double,pathCellTiles: null == pathCellTiles ? _self.pathCellTiles : pathCellTiles // ignore: cast_nullable_to_non_nullable
as double,stuckSeconds: null == stuckSeconds ? _self.stuckSeconds : stuckSeconds // ignore: cast_nullable_to_non_nullable
as double,dogMinTiles: null == dogMinTiles ? _self.dogMinTiles : dogMinTiles // ignore: cast_nullable_to_non_nullable
as double,dogMaxTiles: null == dogMaxTiles ? _self.dogMaxTiles : dogMaxTiles // ignore: cast_nullable_to_non_nullable
as double,dogTilesPerSecond: null == dogTilesPerSecond ? _self.dogTilesPerSecond : dogTilesPerSecond // ignore: cast_nullable_to_non_nullable
as double,dogRepathSeconds: null == dogRepathSeconds ? _self.dogRepathSeconds : dogRepathSeconds // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [ControlsRules].
extension ControlsRulesPatterns on ControlsRules {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ControlsRules value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ControlsRules() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ControlsRules value)  $default,){
final _that = this;
switch (_that) {
case _ControlsRules():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ControlsRules value)?  $default,){
final _that = this;
switch (_that) {
case _ControlsRules() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( double joystickBaseDp,  double joystickThumbDp,  double joystickRestOpacity,  double restZoneDp,  int holdMilliseconds,  double tapSlopDp,  double runTiltThreshold,  double walkTilesPerSecond,  double runTilesPerSecond,  double walkTiredTilesPerSecond,  double pathCellTiles,  double stuckSeconds,  double dogMinTiles,  double dogMaxTiles,  double dogTilesPerSecond,  double dogRepathSeconds)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ControlsRules() when $default != null:
return $default(_that.joystickBaseDp,_that.joystickThumbDp,_that.joystickRestOpacity,_that.restZoneDp,_that.holdMilliseconds,_that.tapSlopDp,_that.runTiltThreshold,_that.walkTilesPerSecond,_that.runTilesPerSecond,_that.walkTiredTilesPerSecond,_that.pathCellTiles,_that.stuckSeconds,_that.dogMinTiles,_that.dogMaxTiles,_that.dogTilesPerSecond,_that.dogRepathSeconds);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( double joystickBaseDp,  double joystickThumbDp,  double joystickRestOpacity,  double restZoneDp,  int holdMilliseconds,  double tapSlopDp,  double runTiltThreshold,  double walkTilesPerSecond,  double runTilesPerSecond,  double walkTiredTilesPerSecond,  double pathCellTiles,  double stuckSeconds,  double dogMinTiles,  double dogMaxTiles,  double dogTilesPerSecond,  double dogRepathSeconds)  $default,) {final _that = this;
switch (_that) {
case _ControlsRules():
return $default(_that.joystickBaseDp,_that.joystickThumbDp,_that.joystickRestOpacity,_that.restZoneDp,_that.holdMilliseconds,_that.tapSlopDp,_that.runTiltThreshold,_that.walkTilesPerSecond,_that.runTilesPerSecond,_that.walkTiredTilesPerSecond,_that.pathCellTiles,_that.stuckSeconds,_that.dogMinTiles,_that.dogMaxTiles,_that.dogTilesPerSecond,_that.dogRepathSeconds);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( double joystickBaseDp,  double joystickThumbDp,  double joystickRestOpacity,  double restZoneDp,  int holdMilliseconds,  double tapSlopDp,  double runTiltThreshold,  double walkTilesPerSecond,  double runTilesPerSecond,  double walkTiredTilesPerSecond,  double pathCellTiles,  double stuckSeconds,  double dogMinTiles,  double dogMaxTiles,  double dogTilesPerSecond,  double dogRepathSeconds)?  $default,) {final _that = this;
switch (_that) {
case _ControlsRules() when $default != null:
return $default(_that.joystickBaseDp,_that.joystickThumbDp,_that.joystickRestOpacity,_that.restZoneDp,_that.holdMilliseconds,_that.tapSlopDp,_that.runTiltThreshold,_that.walkTilesPerSecond,_that.runTilesPerSecond,_that.walkTiredTilesPerSecond,_that.pathCellTiles,_that.stuckSeconds,_that.dogMinTiles,_that.dogMaxTiles,_that.dogTilesPerSecond,_that.dogRepathSeconds);case _:
  return null;

}
}

}

/// @nodoc


class _ControlsRules implements ControlsRules {
  const _ControlsRules({required this.joystickBaseDp, required this.joystickThumbDp, required this.joystickRestOpacity, required this.restZoneDp, required this.holdMilliseconds, required this.tapSlopDp, required this.runTiltThreshold, required this.walkTilesPerSecond, required this.runTilesPerSecond, required this.walkTiredTilesPerSecond, required this.pathCellTiles, required this.stuckSeconds, required this.dogMinTiles, required this.dogMaxTiles, required this.dogTilesPerSecond, required this.dogRepathSeconds});
  

/// Diameter of the base of the joystick.
@override final  double joystickBaseDp;
/// Diameter of the thumb of the joystick.
@override final  double joystickThumbDp;
/// Opacity of the joystick at rest, from above 0 up to 1.
@override final  double joystickRestOpacity;
/// Side of the corner zone where the joystick rests (and the one on the
/// other side that is kept for the action button).
@override final  double restZoneDp;
/// Time that a finger must be down to count as a hold.
@override final  int holdMilliseconds;
/// How far a finger can move and still count as a short tap.
@override final  double tapSlopDp;
/// Tilt of the joystick, from above 0 up to 1, from which the player
/// runs.
@override final  double runTiltThreshold;
/// Speed of the player walking.
@override final  double walkTilesPerSecond;
/// Speed of the player running.
@override final  double runTilesPerSecond;
/// Speed of the player walking without energy (spec 010, RF-4): 0.6 of
/// walking, and never faster than it.
@override final  double walkTiredTilesPerSecond;
/// Side of a cell of the grid where paths are searched.
@override final  double pathCellTiles;
/// Time without progress after which a route is given up.
@override final  double stuckSeconds;
/// Nearest the test dog stays to the player.
@override final  double dogMinTiles;
/// Furthest the test dog stays from the player.
@override final  double dogMaxTiles;
/// Speed of the test dog.
@override final  double dogTilesPerSecond;
/// Time between two searches of the path of the test dog.
@override final  double dogRepathSeconds;

/// Create a copy of ControlsRules
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ControlsRulesCopyWith<_ControlsRules> get copyWith => __$ControlsRulesCopyWithImpl<_ControlsRules>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ControlsRules&&(identical(other.joystickBaseDp, joystickBaseDp) || other.joystickBaseDp == joystickBaseDp)&&(identical(other.joystickThumbDp, joystickThumbDp) || other.joystickThumbDp == joystickThumbDp)&&(identical(other.joystickRestOpacity, joystickRestOpacity) || other.joystickRestOpacity == joystickRestOpacity)&&(identical(other.restZoneDp, restZoneDp) || other.restZoneDp == restZoneDp)&&(identical(other.holdMilliseconds, holdMilliseconds) || other.holdMilliseconds == holdMilliseconds)&&(identical(other.tapSlopDp, tapSlopDp) || other.tapSlopDp == tapSlopDp)&&(identical(other.runTiltThreshold, runTiltThreshold) || other.runTiltThreshold == runTiltThreshold)&&(identical(other.walkTilesPerSecond, walkTilesPerSecond) || other.walkTilesPerSecond == walkTilesPerSecond)&&(identical(other.runTilesPerSecond, runTilesPerSecond) || other.runTilesPerSecond == runTilesPerSecond)&&(identical(other.walkTiredTilesPerSecond, walkTiredTilesPerSecond) || other.walkTiredTilesPerSecond == walkTiredTilesPerSecond)&&(identical(other.pathCellTiles, pathCellTiles) || other.pathCellTiles == pathCellTiles)&&(identical(other.stuckSeconds, stuckSeconds) || other.stuckSeconds == stuckSeconds)&&(identical(other.dogMinTiles, dogMinTiles) || other.dogMinTiles == dogMinTiles)&&(identical(other.dogMaxTiles, dogMaxTiles) || other.dogMaxTiles == dogMaxTiles)&&(identical(other.dogTilesPerSecond, dogTilesPerSecond) || other.dogTilesPerSecond == dogTilesPerSecond)&&(identical(other.dogRepathSeconds, dogRepathSeconds) || other.dogRepathSeconds == dogRepathSeconds));
}


@override
int get hashCode => Object.hash(runtimeType,joystickBaseDp,joystickThumbDp,joystickRestOpacity,restZoneDp,holdMilliseconds,tapSlopDp,runTiltThreshold,walkTilesPerSecond,runTilesPerSecond,walkTiredTilesPerSecond,pathCellTiles,stuckSeconds,dogMinTiles,dogMaxTiles,dogTilesPerSecond,dogRepathSeconds);

@override
String toString() {
  return 'ControlsRules(joystickBaseDp: $joystickBaseDp, joystickThumbDp: $joystickThumbDp, joystickRestOpacity: $joystickRestOpacity, restZoneDp: $restZoneDp, holdMilliseconds: $holdMilliseconds, tapSlopDp: $tapSlopDp, runTiltThreshold: $runTiltThreshold, walkTilesPerSecond: $walkTilesPerSecond, runTilesPerSecond: $runTilesPerSecond, walkTiredTilesPerSecond: $walkTiredTilesPerSecond, pathCellTiles: $pathCellTiles, stuckSeconds: $stuckSeconds, dogMinTiles: $dogMinTiles, dogMaxTiles: $dogMaxTiles, dogTilesPerSecond: $dogTilesPerSecond, dogRepathSeconds: $dogRepathSeconds)';
}


}

/// @nodoc
abstract mixin class _$ControlsRulesCopyWith<$Res> implements $ControlsRulesCopyWith<$Res> {
  factory _$ControlsRulesCopyWith(_ControlsRules value, $Res Function(_ControlsRules) _then) = __$ControlsRulesCopyWithImpl;
@override @useResult
$Res call({
 double joystickBaseDp, double joystickThumbDp, double joystickRestOpacity, double restZoneDp, int holdMilliseconds, double tapSlopDp, double runTiltThreshold, double walkTilesPerSecond, double runTilesPerSecond, double walkTiredTilesPerSecond, double pathCellTiles, double stuckSeconds, double dogMinTiles, double dogMaxTiles, double dogTilesPerSecond, double dogRepathSeconds
});




}
/// @nodoc
class __$ControlsRulesCopyWithImpl<$Res>
    implements _$ControlsRulesCopyWith<$Res> {
  __$ControlsRulesCopyWithImpl(this._self, this._then);

  final _ControlsRules _self;
  final $Res Function(_ControlsRules) _then;

/// Create a copy of ControlsRules
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? joystickBaseDp = null,Object? joystickThumbDp = null,Object? joystickRestOpacity = null,Object? restZoneDp = null,Object? holdMilliseconds = null,Object? tapSlopDp = null,Object? runTiltThreshold = null,Object? walkTilesPerSecond = null,Object? runTilesPerSecond = null,Object? walkTiredTilesPerSecond = null,Object? pathCellTiles = null,Object? stuckSeconds = null,Object? dogMinTiles = null,Object? dogMaxTiles = null,Object? dogTilesPerSecond = null,Object? dogRepathSeconds = null,}) {
  return _then(_ControlsRules(
joystickBaseDp: null == joystickBaseDp ? _self.joystickBaseDp : joystickBaseDp // ignore: cast_nullable_to_non_nullable
as double,joystickThumbDp: null == joystickThumbDp ? _self.joystickThumbDp : joystickThumbDp // ignore: cast_nullable_to_non_nullable
as double,joystickRestOpacity: null == joystickRestOpacity ? _self.joystickRestOpacity : joystickRestOpacity // ignore: cast_nullable_to_non_nullable
as double,restZoneDp: null == restZoneDp ? _self.restZoneDp : restZoneDp // ignore: cast_nullable_to_non_nullable
as double,holdMilliseconds: null == holdMilliseconds ? _self.holdMilliseconds : holdMilliseconds // ignore: cast_nullable_to_non_nullable
as int,tapSlopDp: null == tapSlopDp ? _self.tapSlopDp : tapSlopDp // ignore: cast_nullable_to_non_nullable
as double,runTiltThreshold: null == runTiltThreshold ? _self.runTiltThreshold : runTiltThreshold // ignore: cast_nullable_to_non_nullable
as double,walkTilesPerSecond: null == walkTilesPerSecond ? _self.walkTilesPerSecond : walkTilesPerSecond // ignore: cast_nullable_to_non_nullable
as double,runTilesPerSecond: null == runTilesPerSecond ? _self.runTilesPerSecond : runTilesPerSecond // ignore: cast_nullable_to_non_nullable
as double,walkTiredTilesPerSecond: null == walkTiredTilesPerSecond ? _self.walkTiredTilesPerSecond : walkTiredTilesPerSecond // ignore: cast_nullable_to_non_nullable
as double,pathCellTiles: null == pathCellTiles ? _self.pathCellTiles : pathCellTiles // ignore: cast_nullable_to_non_nullable
as double,stuckSeconds: null == stuckSeconds ? _self.stuckSeconds : stuckSeconds // ignore: cast_nullable_to_non_nullable
as double,dogMinTiles: null == dogMinTiles ? _self.dogMinTiles : dogMinTiles // ignore: cast_nullable_to_non_nullable
as double,dogMaxTiles: null == dogMaxTiles ? _self.dogMaxTiles : dogMaxTiles // ignore: cast_nullable_to_non_nullable
as double,dogTilesPerSecond: null == dogTilesPerSecond ? _self.dogTilesPerSecond : dogTilesPerSecond // ignore: cast_nullable_to_non_nullable
as double,dogRepathSeconds: null == dogRepathSeconds ? _self.dogRepathSeconds : dogRepathSeconds // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

// dart format on
