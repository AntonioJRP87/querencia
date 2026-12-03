// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'startup_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StartupState {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StartupState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'StartupState()';
}


}

/// @nodoc
class $StartupStateCopyWith<$Res>  {
$StartupStateCopyWith(StartupState _, $Res Function(StartupState) __);
}


/// Adds pattern-matching-related methods to [StartupState].
extension StartupStatePatterns on StartupState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( StartupInProgress value)?  inProgress,TResult Function( StartupReady value)?  ready,TResult Function( StartupFailed value)?  failed,required TResult orElse(),}){
final _that = this;
switch (_that) {
case StartupInProgress() when inProgress != null:
return inProgress(_that);case StartupReady() when ready != null:
return ready(_that);case StartupFailed() when failed != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( StartupInProgress value)  inProgress,required TResult Function( StartupReady value)  ready,required TResult Function( StartupFailed value)  failed,}){
final _that = this;
switch (_that) {
case StartupInProgress():
return inProgress(_that);case StartupReady():
return ready(_that);case StartupFailed():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( StartupInProgress value)?  inProgress,TResult? Function( StartupReady value)?  ready,TResult? Function( StartupFailed value)?  failed,}){
final _that = this;
switch (_that) {
case StartupInProgress() when inProgress != null:
return inProgress(_that);case StartupReady() when ready != null:
return ready(_that);case StartupFailed() when failed != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  inProgress,TResult Function( CatchUp catchUp)?  ready,TResult Function( Failure failure)?  failed,required TResult orElse(),}) {final _that = this;
switch (_that) {
case StartupInProgress() when inProgress != null:
return inProgress();case StartupReady() when ready != null:
return ready(_that.catchUp);case StartupFailed() when failed != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  inProgress,required TResult Function( CatchUp catchUp)  ready,required TResult Function( Failure failure)  failed,}) {final _that = this;
switch (_that) {
case StartupInProgress():
return inProgress();case StartupReady():
return ready(_that.catchUp);case StartupFailed():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  inProgress,TResult? Function( CatchUp catchUp)?  ready,TResult? Function( Failure failure)?  failed,}) {final _that = this;
switch (_that) {
case StartupInProgress() when inProgress != null:
return inProgress();case StartupReady() when ready != null:
return ready(_that.catchUp);case StartupFailed() when failed != null:
return failed(_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class StartupInProgress implements StartupState {
  const StartupInProgress();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StartupInProgress);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'StartupState.inProgress()';
}


}




/// @nodoc


class StartupReady implements StartupState {
  const StartupReady(this.catchUp);
  

 final  CatchUp catchUp;

/// Create a copy of StartupState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StartupReadyCopyWith<StartupReady> get copyWith => _$StartupReadyCopyWithImpl<StartupReady>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StartupReady&&(identical(other.catchUp, catchUp) || other.catchUp == catchUp));
}


@override
int get hashCode => Object.hash(runtimeType,catchUp);

@override
String toString() {
  return 'StartupState.ready(catchUp: $catchUp)';
}


}

/// @nodoc
abstract mixin class $StartupReadyCopyWith<$Res> implements $StartupStateCopyWith<$Res> {
  factory $StartupReadyCopyWith(StartupReady value, $Res Function(StartupReady) _then) = _$StartupReadyCopyWithImpl;
@useResult
$Res call({
 CatchUp catchUp
});


$CatchUpCopyWith<$Res> get catchUp;

}
/// @nodoc
class _$StartupReadyCopyWithImpl<$Res>
    implements $StartupReadyCopyWith<$Res> {
  _$StartupReadyCopyWithImpl(this._self, this._then);

  final StartupReady _self;
  final $Res Function(StartupReady) _then;

/// Create a copy of StartupState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? catchUp = null,}) {
  return _then(StartupReady(
null == catchUp ? _self.catchUp : catchUp // ignore: cast_nullable_to_non_nullable
as CatchUp,
  ));
}

/// Create a copy of StartupState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CatchUpCopyWith<$Res> get catchUp {
  
  return $CatchUpCopyWith<$Res>(_self.catchUp, (value) {
    return _then(_self.copyWith(catchUp: value));
  });
}
}

/// @nodoc


class StartupFailed implements StartupState {
  const StartupFailed(this.failure);
  

 final  Failure failure;

/// Create a copy of StartupState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StartupFailedCopyWith<StartupFailed> get copyWith => _$StartupFailedCopyWithImpl<StartupFailed>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StartupFailed&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode => Object.hash(runtimeType,failure);

@override
String toString() {
  return 'StartupState.failed(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $StartupFailedCopyWith<$Res> implements $StartupStateCopyWith<$Res> {
  factory $StartupFailedCopyWith(StartupFailed value, $Res Function(StartupFailed) _then) = _$StartupFailedCopyWithImpl;
@useResult
$Res call({
 Failure failure
});




}
/// @nodoc
class _$StartupFailedCopyWithImpl<$Res>
    implements $StartupFailedCopyWith<$Res> {
  _$StartupFailedCopyWithImpl(this._self, this._then);

  final StartupFailed _self;
  final $Res Function(StartupFailed) _then;

/// Create a copy of StartupState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(StartupFailed(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure,
  ));
}


}

// dart format on
