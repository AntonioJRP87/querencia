// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'action_rules.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ActionDefinition {

 String get objectName; String get id; String get textKey; ActionReach get reach;
/// Create a copy of ActionDefinition
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ActionDefinitionCopyWith<ActionDefinition> get copyWith => _$ActionDefinitionCopyWithImpl<ActionDefinition>(this as ActionDefinition, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ActionDefinition&&(identical(other.objectName, objectName) || other.objectName == objectName)&&(identical(other.id, id) || other.id == id)&&(identical(other.textKey, textKey) || other.textKey == textKey)&&(identical(other.reach, reach) || other.reach == reach));
}


@override
int get hashCode => Object.hash(runtimeType,objectName,id,textKey,reach);

@override
String toString() {
  return 'ActionDefinition(objectName: $objectName, id: $id, textKey: $textKey, reach: $reach)';
}


}

/// @nodoc
abstract mixin class $ActionDefinitionCopyWith<$Res>  {
  factory $ActionDefinitionCopyWith(ActionDefinition value, $Res Function(ActionDefinition) _then) = _$ActionDefinitionCopyWithImpl;
@useResult
$Res call({
 String objectName, String id, String textKey, ActionReach reach
});




}
/// @nodoc
class _$ActionDefinitionCopyWithImpl<$Res>
    implements $ActionDefinitionCopyWith<$Res> {
  _$ActionDefinitionCopyWithImpl(this._self, this._then);

  final ActionDefinition _self;
  final $Res Function(ActionDefinition) _then;

/// Create a copy of ActionDefinition
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? objectName = null,Object? id = null,Object? textKey = null,Object? reach = null,}) {
  return _then(_self.copyWith(
objectName: null == objectName ? _self.objectName : objectName // ignore: cast_nullable_to_non_nullable
as String,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,textKey: null == textKey ? _self.textKey : textKey // ignore: cast_nullable_to_non_nullable
as String,reach: null == reach ? _self.reach : reach // ignore: cast_nullable_to_non_nullable
as ActionReach,
  ));
}

}


/// Adds pattern-matching-related methods to [ActionDefinition].
extension ActionDefinitionPatterns on ActionDefinition {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ActionDefinition value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ActionDefinition() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ActionDefinition value)  $default,){
final _that = this;
switch (_that) {
case _ActionDefinition():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ActionDefinition value)?  $default,){
final _that = this;
switch (_that) {
case _ActionDefinition() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String objectName,  String id,  String textKey,  ActionReach reach)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ActionDefinition() when $default != null:
return $default(_that.objectName,_that.id,_that.textKey,_that.reach);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String objectName,  String id,  String textKey,  ActionReach reach)  $default,) {final _that = this;
switch (_that) {
case _ActionDefinition():
return $default(_that.objectName,_that.id,_that.textKey,_that.reach);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String objectName,  String id,  String textKey,  ActionReach reach)?  $default,) {final _that = this;
switch (_that) {
case _ActionDefinition() when $default != null:
return $default(_that.objectName,_that.id,_that.textKey,_that.reach);case _:
  return null;

}
}

}

/// @nodoc


class _ActionDefinition implements ActionDefinition {
  const _ActionDefinition({required this.objectName, required this.id, required this.textKey, required this.reach});
  

@override final  String objectName;
@override final  String id;
@override final  String textKey;
@override final  ActionReach reach;

/// Create a copy of ActionDefinition
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ActionDefinitionCopyWith<_ActionDefinition> get copyWith => __$ActionDefinitionCopyWithImpl<_ActionDefinition>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ActionDefinition&&(identical(other.objectName, objectName) || other.objectName == objectName)&&(identical(other.id, id) || other.id == id)&&(identical(other.textKey, textKey) || other.textKey == textKey)&&(identical(other.reach, reach) || other.reach == reach));
}


@override
int get hashCode => Object.hash(runtimeType,objectName,id,textKey,reach);

@override
String toString() {
  return 'ActionDefinition(objectName: $objectName, id: $id, textKey: $textKey, reach: $reach)';
}


}

