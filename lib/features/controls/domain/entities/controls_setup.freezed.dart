// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'controls_setup.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ControlsSetup {

 WorldMap get map; ControlsRules get controls; CameraRules get camera; ActionRules get action;
/// Create a copy of ControlsSetup
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ControlsSetupCopyWith<ControlsSetup> get copyWith => _$ControlsSetupCopyWithImpl<ControlsSetup>(this as ControlsSetup, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ControlsSetup&&(identical(other.map, map) || other.map == map)&&(identical(other.controls, controls) || other.controls == controls)&&(identical(other.camera, camera) || other.camera == camera)&&(identical(other.action, action) || other.action == action));
}


@override
int get hashCode => Object.hash(runtimeType,map,controls,camera,action);

@override
String toString() {
  return 'ControlsSetup(map: $map, controls: $controls, camera: $camera, action: $action)';
}


}

/// @nodoc
abstract mixin class $ControlsSetupCopyWith<$Res>  {
  factory $ControlsSetupCopyWith(ControlsSetup value, $Res Function(ControlsSetup) _then) = _$ControlsSetupCopyWithImpl;
@useResult
$Res call({
 WorldMap map, ControlsRules controls, CameraRules camera, ActionRules action
});


$WorldMapCopyWith<$Res> get map;$ControlsRulesCopyWith<$Res> get controls;$CameraRulesCopyWith<$Res> get camera;$ActionRulesCopyWith<$Res> get action;

}
/// @nodoc
class _$ControlsSetupCopyWithImpl<$Res>
    implements $ControlsSetupCopyWith<$Res> {
  _$ControlsSetupCopyWithImpl(this._self, this._then);

  final ControlsSetup _self;
  final $Res Function(ControlsSetup) _then;

/// Create a copy of ControlsSetup
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? map = null,Object? controls = null,Object? camera = null,Object? action = null,}) {
  return _then(_self.copyWith(
map: null == map ? _self.map : map // ignore: cast_nullable_to_non_nullable
as WorldMap,controls: null == controls ? _self.controls : controls // ignore: cast_nullable_to_non_nullable
as ControlsRules,camera: null == camera ? _self.camera : camera // ignore: cast_nullable_to_non_nullable
as CameraRules,action: null == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as ActionRules,
  ));
}
/// Create a copy of ControlsSetup
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WorldMapCopyWith<$Res> get map {
  
  return $WorldMapCopyWith<$Res>(_self.map, (value) {
    return _then(_self.copyWith(map: value));
  });
}/// Create a copy of ControlsSetup
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ControlsRulesCopyWith<$Res> get controls {
  
  return $ControlsRulesCopyWith<$Res>(_self.controls, (value) {
    return _then(_self.copyWith(controls: value));
  });
}/// Create a copy of ControlsSetup
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CameraRulesCopyWith<$Res> get camera {
  
  return $CameraRulesCopyWith<$Res>(_self.camera, (value) {
    return _then(_self.copyWith(camera: value));
  });
}/// Create a copy of ControlsSetup
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ActionRulesCopyWith<$Res> get action {
  
  return $ActionRulesCopyWith<$Res>(_self.action, (value) {
    return _then(_self.copyWith(action: value));
  });
}
}


/// Adds pattern-matching-related methods to [ControlsSetup].
extension ControlsSetupPatterns on ControlsSetup {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ControlsSetup value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ControlsSetup() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ControlsSetup value)  $default,){
final _that = this;
switch (_that) {
case _ControlsSetup():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ControlsSetup value)?  $default,){
final _that = this;
switch (_that) {
case _ControlsSetup() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( WorldMap map,  ControlsRules controls,  CameraRules camera,  ActionRules action)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ControlsSetup() when $default != null:
return $default(_that.map,_that.controls,_that.camera,_that.action);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( WorldMap map,  ControlsRules controls,  CameraRules camera,  ActionRules action)  $default,) {final _that = this;
switch (_that) {
case _ControlsSetup():
return $default(_that.map,_that.controls,_that.camera,_that.action);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( WorldMap map,  ControlsRules controls,  CameraRules camera,  ActionRules action)?  $default,) {final _that = this;
switch (_that) {
case _ControlsSetup() when $default != null:
return $default(_that.map,_that.controls,_that.camera,_that.action);case _:
  return null;

}
}

}

/// @nodoc


class _ControlsSetup implements ControlsSetup {
  const _ControlsSetup({required this.map, required this.controls, required this.camera, required this.action});
  

@override final  WorldMap map;
@override final  ControlsRules controls;
@override final  CameraRules camera;
@override final  ActionRules action;

/// Create a copy of ControlsSetup
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ControlsSetupCopyWith<_ControlsSetup> get copyWith => __$ControlsSetupCopyWithImpl<_ControlsSetup>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ControlsSetup&&(identical(other.map, map) || other.map == map)&&(identical(other.controls, controls) || other.controls == controls)&&(identical(other.camera, camera) || other.camera == camera)&&(identical(other.action, action) || other.action == action));
}


@override
int get hashCode => Object.hash(runtimeType,map,controls,camera,action);

@override
String toString() {
  return 'ControlsSetup(map: $map, controls: $controls, camera: $camera, action: $action)';
}


}

/// @nodoc
abstract mixin class _$ControlsSetupCopyWith<$Res> implements $ControlsSetupCopyWith<$Res> {
  factory _$ControlsSetupCopyWith(_ControlsSetup value, $Res Function(_ControlsSetup) _then) = __$ControlsSetupCopyWithImpl;
@override @useResult
$Res call({
 WorldMap map, ControlsRules controls, CameraRules camera, ActionRules action
});


@override $WorldMapCopyWith<$Res> get map;@override $ControlsRulesCopyWith<$Res> get controls;@override $CameraRulesCopyWith<$Res> get camera;@override $ActionRulesCopyWith<$Res> get action;

}
/// @nodoc
class __$ControlsSetupCopyWithImpl<$Res>
    implements _$ControlsSetupCopyWith<$Res> {
  __$ControlsSetupCopyWithImpl(this._self, this._then);

  final _ControlsSetup _self;
  final $Res Function(_ControlsSetup) _then;

/// Create a copy of ControlsSetup
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? map = null,Object? controls = null,Object? camera = null,Object? action = null,}) {
  return _then(_ControlsSetup(
map: null == map ? _self.map : map // ignore: cast_nullable_to_non_nullable
as WorldMap,controls: null == controls ? _self.controls : controls // ignore: cast_nullable_to_non_nullable
as ControlsRules,camera: null == camera ? _self.camera : camera // ignore: cast_nullable_to_non_nullable
as CameraRules,action: null == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as ActionRules,
  ));
}

/// Create a copy of ControlsSetup
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WorldMapCopyWith<$Res> get map {
  
  return $WorldMapCopyWith<$Res>(_self.map, (value) {
    return _then(_self.copyWith(map: value));
  });
}/// Create a copy of ControlsSetup
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ControlsRulesCopyWith<$Res> get controls {
  
  return $ControlsRulesCopyWith<$Res>(_self.controls, (value) {
    return _then(_self.copyWith(controls: value));
  });
}/// Create a copy of ControlsSetup
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CameraRulesCopyWith<$Res> get camera {
  
  return $CameraRulesCopyWith<$Res>(_self.camera, (value) {
    return _then(_self.copyWith(camera: value));
  });
}/// Create a copy of ControlsSetup
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ActionRulesCopyWith<$Res> get action {
  
  return $ActionRulesCopyWith<$Res>(_self.action, (value) {
    return _then(_self.copyWith(action: value));
  });
}
}

// dart format on
