// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'controls_test_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ControlsTestEvent {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ControlsTestEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'ControlsTestEvent()';
}


}

/// @nodoc
class $ControlsTestEventCopyWith<$Res>  {
$ControlsTestEventCopyWith(ControlsTestEvent _, $Res Function(ControlsTestEvent) __);
}


/// Adds pattern-matching-related methods to [ControlsTestEvent].
extension ControlsTestEventPatterns on ControlsTestEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( ControlsTestOpened value)?  opened,TResult Function( JoystickSideChanged value)?  sideChanged,TResult Function( HenCountChanged value)?  henCountChanged,required TResult orElse(),}){
final _that = this;
switch (_that) {
case ControlsTestOpened() when opened != null:
return opened(_that);case JoystickSideChanged() when sideChanged != null:
return sideChanged(_that);case HenCountChanged() when henCountChanged != null:
return henCountChanged(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( ControlsTestOpened value)  opened,required TResult Function( JoystickSideChanged value)  sideChanged,required TResult Function( HenCountChanged value)  henCountChanged,}){
final _that = this;
switch (_that) {
case ControlsTestOpened():
return opened(_that);case JoystickSideChanged():
return sideChanged(_that);case HenCountChanged():
return henCountChanged(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( ControlsTestOpened value)?  opened,TResult? Function( JoystickSideChanged value)?  sideChanged,TResult? Function( HenCountChanged value)?  henCountChanged,}){
final _that = this;
switch (_that) {
case ControlsTestOpened() when opened != null:
return opened(_that);case JoystickSideChanged() when sideChanged != null:
return sideChanged(_that);case HenCountChanged() when henCountChanged != null:
return henCountChanged(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String fileName)?  opened,TResult Function( JoystickSide side)?  sideChanged,TResult Function( int count)?  henCountChanged,required TResult orElse(),}) {final _that = this;
switch (_that) {
case ControlsTestOpened() when opened != null:
return opened(_that.fileName);case JoystickSideChanged() when sideChanged != null:
return sideChanged(_that.side);case HenCountChanged() when henCountChanged != null:
return henCountChanged(_that.count);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String fileName)  opened,required TResult Function( JoystickSide side)  sideChanged,required TResult Function( int count)  henCountChanged,}) {final _that = this;
switch (_that) {
case ControlsTestOpened():
return opened(_that.fileName);case JoystickSideChanged():
return sideChanged(_that.side);case HenCountChanged():
return henCountChanged(_that.count);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String fileName)?  opened,TResult? Function( JoystickSide side)?  sideChanged,TResult? Function( int count)?  henCountChanged,}) {final _that = this;
switch (_that) {
case ControlsTestOpened() when opened != null:
return opened(_that.fileName);case JoystickSideChanged() when sideChanged != null:
return sideChanged(_that.side);case HenCountChanged() when henCountChanged != null:
return henCountChanged(_that.count);case _:
  return null;

}
}

}

/// @nodoc


class ControlsTestOpened implements ControlsTestEvent {
  const ControlsTestOpened(this.fileName);
  

 final  String fileName;

/// Create a copy of ControlsTestEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ControlsTestOpenedCopyWith<ControlsTestOpened> get copyWith => _$ControlsTestOpenedCopyWithImpl<ControlsTestOpened>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ControlsTestOpened&&(identical(other.fileName, fileName) || other.fileName == fileName));
}


@override
int get hashCode => Object.hash(runtimeType,fileName);

@override
String toString() {
  return 'ControlsTestEvent.opened(fileName: $fileName)';
}


}

/// @nodoc
abstract mixin class $ControlsTestOpenedCopyWith<$Res> implements $ControlsTestEventCopyWith<$Res> {
  factory $ControlsTestOpenedCopyWith(ControlsTestOpened value, $Res Function(ControlsTestOpened) _then) = _$ControlsTestOpenedCopyWithImpl;
@useResult
$Res call({
 String fileName
});




}
/// @nodoc
class _$ControlsTestOpenedCopyWithImpl<$Res>
    implements $ControlsTestOpenedCopyWith<$Res> {
  _$ControlsTestOpenedCopyWithImpl(this._self, this._then);

  final ControlsTestOpened _self;
  final $Res Function(ControlsTestOpened) _then;

/// Create a copy of ControlsTestEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? fileName = null,}) {
  return _then(ControlsTestOpened(
null == fileName ? _self.fileName : fileName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class JoystickSideChanged implements ControlsTestEvent {
  const JoystickSideChanged(this.side);
  

 final  JoystickSide side;

/// Create a copy of ControlsTestEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JoystickSideChangedCopyWith<JoystickSideChanged> get copyWith => _$JoystickSideChangedCopyWithImpl<JoystickSideChanged>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is JoystickSideChanged&&(identical(other.side, side) || other.side == side));
}


@override
int get hashCode => Object.hash(runtimeType,side);

@override
String toString() {
  return 'ControlsTestEvent.sideChanged(side: $side)';
}


}

/// @nodoc
abstract mixin class $JoystickSideChangedCopyWith<$Res> implements $ControlsTestEventCopyWith<$Res> {
  factory $JoystickSideChangedCopyWith(JoystickSideChanged value, $Res Function(JoystickSideChanged) _then) = _$JoystickSideChangedCopyWithImpl;
@useResult
$Res call({
 JoystickSide side
});




}
/// @nodoc
class _$JoystickSideChangedCopyWithImpl<$Res>
    implements $JoystickSideChangedCopyWith<$Res> {
  _$JoystickSideChangedCopyWithImpl(this._self, this._then);

  final JoystickSideChanged _self;
  final $Res Function(JoystickSideChanged) _then;

/// Create a copy of ControlsTestEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? side = null,}) {
  return _then(JoystickSideChanged(
null == side ? _self.side : side // ignore: cast_nullable_to_non_nullable
as JoystickSide,
  ));
}


}

/// @nodoc


class HenCountChanged implements ControlsTestEvent {
  const HenCountChanged(this.count);
  

 final  int count;

/// Create a copy of ControlsTestEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HenCountChangedCopyWith<HenCountChanged> get copyWith => _$HenCountChangedCopyWithImpl<HenCountChanged>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HenCountChanged&&(identical(other.count, count) || other.count == count));
}


@override
int get hashCode => Object.hash(runtimeType,count);

@override
String toString() {
  return 'ControlsTestEvent.henCountChanged(count: $count)';
}


}

/// @nodoc
abstract mixin class $HenCountChangedCopyWith<$Res> implements $ControlsTestEventCopyWith<$Res> {
  factory $HenCountChangedCopyWith(HenCountChanged value, $Res Function(HenCountChanged) _then) = _$HenCountChangedCopyWithImpl;
@useResult
$Res call({
 int count
});




}
/// @nodoc
class _$HenCountChangedCopyWithImpl<$Res>
    implements $HenCountChangedCopyWith<$Res> {
  _$HenCountChangedCopyWithImpl(this._self, this._then);

  final HenCountChanged _self;
  final $Res Function(HenCountChanged) _then;

/// Create a copy of ControlsTestEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? count = null,}) {
  return _then(HenCountChanged(
null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