/// @nodoc
abstract mixin class _$ActionDefinitionCopyWith<$Res> implements $ActionDefinitionCopyWith<$Res> {
  factory _$ActionDefinitionCopyWith(_ActionDefinition value, $Res Function(_ActionDefinition) _then) = __$ActionDefinitionCopyWithImpl;
@override @useResult
$Res call({
 String objectName, String id, String textKey, ActionReach reach
});




}
/// @nodoc
class __$ActionDefinitionCopyWithImpl<$Res>
    implements _$ActionDefinitionCopyWith<$Res> {
  __$ActionDefinitionCopyWithImpl(this._self, this._then);

  final _ActionDefinition _self;
  final $Res Function(_ActionDefinition) _then;

/// Create a copy of ActionDefinition
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? objectName = null,Object? id = null,Object? textKey = null,Object? reach = null,}) {
  return _then(_ActionDefinition(
objectName: null == objectName ? _self.objectName : objectName // ignore: cast_nullable_to_non_nullable
as String,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,textKey: null == textKey ? _self.textKey : textKey // ignore: cast_nullable_to_non_nullable
as String,reach: null == reach ? _self.reach : reach // ignore: cast_nullable_to_non_nullable
as ActionReach,
  ));
}


}

/// @nodoc
mixin _$ActionLabel {

 String get id; String get textKey;
/// Create a copy of ActionLabel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ActionLabelCopyWith<ActionLabel> get copyWith => _$ActionLabelCopyWithImpl<ActionLabel>(this as ActionLabel, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ActionLabel&&(identical(other.id, id) || other.id == id)&&(identical(other.textKey, textKey) || other.textKey == textKey));
}


@override
int get hashCode => Object.hash(runtimeType,id,textKey);

@override
String toString() {
  return 'ActionLabel(id: $id, textKey: $textKey)';
}


}

/// @nodoc
abstract mixin class $ActionLabelCopyWith<$Res>  {
  factory $ActionLabelCopyWith(ActionLabel value, $Res Function(ActionLabel) _then) = _$ActionLabelCopyWithImpl;
@useResult
$Res call({
 String id, String textKey
});




}
/// @nodoc
class _$ActionLabelCopyWithImpl<$Res>
    implements $ActionLabelCopyWith<$Res> {
  _$ActionLabelCopyWithImpl(this._self, this._then);

  final ActionLabel _self;
  final $Res Function(ActionLabel) _then;

/// Create a copy of ActionLabel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? textKey = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,textKey: null == textKey ? _self.textKey : textKey // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ActionLabel].
extension ActionLabelPatterns on ActionLabel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ActionLabel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ActionLabel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ActionLabel value)  $default,){
final _that = this;
switch (_that) {
case _ActionLabel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ActionLabel value)?  $default,){
final _that = this;
switch (_that) {
case _ActionLabel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String textKey)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ActionLabel() when $default != null:
return $default(_that.id,_that.textKey);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String textKey)  $default,) {final _that = this;
switch (_that) {
case _ActionLabel():
return $default(_that.id,_that.textKey);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String textKey)?  $default,) {final _that = this;
switch (_that) {
case _ActionLabel() when $default != null:
return $default(_that.id,_that.textKey);case _:
  return null;

}
}

}

/// @nodoc


class _ActionLabel implements ActionLabel {
  const _ActionLabel({required this.id, required this.textKey});
  

@override final  String id;
@override final  String textKey;

/// Create a copy of ActionLabel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ActionLabelCopyWith<_ActionLabel> get copyWith => __$ActionLabelCopyWithImpl<_ActionLabel>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ActionLabel&&(identical(other.id, id) || other.id == id)&&(identical(other.textKey, textKey) || other.textKey == textKey));
}


@override
int get hashCode => Object.hash(runtimeType,id,textKey);

@override
String toString() {
  return 'ActionLabel(id: $id, textKey: $textKey)';
}


}

