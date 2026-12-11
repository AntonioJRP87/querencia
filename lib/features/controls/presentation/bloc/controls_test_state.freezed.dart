// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'controls_test_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ControlsTestState {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ControlsTestState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'ControlsTestState()';
}


}

/// @nodoc
class $ControlsTestStateCopyWith<$Res>  {
$ControlsTestStateCopyWith(ControlsTestState _, $Res Function(ControlsTestState) __);
}


/// Adds pattern-matching-related methods to [ControlsTestState].
extension ControlsTestStatePatterns on ControlsTestState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( ControlsTestLoading value)?  loading,TResult Function( ControlsTestReady value)?  ready,TResult Function( ControlsTestFailed value)?  failed,required TResult orElse(),}){
final _that = this;
switch (_that) {
case ControlsTestLoading() when loading != null:
return loading(_that);case ControlsTestReady() when ready != null:
return ready(_that);case ControlsTestFailed() when failed != null:
return failed(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( ControlsTestLoading value)  loading,required TResult Function( ControlsTestReady value)  ready,required TResult Function( ControlsTestFailed value)  failed,}){
final _that = this;
switch (_that) {
case ControlsTestLoading():
return loading(_that);case ControlsTestReady():
return ready(_that);case ControlsTestFailed():
return failed(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( ControlsTestLoading value)?  loading,TResult? Function( ControlsTestReady value)?  ready,TResult? Function( ControlsTestFailed value)?  failed,}){
final _that = this;
switch (_that) {
case ControlsTestLoading() when loading != null:
return loading(_that);case ControlsTestReady() when ready != null:
return ready(_that);case ControlsTestFailed() when failed != null:
return failed(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( bool slow)?  loading,TResult Function( ControlsSetup setup,  JoystickSide side,  ArtBundle? art,  WorldSceneSetup? scene,  int hens,  WorldTimeInputs? worldTime)?  ready,TResult Function( Failure failure)?  failed,required TResult orElse(),}) {final _that = this;
switch (_that) {
case ControlsTestLoading() when loading != null:
return loading(_that.slow);case ControlsTestReady() when ready != null:
return ready(_that.setup,_that.side,_that.art,_that.scene,_that.hens,_that.worldTime);case ControlsTestFailed() when failed != null:
return failed(_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( bool slow)  loading,required TResult Function( ControlsSetup setup,  JoystickSide side,  ArtBundle? art,  WorldSceneSetup? scene,  int hens,  WorldTimeInputs? worldTime)  ready,required TResult Function( Failure failure)  failed,}) {final _that = this;
switch (_that) {
case ControlsTestLoading():
return loading(_that.slow);case ControlsTestReady():
return ready(_that.setup,_that.side,_that.art,_that.scene,_that.hens,_that.worldTime);case ControlsTestFailed():
return failed(_that.failure);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( bool slow)?  loading,TResult? Function( ControlsSetup setup,  JoystickSide side,  ArtBundle? art,  WorldSceneSetup? scene,  int hens,  WorldTimeInputs? worldTime)?  ready,TResult? Function( Failure failure)?  failed,}) {final _that = this;
switch (_that) {
case ControlsTestLoading() when loading != null:
return loading(_that.slow);case ControlsTestReady() when ready != null:
return ready(_that.setup,_that.side,_that.art,_that.scene,_that.hens,_that.worldTime);case ControlsTestFailed() when failed != null:
return failed(_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class ControlsTestLoading implements ControlsTestState {
  const ControlsTestLoading({this.slow = false});
  

@JsonKey() final  bool slow;

/// Create a copy of ControlsTestState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ControlsTestLoadingCopyWith<ControlsTestLoading> get copyWith => _$ControlsTestLoadingCopyWithImpl<ControlsTestLoading>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ControlsTestLoading&&(identical(other.slow, slow) || other.slow == slow));
}


@override
int get hashCode => Object.hash(runtimeType,slow);

@override
String toString() {
  return 'ControlsTestState.loading(slow: $slow)';
}


}

/// @nodoc
abstract mixin class $ControlsTestLoadingCopyWith<$Res> implements $ControlsTestStateCopyWith<$Res> {
  factory $ControlsTestLoadingCopyWith(ControlsTestLoading value, $Res Function(ControlsTestLoading) _then) = _$ControlsTestLoadingCopyWithImpl;
@useResult
$Res call({
 bool slow
});




}
/// @nodoc
class _$ControlsTestLoadingCopyWithImpl<$Res>
    implements $ControlsTestLoadingCopyWith<$Res> {
  _$ControlsTestLoadingCopyWithImpl(this._self, this._then);

  final ControlsTestLoading _self;
  final $Res Function(ControlsTestLoading) _then;

/// Create a copy of ControlsTestState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? slow = null,}) {
  return _then(ControlsTestLoading(
slow: null == slow ? _self.slow : slow // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class ControlsTestReady implements ControlsTestState {
  const ControlsTestReady(this.setup, this.side, {this.art, this.scene, this.hens = 0, this.worldTime});
  

 final  ControlsSetup setup;
 final  JoystickSide side;
 final  ArtBundle? art;
 final  WorldSceneSetup? scene;
@JsonKey() final  int hens;
 final  WorldTimeInputs? worldTime;

/// Create a copy of ControlsTestState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ControlsTestReadyCopyWith<ControlsTestReady> get copyWith => _$ControlsTestReadyCopyWithImpl<ControlsTestReady>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ControlsTestReady&&(identical(other.setup, setup) || other.setup == setup)&&(identical(other.side, side) || other.side == side)&&(identical(other.art, art) || other.art == art)&&(identical(other.scene, scene) || other.scene == scene)&&(identical(other.hens, hens) || other.hens == hens)&&(identical(other.worldTime, worldTime) || other.worldTime == worldTime));
}


@override
int get hashCode => Object.hash(runtimeType,setup,side,art,scene,hens,worldTime);

@override
String toString() {
  return 'ControlsTestState.ready(setup: $setup, side: $side, art: $art, scene: $scene, hens: $hens, worldTime: $worldTime)';
}


}

/// @nodoc
abstract mixin class $ControlsTestReadyCopyWith<$Res> implements $ControlsTestStateCopyWith<$Res> {
  factory $ControlsTestReadyCopyWith(ControlsTestReady value, $Res Function(ControlsTestReady) _then) = _$ControlsTestReadyCopyWithImpl;
@useResult
$Res call({
 ControlsSetup setup, JoystickSide side, ArtBundle? art, WorldSceneSetup? scene, int hens, WorldTimeInputs? worldTime
});


$ControlsSetupCopyWith<$Res> get setup;

}
/// @nodoc
class _$ControlsTestReadyCopyWithImpl<$Res>
    implements $ControlsTestReadyCopyWith<$Res> {
  _$ControlsTestReadyCopyWithImpl(this._self, this._then);

  final ControlsTestReady _self;
  final $Res Function(ControlsTestReady) _then;

/// Create a copy of ControlsTestState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? setup = null,Object? side = null,Object? art = freezed,Object? scene = freezed,Object? hens = null,Object? worldTime = freezed,}) {
  return _then(ControlsTestReady(
null == setup ? _self.setup : setup // ignore: cast_nullable_to_non_nullable
as ControlsSetup,null == side ? _self.side : side // ignore: cast_nullable_to_non_nullable
as JoystickSide,art: freezed == art ? _self.art : art // ignore: cast_nullable_to_non_nullable
as ArtBundle?,scene: freezed == scene ? _self.scene : scene // ignore: cast_nullable_to_non_nullable
as WorldSceneSetup?,hens: null == hens ? _self.hens : hens // ignore: cast_nullable_to_non_nullable
as int,worldTime: freezed == worldTime ? _self.worldTime : worldTime // ignore: cast_nullable_to_non_nullable
as WorldTimeInputs?,
  ));
}

/// Create a copy of ControlsTestState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ControlsSetupCopyWith<$Res> get setup {
  
  return $ControlsSetupCopyWith<$Res>(_self.setup, (value) {
    return _then(_self.copyWith(setup: value));
  });
}
}

/// @nodoc


class ControlsTestFailed implements ControlsTestState {
  const ControlsTestFailed(this.failure);
  

 final  Failure failure;

/// Create a copy of ControlsTestState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ControlsTestFailedCopyWith<ControlsTestFailed> get copyWith => _$ControlsTestFailedCopyWithImpl<ControlsTestFailed>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ControlsTestFailed&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode => Object.hash(runtimeType,failure);

@override
String toString() {
  return 'ControlsTestState.failed(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $ControlsTestFailedCopyWith<$Res> implements $ControlsTestStateCopyWith<$Res> {
  factory $ControlsTestFailedCopyWith(ControlsTestFailed value, $Res Function(ControlsTestFailed) _then) = _$ControlsTestFailedCopyWithImpl;
@useResult
$Res call({
 Failure failure
});




}
/// @nodoc
class _$ControlsTestFailedCopyWithImpl<$Res>
    implements $ControlsTestFailedCopyWith<$Res> {
  _$ControlsTestFailedCopyWithImpl(this._self, this._then);

  final ControlsTestFailed _self;
  final $Res Function(ControlsTestFailed) _then;

/// Create a copy of ControlsTestState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(ControlsTestFailed(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure,
  ));
}


}

// dart format on
