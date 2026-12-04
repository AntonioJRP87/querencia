// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'move_command.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MoveCommand {

 ScreenPoint get direction; MovementState get state; double get tilesPerSecond;
/// Create a copy of MoveCommand
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MoveCommandCopyWith<MoveCommand> get copyWith => _$MoveCommandCopyWithImpl<MoveCommand>(this as MoveCommand, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MoveCommand&&(identical(other.direction, direction) || other.direction == direction)&&(identical(other.state, state) || other.state == state)&&(identical(other.tilesPerSecond, tilesPerSecond) || other.tilesPerSecond == tilesPerSecond));
}


@override
int get hashCode => Object.hash(runtimeType,direction,state,tilesPerSecond);

@override
String toString() {
  return 'MoveCommand(direction: $direction, state: $state, tilesPerSecond: $tilesPerSecond)';
}


}

/// @nodoc
abstract mixin class $MoveCommandCopyWith<$Res>  {
  factory $MoveCommandCopyWith(MoveCommand value, $Res Function(MoveCommand) _then) = _$MoveCommandCopyWithImpl;
@useResult
$Res call({
 ScreenPoint direction, MovementState state, double tilesPerSecond
});


$ScreenPointCopyWith<$Res> get direction;

}
/// @nodoc
class _$MoveCommandCopyWithImpl<$Res>
    implements $MoveCommandCopyWith<$Res> {
  _$MoveCommandCopyWithImpl(this._self, this._then);

  final MoveCommand _self;
  final $Res Function(MoveCommand) _then;

/// Create a copy of MoveCommand
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? direction = null,Object? state = null,Object? tilesPerSecond = null,}) {
  return _then(_self.copyWith(
direction: null == direction ? _self.direction : direction // ignore: cast_nullable_to_non_nullable
as ScreenPoint,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as MovementState,tilesPerSecond: null == tilesPerSecond ? _self.tilesPerSecond : tilesPerSecond // ignore: cast_nullable_to_non_nullable
as double,
  ));
}
/// Create a copy of MoveCommand
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ScreenPointCopyWith<$Res> get direction {
  
  return $ScreenPointCopyWith<$Res>(_self.direction, (value) {
    return _then(_self.copyWith(direction: value));
  });
}
}


/// Adds pattern-matching-related methods to [MoveCommand].
extension MoveCommandPatterns on MoveCommand {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MoveCommand value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MoveCommand() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MoveCommand value)  $default,){
final _that = this;
switch (_that) {
case _MoveCommand():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MoveCommand value)?  $default,){
final _that = this;
switch (_that) {
case _MoveCommand() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ScreenPoint direction,  MovementState state,  double tilesPerSecond)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MoveCommand() when $default != null:
return $default(_that.direction,_that.state,_that.tilesPerSecond);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ScreenPoint direction,  MovementState state,  double tilesPerSecond)  $default,) {final _that = this;
switch (_that) {
case _MoveCommand():
return $default(_that.direction,_that.state,_that.tilesPerSecond);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ScreenPoint direction,  MovementState state,  double tilesPerSecond)?  $default,) {final _that = this;
switch (_that) {
case _MoveCommand() when $default != null:
return $default(_that.direction,_that.state,_that.tilesPerSecond);case _:
  return null;

}
}

}

/// @nodoc


class _MoveCommand extends MoveCommand {
  const _MoveCommand({required this.direction, required this.state, required this.tilesPerSecond}): super._();
  

@override final  ScreenPoint direction;
@override final  MovementState state;
@override final  double tilesPerSecond;

/// Create a copy of MoveCommand
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MoveCommandCopyWith<_MoveCommand> get copyWith => __$MoveCommandCopyWithImpl<_MoveCommand>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MoveCommand&&(identical(other.direction, direction) || other.direction == direction)&&(identical(other.state, state) || other.state == state)&&(identical(other.tilesPerSecond, tilesPerSecond) || other.tilesPerSecond == tilesPerSecond));
}


@override
int get hashCode => Object.hash(runtimeType,direction,state,tilesPerSecond);

@override
String toString() {
  return 'MoveCommand(direction: $direction, state: $state, tilesPerSecond: $tilesPerSecond)';
}


}

/// @nodoc
abstract mixin class _$MoveCommandCopyWith<$Res> implements $MoveCommandCopyWith<$Res> {
  factory _$MoveCommandCopyWith(_MoveCommand value, $Res Function(_MoveCommand) _then) = __$MoveCommandCopyWithImpl;
@override @useResult
$Res call({
 ScreenPoint direction, MovementState state, double tilesPerSecond
});


@override $ScreenPointCopyWith<$Res> get direction;

}
/// @nodoc
class __$MoveCommandCopyWithImpl<$Res>
    implements _$MoveCommandCopyWith<$Res> {
  __$MoveCommandCopyWithImpl(this._self, this._then);

  final _MoveCommand _self;
  final $Res Function(_MoveCommand) _then;

/// Create a copy of MoveCommand
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? direction = null,Object? state = null,Object? tilesPerSecond = null,}) {
  return _then(_MoveCommand(
direction: null == direction ? _self.direction : direction // ignore: cast_nullable_to_non_nullable
as ScreenPoint,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as MovementState,tilesPerSecond: null == tilesPerSecond ? _self.tilesPerSecond : tilesPerSecond // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

/// Create a copy of MoveCommand
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ScreenPointCopyWith<$Res> get direction {
  
  return $ScreenPointCopyWith<$Res>(_self.direction, (value) {
    return _then(_self.copyWith(direction: value));
  });
}
}

// dart format on