/// @nodoc
abstract mixin class _$ActionLabelCopyWith<$Res> implements $ActionLabelCopyWith<$Res> {
  factory _$ActionLabelCopyWith(_ActionLabel value, $Res Function(_ActionLabel) _then) = __$ActionLabelCopyWithImpl;
@override @useResult
$Res call({
 String id, String textKey
});




}
/// @nodoc
class __$ActionLabelCopyWithImpl<$Res>
    implements _$ActionLabelCopyWith<$Res> {
  __$ActionLabelCopyWithImpl(this._self, this._then);

  final _ActionLabel _self;
  final $Res Function(_ActionLabel) _then;

/// Create a copy of ActionLabel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? textKey = null,}) {
  return _then(_ActionLabel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,textKey: null == textKey ? _self.textKey : textKey // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$ActionRules {

/// How far the player reaches an object of the map.
 double get reachTiles;/// How far the player reaches an animal or the dog.
 double get animalReachTiles;/// Total opening of the cone in front of the player, in degrees.
 double get coneDegrees;/// How much nearer another object has to be to take the place of the
/// target.
 double get switchMarginTiles;/// Two distances that differ by less than this are a tie.
 double get tieTiles;/// Least time between two changes of the target.
 int get minSwitchMilliseconds;/// Radius of the footprint of an object that has no shape of its own.
 double get footprintRadiusTiles;/// Tilt of the joystick, from 0 to 1, under which the player does not turn.
 double get facingMinTilt;/// Side of the square that is kept for the button.
 double get holeDp;/// Diameter of the button.
 double get buttonDp;/// Time that the button takes to sink when it is pressed.
 int get pressMilliseconds;/// Time that the outline of the target blinks when the button is pressed.
 int get blinkMilliseconds;/// Thickness of the outline of the target.
 double get contourDp;/// Opacity of the button when there is no target.
 double get idleOpacity;/// What the button shows when there is no target.
 ActionLabel get useAction;/// The action of each kind of object that has one.
 List<ActionDefinition> get actions;
/// Create a copy of ActionRules
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ActionRulesCopyWith<ActionRules> get copyWith => _$ActionRulesCopyWithImpl<ActionRules>(this as ActionRules, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ActionRules&&(identical(other.reachTiles, reachTiles) || other.reachTiles == reachTiles)&&(identical(other.animalReachTiles, animalReachTiles) || other.animalReachTiles == animalReachTiles)&&(identical(other.coneDegrees, coneDegrees) || other.coneDegrees == coneDegrees)&&(identical(other.switchMarginTiles, switchMarginTiles) || other.switchMarginTiles == switchMarginTiles)&&(identical(other.tieTiles, tieTiles) || other.tieTiles == tieTiles)&&(identical(other.minSwitchMilliseconds, minSwitchMilliseconds) || other.minSwitchMilliseconds == minSwitchMilliseconds)&&(identical(other.footprintRadiusTiles, footprintRadiusTiles) || other.footprintRadiusTiles == footprintRadiusTiles)&&(identical(other.facingMinTilt, facingMinTilt) || other.facingMinTilt == facingMinTilt)&&(identical(other.holeDp, holeDp) || other.holeDp == holeDp)&&(identical(other.buttonDp, buttonDp) || other.buttonDp == buttonDp)&&(identical(other.pressMilliseconds, pressMilliseconds) || other.pressMilliseconds == pressMilliseconds)&&(identical(other.blinkMilliseconds, blinkMilliseconds) || other.blinkMilliseconds == blinkMilliseconds)&&(identical(other.contourDp, contourDp) || other.contourDp == contourDp)&&(identical(other.idleOpacity, idleOpacity) || other.idleOpacity == idleOpacity)&&(identical(other.useAction, useAction) || other.useAction == useAction)&&const DeepCollectionEquality().equals(other.actions, actions));
}


@override
int get hashCode => Object.hash(runtimeType,reachTiles,animalReachTiles,coneDegrees,switchMarginTiles,tieTiles,minSwitchMilliseconds,footprintRadiusTiles,facingMinTilt,holeDp,buttonDp,pressMilliseconds,blinkMilliseconds,contourDp,idleOpacity,useAction,const DeepCollectionEquality().hash(actions));

@override
String toString() {
  return 'ActionRules(reachTiles: $reachTiles, animalReachTiles: $animalReachTiles, coneDegrees: $coneDegrees, switchMarginTiles: $switchMarginTiles, tieTiles: $tieTiles, minSwitchMilliseconds: $minSwitchMilliseconds, footprintRadiusTiles: $footprintRadiusTiles, facingMinTilt: $facingMinTilt, holeDp: $holeDp, buttonDp: $buttonDp, pressMilliseconds: $pressMilliseconds, blinkMilliseconds: $blinkMilliseconds, contourDp: $contourDp, idleOpacity: $idleOpacity, useAction: $useAction, actions: $actions)';
}


}

