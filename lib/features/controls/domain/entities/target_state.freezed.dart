// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'target_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TargetState {

 Duration get sinceChange; String? get currentId;
/// Create a copy of TargetState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TargetStateCopyWith<TargetState> get copyWith => _$TargetStateCopyWithImpl<TargetState>(this as TargetState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TargetState&&(identical(other.sinceChange, sinceChange) || other.sinceChange == sinceChange)&&(identical(other.currentId, currentId) || other.currentId == currentId));
}


@override
int get hashCode => Object.hash(runtimeType,sinceChange,currentId);

@override
String toString() {
  return 'TargetState(sinceChange: $sinceChange, currentId: $currentId)';
}


}

/// @nodoc
abstract mixin class $TargetStateCopyWith<$Res>  {
  factory $TargetStateCopyWith(TargetState value, $Res Function(TargetState) _then) = _$TargetStateCopyWithImpl;
@useResult
$Res call({
 Duration sinceChange, String? currentId
});




}
/// @nodoc
class _$TargetStateCopyWithImpl<$Res>
    implements $TargetStateCopyWith<$Res> {
  _$TargetStateCopyWithImpl(this._self, this._then);

  final TargetState _self;
  final $Res Function(TargetState) _then;

/// Create a copy of TargetState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? sinceChange = null,Object? currentId = freezed,}) {
  return _then(_self.copyWith(
sinceChange: null == sinceChange ? _self.sinceChange : sinceChange // ignore: cast_nullable_to_non_nullable
as Duration,currentId: freezed == currentId ? _self.currentId : currentId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [TargetState].
extension TargetStatePatterns on TargetState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TargetState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TargetState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TargetState value)  $default,){
final _that = this;
switch (_that) {
case _TargetState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TargetState value)?  $default,){
final _that = this;
switch (_that) {
case _TargetState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Duration sinceChange,  String? currentId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TargetState() when $default != null:
return $default(_that.sinceChange,_that.currentId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Duration sinceChange,  String? currentId)  $default,) {final _that = this;
switch (_that) {
case _TargetState():
return $default(_that.sinceChange,_that.currentId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Duration sinceChange,  String? currentId)?  $default,) {final _that = this;
switch (_that) {
case _TargetState() when $default != null:
return $default(_that.sinceChange,_that.currentId);case _:
  return null;

}
}

}

/// @nodoc


class _TargetState extends TargetState {
  const _TargetState({required this.sinceChange, this.currentId}): super._();
  

@override final  Duration sinceChange;
@override final  String? currentId;

/// Create a copy of TargetState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TargetStateCopyWith<_TargetState> get copyWith => __$TargetStateCopyWithImpl<_TargetState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TargetState&&(identical(other.sinceChange, sinceChange) || other.sinceChange == sinceChange)&&(identical(other.currentId, currentId) || other.currentId == currentId));
}


@override
int get hashCode => Object.hash(runtimeType,sinceChange,currentId);

@override
String toString() {
  return 'TargetState(sinceChange: $sinceChange, currentId: $currentId)';
}


}

/// @nodoc
abstract mixin class _$TargetStateCopyWith<$Res> implements $TargetStateCopyWith<$Res> {
  factory _$TargetStateCopyWith(_TargetState value, $Res Function(_TargetState) _then) = __$TargetStateCopyWithImpl;
@override @useResult
$Res call({
 Duration sinceChange, String? currentId
});




}
/// @nodoc
class __$TargetStateCopyWithImpl<$Res>
    implements _$TargetStateCopyWith<$Res> {
  __$TargetStateCopyWithImpl(this._self, this._then);

  final _TargetState _self;
  final $Res Function(_TargetState) _then;

/// Create a copy of TargetState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? sinceChange = null,Object? currentId = freezed,}) {
  return _then(_TargetState(
sinceChange: null == sinceChange ? _self.sinceChange : sinceChange // ignore: cast_nullable_to_non_nullable
as Duration,currentId: freezed == currentId ? _self.currentId : currentId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$ActionTargetResult {

 TargetState get state; ActionCandidate? get target;
/// Create a copy of ActionTargetResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ActionTargetResultCopyWith<ActionTargetResult> get copyWith => _$ActionTargetResultCopyWithImpl<ActionTargetResult>(this as ActionTargetResult, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ActionTargetResult&&(identical(other.state, state) || other.state == state)&&(identical(other.target, target) || other.target == target));
}


@override
int get hashCode => Object.hash(runtimeType,state,target);

@override
String toString() {
  return 'ActionTargetResult(state: $state, target: $target)';
}


}

/// @nodoc
abstract mixin class $ActionTargetResultCopyWith<$Res>  {
  factory $ActionTargetResultCopyWith(ActionTargetResult value, $Res Function(ActionTargetResult) _then) = _$ActionTargetResultCopyWithImpl;
@useResult
$Res call({
 TargetState state, ActionCandidate? target
});


$TargetStateCopyWith<$Res> get state;$ActionCandidateCopyWith<$Res>? get target;

}
/// @nodoc
class _$ActionTargetResultCopyWithImpl<$Res>
    implements $ActionTargetResultCopyWith<$Res> {
  _$ActionTargetResultCopyWithImpl(this._self, this._then);

  final ActionTargetResult _self;
  final $Res Function(ActionTargetResult) _then;

/// Create a copy of ActionTargetResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? state = null,Object? target = freezed,}) {
  return _then(_self.copyWith(
state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as TargetState,target: freezed == target ? _self.target : target // ignore: cast_nullable_to_non_nullable
as ActionCandidate?,
  ));
}
/// Create a copy of ActionTargetResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TargetStateCopyWith<$Res> get state {
  
  return $TargetStateCopyWith<$Res>(_self.state, (value) {
    return _then(_self.copyWith(state: value));
  });
}/// Create a copy of ActionTargetResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ActionCandidateCopyWith<$Res>? get target {
    if (_self.target == null) {
    return null;
  }

  return $ActionCandidateCopyWith<$Res>(_self.target!, (value) {
    return _then(_self.copyWith(target: value));
  });
}
}


