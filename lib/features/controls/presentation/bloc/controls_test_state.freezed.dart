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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( ControlsSetup setup,  JoystickSide side)?  ready,TResult Function( Failure failure)?  failed,required TResult orElse(),}) {final _that = this;
switch (_that) {
case ControlsTestLoading() when loading != null:
return loading();case ControlsTestReady() when ready != null:
return ready(_that.setup,_that.side);case ControlsTestFailed() when failed != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( ControlsSetup setup,  JoystickSide side)  ready,required TResult Function( Failure failure)  failed,}) {final _that = this;
switch (_that) {
case ControlsTestLoading():
return loading();case ControlsTestReady():
return ready(_that.setup,_that.side);case ControlsTestFailed():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( ControlsSetup setup,  JoystickSide side)?  ready,TResult? Function( Failure failure)?  failed,}) {final _that = this;
switch (_that) {
case ControlsTestLoading() when loading != null:
return loading();case ControlsTestReady() when ready != null:
return ready(_that.setup,_that.side);case ControlsTestFailed() when failed != null:
return failed(_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class ControlsTestLoading implements ControlsTestState {
  const ControlsTestLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ControlsTestLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'ControlsTestState.loading()';
}


}




/// @nodoc


class ControlsTestReady implements ControlsTestState {
  const ControlsTestReady(this.setup, this.side);
  

 final  ControlsSetup setup;
 final  JoystickSide side;

/// Create a copy of ControlsTestState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ControlsTestReadyCopyWith<ControlsTestReady> get copyWith => _$ControlsTestReadyCopyWithImpl<ControlsTestReady>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ControlsTestReady&&(identical(other.setup, setup) || other.setup == setup)&&(identical(other.side, side) || other.side == side));
}


@override
int get hashCode => Object.hash(runtimeType,setup,side);

@override
String toString() {
  return 'ControlsTestState.ready(setup: $setup, side: $side)';
}


}

/// @nodoc
abstract mixin class $ControlsTestReadyCopyWith<$Res> implements $ControlsTestStateCopyWith<$Res> {
  factory $ControlsTestReadyCopyWith(ControlsTestReady value, $Res Function(ControlsTestReady) _then) = _$ControlsTestReadyCopyWithImpl;
@useResult
$Res call({
 ControlsSetup setup, JoystickSide side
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
@pragma('vm:prefer-inline') $Res call({Object? setup = null,Object? side = null,}) {
  return _then(ControlsTestReady(
null == setup ? _self.setup : setup // ignore: cast_nullable_to_non_nullable
as ControlsSetup,null == side ? _self.side : side // ignore: cast_nullable_to_non_nullable
as JoystickSide,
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