/// @nodoc
abstract mixin class $ActionRulesCopyWith<$Res>  {
  factory $ActionRulesCopyWith(ActionRules value, $Res Function(ActionRules) _then) = _$ActionRulesCopyWithImpl;
@useResult
$Res call({
 double reachTiles, double animalReachTiles, double coneDegrees, double switchMarginTiles, double tieTiles, int minSwitchMilliseconds, double footprintRadiusTiles, double facingMinTilt, double holeDp, double buttonDp, int pressMilliseconds, int blinkMilliseconds, double contourDp, double idleOpacity, ActionLabel useAction, List<ActionDefinition> actions
});


$ActionLabelCopyWith<$Res> get useAction;

}
/// @nodoc
class _$ActionRulesCopyWithImpl<$Res>
    implements $ActionRulesCopyWith<$Res> {
  _$ActionRulesCopyWithImpl(this._self, this._then);

  final ActionRules _self;
  final $Res Function(ActionRules) _then;

/// Create a copy of ActionRules
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? reachTiles = null,Object? animalReachTiles = null,Object? coneDegrees = null,Object? switchMarginTiles = null,Object? tieTiles = null,Object? minSwitchMilliseconds = null,Object? footprintRadiusTiles = null,Object? facingMinTilt = null,Object? holeDp = null,Object? buttonDp = null,Object? pressMilliseconds = null,Object? blinkMilliseconds = null,Object? contourDp = null,Object? idleOpacity = null,Object? useAction = null,Object? actions = null,}) {
  return _then(_self.copyWith(
reachTiles: null == reachTiles ? _self.reachTiles : reachTiles // ignore: cast_nullable_to_non_nullable
as double,animalReachTiles: null == animalReachTiles ? _self.animalReachTiles : animalReachTiles // ignore: cast_nullable_to_non_nullable
as double,coneDegrees: null == coneDegrees ? _self.coneDegrees : coneDegrees // ignore: cast_nullable_to_non_nullable
as double,switchMarginTiles: null == switchMarginTiles ? _self.switchMarginTiles : switchMarginTiles // ignore: cast_nullable_to_non_nullable
as double,tieTiles: null == tieTiles ? _self.tieTiles : tieTiles // ignore: cast_nullable_to_non_nullable
as double,minSwitchMilliseconds: null == minSwitchMilliseconds ? _self.minSwitchMilliseconds : minSwitchMilliseconds // ignore: cast_nullable_to_non_nullable
as int,footprintRadiusTiles: null == footprintRadiusTiles ? _self.footprintRadiusTiles : footprintRadiusTiles // ignore: cast_nullable_to_non_nullable
as double,facingMinTilt: null == facingMinTilt ? _self.facingMinTilt : facingMinTilt // ignore: cast_nullable_to_non_nullable
as double,holeDp: null == holeDp ? _self.holeDp : holeDp // ignore: cast_nullable_to_non_nullable
as double,buttonDp: null == buttonDp ? _self.buttonDp : buttonDp // ignore: cast_nullable_to_non_nullable
as double,pressMilliseconds: null == pressMilliseconds ? _self.pressMilliseconds : pressMilliseconds // ignore: cast_nullable_to_non_nullable
as int,blinkMilliseconds: null == blinkMilliseconds ? _self.blinkMilliseconds : blinkMilliseconds // ignore: cast_nullable_to_non_nullable
as int,contourDp: null == contourDp ? _self.contourDp : contourDp // ignore: cast_nullable_to_non_nullable
as double,idleOpacity: null == idleOpacity ? _self.idleOpacity : idleOpacity // ignore: cast_nullable_to_non_nullable
as double,useAction: null == useAction ? _self.useAction : useAction // ignore: cast_nullable_to_non_nullable
as ActionLabel,actions: null == actions ? _self.actions : actions // ignore: cast_nullable_to_non_nullable
as List<ActionDefinition>,
  ));
}
/// Create a copy of ActionRules
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ActionLabelCopyWith<$Res> get useAction {
  
  return $ActionLabelCopyWith<$Res>(_self.useAction, (value) {
    return _then(_self.copyWith(useAction: value));
  });
}
}