/// Adds pattern-matching-related methods to [ActionTargetResult].
extension ActionTargetResultPatterns on ActionTargetResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ActionTargetResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ActionTargetResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ActionTargetResult value)  $default,){
final _that = this;
switch (_that) {
case _ActionTargetResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ActionTargetResult value)?  $default,){
final _that = this;
switch (_that) {
case _ActionTargetResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( TargetState state,  ActionCandidate? target)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ActionTargetResult() when $default != null:
return $default(_that.state,_that.target);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( TargetState state,  ActionCandidate? target)  $default,) {final _that = this;
switch (_that) {
case _ActionTargetResult():
return $default(_that.state,_that.target);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( TargetState state,  ActionCandidate? target)?  $default,) {final _that = this;
switch (_that) {
case _ActionTargetResult() when $default != null:
return $default(_that.state,_that.target);case _:
  return null;

}
}

}

/// @nodoc


class _ActionTargetResult implements ActionTargetResult {
  const _ActionTargetResult({required this.state, this.target});
  

@override final  TargetState state;
@override final  ActionCandidate? target;

/// Create a copy of ActionTargetResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ActionTargetResultCopyWith<_ActionTargetResult> get copyWith => __$ActionTargetResultCopyWithImpl<_ActionTargetResult>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ActionTargetResult&&(identical(other.state, state) || other.state == state)&&(identical(other.target, target) || other.target == target));
}


@override
int get hashCode => Object.hash(runtimeType,state,target);

@override
String toString() {
  return 'ActionTargetResult(state: $state, target: $target)';
}


}

/// @nodoc
abstract mixin class _$ActionTargetResultCopyWith<$Res> implements $ActionTargetResultCopyWith<$Res> {
  factory _$ActionTargetResultCopyWith(_ActionTargetResult value, $Res Function(_ActionTargetResult) _then) = __$ActionTargetResultCopyWithImpl;
@override @useResult
$Res call({
 TargetState state, ActionCandidate? target
});


@override $TargetStateCopyWith<$Res> get state;@override $ActionCandidateCopyWith<$Res>? get target;

}
/// @nodoc
class __$ActionTargetResultCopyWithImpl<$Res>
    implements _$ActionTargetResultCopyWith<$Res> {
  __$ActionTargetResultCopyWithImpl(this._self, this._then);

  final _ActionTargetResult _self;
  final $Res Function(_ActionTargetResult) _then;

/// Create a copy of ActionTargetResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? state = null,Object? target = freezed,}) {
  return _then(_ActionTargetResult(
state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as TargetState,target: freezed == target ? _self.target : target // ignore: cast_nullable_to_non_nullable
as ActionCandidate?,
  ));
}

/// Create a copy of ActionTargetResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TargetStateCopyWith<$Res> get state {
  
  return $TargetStateCopyWith<$Res>(_self.state, (value) {
    return _then(_self.copyWith(state: value));
  });
}/// Create a copy of ActionTargetResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ActionCandidateCopyWith<$Res>? get target {
    if (_self.target == null) {
    return null;
  }

  return $ActionCandidateCopyWith<$Res>(_self.target!, (value) {
    return _then(_self.copyWith(target: value));
  });
}
}

// dart format on