/// Adds pattern-matching-related methods to [ActionRules].
extension ActionRulesPatterns on ActionRules {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ActionRules value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ActionRules() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ActionRules value)  $default,){
final _that = this;
switch (_that) {
case _ActionRules():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ActionRules value)?  $default,){
final _that = this;
switch (_that) {
case _ActionRules() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( double reachTiles,  double animalReachTiles,  double coneDegrees,  double switchMarginTiles,  double tieTiles,  int minSwitchMilliseconds,  double footprintRadiusTiles,  double facingMinTilt,  double holeDp,  double buttonDp,  int pressMilliseconds,  int blinkMilliseconds,  double contourDp,  double idleOpacity,  ActionLabel useAction,  List<ActionDefinition> actions)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ActionRules() when $default != null:
return $default(_that.reachTiles,_that.animalReachTiles,_that.coneDegrees,_that.switchMarginTiles,_that.tieTiles,_that.minSwitchMilliseconds,_that.footprintRadiusTiles,_that.facingMinTilt,_that.holeDp,_that.buttonDp,_that.pressMilliseconds,_that.blinkMilliseconds,_that.contourDp,_that.idleOpacity,_that.useAction,_that.actions);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( double reachTiles,  double animalReachTiles,  double coneDegrees,  double switchMarginTiles,  double tieTiles,  int minSwitchMilliseconds,  double footprintRadiusTiles,  double facingMinTilt,  double holeDp,  double buttonDp,  int pressMilliseconds,  int blinkMilliseconds,  double contourDp,  double idleOpacity,  ActionLabel useAction,  List<ActionDefinition> actions)  $default,) {final _that = this;
switch (_that) {
case _ActionRules():
return $default(_that.reachTiles,_that.animalReachTiles,_that.coneDegrees,_that.switchMarginTiles,_that.tieTiles,_that.minSwitchMilliseconds,_that.footprintRadiusTiles,_that.facingMinTilt,_that.holeDp,_that.buttonDp,_that.pressMilliseconds,_that.blinkMilliseconds,_that.contourDp,_that.idleOpacity,_that.useAction,_that.actions);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( double reachTiles,  double animalReachTiles,  double coneDegrees,  double switchMarginTiles,  double tieTiles,  int minSwitchMilliseconds,  double footprintRadiusTiles,  double facingMinTilt,  double holeDp,  double buttonDp,  int pressMilliseconds,  int blinkMilliseconds,  double contourDp,  double idleOpacity,  ActionLabel useAction,  List<ActionDefinition> actions)?  $default,) {final _that = this;
switch (_that) {
case _ActionRules() when $default != null:
return $default(_that.reachTiles,_that.animalReachTiles,_that.coneDegrees,_that.switchMarginTiles,_that.tieTiles,_that.minSwitchMilliseconds,_that.footprintRadiusTiles,_that.facingMinTilt,_that.holeDp,_that.buttonDp,_that.pressMilliseconds,_that.blinkMilliseconds,_that.contourDp,_that.idleOpacity,_that.useAction,_that.actions);case _:
  return null;

}
}

}

/// @nodoc


class _ActionRules extends ActionRules {
  const _ActionRules({required this.reachTiles, required this.animalReachTiles, required this.coneDegrees, required this.switchMarginTiles, required this.tieTiles, required this.minSwitchMilliseconds, required this.footprintRadiusTiles, required this.facingMinTilt, required this.holeDp, required this.buttonDp, required this.pressMilliseconds, required this.blinkMilliseconds, required this.contourDp, required this.idleOpacity, required this.useAction, required final  List<ActionDefinition> actions}): _actions = actions,super._();
  

/// How far the player reaches an object of the map.
@override final  double reachTiles;
/// How far the player reaches an animal or the dog.
@override final  double animalReachTiles;
/// Total opening of the cone in front of the player, in degrees.
@override final  double coneDegrees;
/// How much nearer another object has to be to take the place of the
/// target.
@override final  double switchMarginTiles;
/// Two distances that differ by less than this are a tie.
@override final  double tieTiles;
/// Least time between two changes of the target.
@override final  int minSwitchMilliseconds;
/// Radius of the footprint of an object that has no shape of its own.
@override final  double footprintRadiusTiles;
/// Tilt of the joystick, from 0 to 1, under which the player does not turn.
@override final  double facingMinTilt;
/// Side of the square that is kept for the button.
@override final  double holeDp;
/// Diameter of the button.
@override final  double buttonDp;
/// Time that the button takes to sink when it is pressed.
@override final  int pressMilliseconds;
/// Time that the outline of the target blinks when the button is pressed.
@override final  int blinkMilliseconds;
/// Thickness of the outline of the target.
@override final  double contourDp;
/// Opacity of the button when there is no target.
@override final  double idleOpacity;
/// What the button shows when there is no target.
@override final  ActionLabel useAction;
/// The action of each kind of object that has one.
 final  List<ActionDefinition> _actions;
/// The action of each kind of object that has one.
@override List<ActionDefinition> get actions {
  if (_actions is EqualUnmodifiableListView) return _actions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_actions);
}


/// Create a copy of ActionRules
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ActionRulesCopyWith<_ActionRules> get copyWith => __$ActionRulesCopyWithImpl<_ActionRules>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ActionRules&&(identical(other.reachTiles, reachTiles) || other.reachTiles == reachTiles)&&(identical(other.animalReachTiles, animalReachTiles) || other.animalReachTiles == animalReachTiles)&&(identical(other.coneDegrees, coneDegrees) || other.coneDegrees == coneDegrees)&&(identical(other.switchMarginTiles, switchMarginTiles) || other.switchMarginTiles == switchMarginTiles)&&(identical(other.tieTiles, tieTiles) || other.tieTiles == tieTiles)&&(identical(other.minSwitchMilliseconds, minSwitchMilliseconds) || other.minSwitchMilliseconds == minSwitchMilliseconds)&&(identical(other.footprintRadiusTiles, footprintRadiusTiles) || other.footprintRadiusTiles == footprintRadiusTiles)&&(identical(other.facingMinTilt, facingMinTilt) || other.facingMinTilt == facingMinTilt)&&(identical(other.holeDp, holeDp) || other.holeDp == holeDp)&&(identical(other.buttonDp, buttonDp) || other.buttonDp == buttonDp)&&(identical(other.pressMilliseconds, pressMilliseconds) || other.pressMilliseconds == pressMilliseconds)&&(identical(other.blinkMilliseconds, blinkMilliseconds) || other.blinkMilliseconds == blinkMilliseconds)&&(identical(other.contourDp, contourDp) || other.contourDp == contourDp)&&(identical(other.idleOpacity, idleOpacity) || other.idleOpacity == idleOpacity)&&(identical(other.useAction, useAction) || other.useAction == useAction)&&const DeepCollectionEquality().equals(other._actions, _actions));
}


@override
int get hashCode => Object.hash(runtimeType,reachTiles,animalReachTiles,coneDegrees,switchMarginTiles,tieTiles,minSwitchMilliseconds,footprintRadiusTiles,facingMinTilt,holeDp,buttonDp,pressMilliseconds,blinkMilliseconds,contourDp,idleOpacity,useAction,const DeepCollectionEquality().hash(_actions));

@override
String toString() {
  return 'ActionRules(reachTiles: $reachTiles, animalReachTiles: $animalReachTiles, coneDegrees: $coneDegrees, switchMarginTiles: $switchMarginTiles, tieTiles: $tieTiles, minSwitchMilliseconds: $minSwitchMilliseconds, footprintRadiusTiles: $footprintRadiusTiles, facingMinTilt: $facingMinTilt, holeDp: $holeDp, buttonDp: $buttonDp, pressMilliseconds: $pressMilliseconds, blinkMilliseconds: $blinkMilliseconds, contourDp: $contourDp, idleOpacity: $idleOpacity, useAction: $useAction, actions: $actions)';
}


}

/// @nodoc
abstract mixin class _$ActionRulesCopyWith<$Res> implements $ActionRulesCopyWith<$Res> {
  factory _$ActionRulesCopyWith(_ActionRules value, $Res Function(_ActionRules) _then) = __$ActionRulesCopyWithImpl;
@override @useResult
$Res call({
 double reachTiles, double animalReachTiles, double coneDegrees, double switchMarginTiles, double tieTiles, int minSwitchMilliseconds, double footprintRadiusTiles, double facingMinTilt, double holeDp, double buttonDp, int pressMilliseconds, int blinkMilliseconds, double contourDp, double idleOpacity, ActionLabel useAction, List<ActionDefinition> actions
});


@override $ActionLabelCopyWith<$Res> get useAction;

}
/// @nodoc
class __$ActionRulesCopyWithImpl<$Res>
    implements _$ActionRulesCopyWith<$Res> {
  __$ActionRulesCopyWithImpl(this._self, this._then);

  final _ActionRules _self;
  final $Res Function(_ActionRules) _then;

/// Create a copy of ActionRules
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? reachTiles = null,Object? animalReachTiles = null,Object? coneDegrees = null,Object? switchMarginTiles = null,Object? tieTiles = null,Object? minSwitchMilliseconds = null,Object? footprintRadiusTiles = null,Object? facingMinTilt = null,Object? holeDp = null,Object? buttonDp = null,Object? pressMilliseconds = null,Object? blinkMilliseconds = null,Object? contourDp = null,Object? idleOpacity = null,Object? useAction = null,Object? actions = null,}) {
  return _then(_ActionRules(
reachTiles: null == reachTiles ? _self.reachTiles : reachTiles // ignore: cast_nullable_to_non_nullable
as double,animalReachTiles: null == animalReachTiles ? _self.animalReachTiles : animalReachTiles // ignore: cast_nullable_to_non_nullable
as double,coneDegrees: null == coneDegrees ? _self.coneDegrees : coneDegrees // ignore: cast_nullable_to_non_nullable
as double,switchMarginTiles: null == switchMarginTiles ? _self.switchMarginTiles : switchMarginTiles // ignore: cast_nullable_to_non_nullable
as double,tieTiles: null == tieTiles ? _self.tieTiles : tieTiles // ignore: cast_nullable_to_non_nullable
as double,minSwitchMilliseconds: null == minSwitchMilliseconds ? _self.minSwitchMilliseconds : minSwitchMilliseconds // ignore: cast_nullable_to_non_nullable
as int,footprintRadiusTiles: null == footprintRadiusTiles ? _self.footprintRadiusTiles : footprintRadiusTiles // ignore: cast_nullable_to_non_nullable
as double,facingMinTilt: null == facingMinTilt ? _self.facingMinTilt : facingMinTilt // ignore: cast_nullable_to_non_nullable
as double,holeDp: null == holeDp ? _self.holeDp : holeDp // ignore: cast_nullable_to_non_nullable
as double,buttonDp: null == buttonDp ? _self.buttonDp : buttonDp // ignore: cast_nullable_to_non_nullable
as double,pressMilliseconds: null == pressMilliseconds ? _self.pressMilliseconds : pressMilliseconds // ignore: cast_nullable_to_non_nullable
as int,blinkMilliseconds: null == blinkMilliseconds ? _self.blinkMilliseconds : blinkMilliseconds // ignore: cast_nullable_to_non_nullable
as int,contourDp: null == contourDp ? _self.contourDp : contourDp // ignore: cast_nullable_to_non_nullable
as double,idleOpacity: null == idleOpacity ? _self.idleOpacity : idleOpacity // ignore: cast_nullable_to_non_nullable
as double,useAction: null == useAction ? _self.useAction : useAction // ignore: cast_nullable_to_non_nullable
as ActionLabel,actions: null == actions ? _self._actions : actions // ignore: cast_nullable_to_non_nullable
as List<ActionDefinition>,
  ));
}

/// Create a copy of ActionRules
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ActionLabelCopyWith<$Res> get useAction {
  
  return $ActionLabelCopyWith<$Res>(_self.useAction, (value) {
    return _then(_self.copyWith(useAction: value));
  });
}
}

// dart format on
