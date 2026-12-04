// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'touch_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TouchEvent {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TouchEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'TouchEvent()';
}


}

/// @nodoc
class $TouchEventCopyWith<$Res>  {
$TouchEventCopyWith(TouchEvent _, $Res Function(TouchEvent) __);
}


/// Adds pattern-matching-related methods to [TouchEvent].
extension TouchEventPatterns on TouchEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( JoystickShown value)?  joystickShown,TResult Function( JoystickMoved value)?  joystickMoved,TResult Function( JoystickReleased value)?  joystickReleased,TResult Function( ShortTap value)?  shortTap,TResult Function( InterfaceDown value)?  interfaceDown,TResult Function( InterfaceMoved value)?  interfaceMoved,TResult Function( InterfaceUp value)?  interfaceUp,TResult Function( TouchIgnored value)?  ignored,required TResult orElse(),}){
final _that = this;
switch (_that) {
case JoystickShown() when joystickShown != null:
return joystickShown(_that);case JoystickMoved() when joystickMoved != null:
return joystickMoved(_that);case JoystickReleased() when joystickReleased != null:
return joystickReleased(_that);case ShortTap() when shortTap != null:
return shortTap(_that);case InterfaceDown() when interfaceDown != null:
return interfaceDown(_that);case InterfaceMoved() when interfaceMoved != null:
return interfaceMoved(_that);case InterfaceUp() when interfaceUp != null:
return interfaceUp(_that);case TouchIgnored() when ignored != null:
return ignored(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( JoystickShown value)  joystickShown,required TResult Function( JoystickMoved value)  joystickMoved,required TResult Function( JoystickReleased value)  joystickReleased,required TResult Function( ShortTap value)  shortTap,required TResult Function( InterfaceDown value)  interfaceDown,required TResult Function( InterfaceMoved value)  interfaceMoved,required TResult Function( InterfaceUp value)  interfaceUp,required TResult Function( TouchIgnored value)  ignored,}){
final _that = this;
switch (_that) {
case JoystickShown():
return joystickShown(_that);case JoystickMoved():
return joystickMoved(_that);case JoystickReleased():
return joystickReleased(_that);case ShortTap():
return shortTap(_that);case InterfaceDown():
return interfaceDown(_that);case InterfaceMoved():
return interfaceMoved(_that);case InterfaceUp():
return interfaceUp(_that);case TouchIgnored():
return ignored(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( JoystickShown value)?  joystickShown,TResult? Function( JoystickMoved value)?  joystickMoved,TResult? Function( JoystickReleased value)?  joystickReleased,TResult? Function( ShortTap value)?  shortTap,TResult? Function( InterfaceDown value)?  interfaceDown,TResult? Function( InterfaceMoved value)?  interfaceMoved,TResult? Function( InterfaceUp value)?  interfaceUp,TResult? Function( TouchIgnored value)?  ignored,}){
final _that = this;
switch (_that) {
case JoystickShown() when joystickShown != null:
return joystickShown(_that);case JoystickMoved() when joystickMoved != null:
return joystickMoved(_that);case JoystickReleased() when joystickReleased != null:
return joystickReleased(_that);case ShortTap() when shortTap != null:
return shortTap(_that);case InterfaceDown() when interfaceDown != null:
return interfaceDown(_that);case InterfaceMoved() when interfaceMoved != null:
return interfaceMoved(_that);case InterfaceUp() when interfaceUp != null:
return interfaceUp(_that);case TouchIgnored() when ignored != null:
return ignored(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( ScreenPoint origin,  ScreenPoint offset)?  joystickShown,TResult Function( ScreenPoint offset)?  joystickMoved,TResult Function()?  joystickReleased,TResult Function( ScreenPoint position)?  shortTap,TResult Function( int id,  ScreenPoint position)?  interfaceDown,TResult Function( int id,  ScreenPoint position)?  interfaceMoved,TResult Function( int id,  ScreenPoint position)?  interfaceUp,TResult Function()?  ignored,required TResult orElse(),}) {final _that = this;
switch (_that) {
case JoystickShown() when joystickShown != null:
return joystickShown(_that.origin,_that.offset);case JoystickMoved() when joystickMoved != null:
return joystickMoved(_that.offset);case JoystickReleased() when joystickReleased != null:
return joystickReleased();case ShortTap() when shortTap != null:
return shortTap(_that.position);case InterfaceDown() when interfaceDown != null:
return interfaceDown(_that.id,_that.position);case InterfaceMoved() when interfaceMoved != null:
return interfaceMoved(_that.id,_that.position);case InterfaceUp() when interfaceUp != null:
return interfaceUp(_that.id,_that.position);case TouchIgnored() when ignored != null:
return ignored();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( ScreenPoint origin,  ScreenPoint offset)  joystickShown,required TResult Function( ScreenPoint offset)  joystickMoved,required TResult Function()  joystickReleased,required TResult Function( ScreenPoint position)  shortTap,required TResult Function( int id,  ScreenPoint position)  interfaceDown,required TResult Function( int id,  ScreenPoint position)  interfaceMoved,required TResult Function( int id,  ScreenPoint position)  interfaceUp,required TResult Function()  ignored,}) {final _that = this;
switch (_that) {
case JoystickShown():
return joystickShown(_that.origin,_that.offset);case JoystickMoved():
return joystickMoved(_that.offset);case JoystickReleased():
return joystickReleased();case ShortTap():
return shortTap(_that.position);case InterfaceDown():
return interfaceDown(_that.id,_that.position);case InterfaceMoved():
return interfaceMoved(_that.id,_that.position);case InterfaceUp():
return interfaceUp(_that.id,_that.position);case TouchIgnored():
return ignored();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( ScreenPoint origin,  ScreenPoint offset)?  joystickShown,TResult? Function( ScreenPoint offset)?  joystickMoved,TResult? Function()?  joystickReleased,TResult? Function( ScreenPoint position)?  shortTap,TResult? Function( int id,  ScreenPoint position)?  interfaceDown,TResult? Function( int id,  ScreenPoint position)?  interfaceMoved,TResult? Function( int id,  ScreenPoint position)?  interfaceUp,TResult? Function()?  ignored,}) {final _that = this;
switch (_that) {
case JoystickShown() when joystickShown != null:
return joystickShown(_that.origin,_that.offset);case JoystickMoved() when joystickMoved != null:
return joystickMoved(_that.offset);case JoystickReleased() when joystickReleased != null:
return joystickReleased();case ShortTap() when shortTap != null:
return shortTap(_that.position);case InterfaceDown() when interfaceDown != null:
return interfaceDown(_that.id,_that.position);case InterfaceMoved() when interfaceMoved != null:
return interfaceMoved(_that.id,_that.position);case InterfaceUp() when interfaceUp != null:
return interfaceUp(_that.id,_that.position);case TouchIgnored() when ignored != null:
return ignored();case _:
  return null;

}
}

}

/// @nodoc


class JoystickShown implements TouchEvent {
  const JoystickShown({required this.origin, required this.offset});
  

 final  ScreenPoint origin;
 final  ScreenPoint offset;

/// Create a copy of TouchEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JoystickShownCopyWith<JoystickShown> get copyWith => _$JoystickShownCopyWithImpl<JoystickShown>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is JoystickShown&&(identical(other.origin, origin) || other.origin == origin)&&(identical(other.offset, offset) || other.offset == offset));
}


@override
int get hashCode => Object.hash(runtimeType,origin,offset);

@override
String toString() {
  return 'TouchEvent.joystickShown(origin: $origin, offset: $offset)';
}


}

/// @nodoc
abstract mixin class $JoystickShownCopyWith<$Res> implements $TouchEventCopyWith<$Res> {
  factory $JoystickShownCopyWith(JoystickShown value, $Res Function(JoystickShown) _then) = _$JoystickShownCopyWithImpl;
@useResult
$Res call({
 ScreenPoint origin, ScreenPoint offset
});


$ScreenPointCopyWith<$Res> get origin;$ScreenPointCopyWith<$Res> get offset;

}
/// @nodoc
class _$JoystickShownCopyWithImpl<$Res>
    implements $JoystickShownCopyWith<$Res> {
  _$JoystickShownCopyWithImpl(this._self, this._then);

  final JoystickShown _self;
  final $Res Function(JoystickShown) _then;

/// Create a copy of TouchEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? origin = null,Object? offset = null,}) {
  return _then(JoystickShown(
origin: null == origin ? _self.origin : origin // ignore: cast_nullable_to_non_nullable
as ScreenPoint,offset: null == offset ? _self.offset : offset // ignore: cast_nullable_to_non_nullable
as ScreenPoint,
  ));
}

/// Create a copy of TouchEvent
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ScreenPointCopyWith<$Res> get origin {
  
  return $ScreenPointCopyWith<$Res>(_self.origin, (value) {
    return _then(_self.copyWith(origin: value));
  });
}/// Create a copy of TouchEvent
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ScreenPointCopyWith<$Res> get offset {
  
  return $ScreenPointCopyWith<$Res>(_self.offset, (value) {
    return _then(_self.copyWith(offset: value));
  });
}
}

/// @nodoc


class JoystickMoved implements TouchEvent {
  const JoystickMoved({required this.offset});
  

 final  ScreenPoint offset;

/// Create a copy of TouchEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JoystickMovedCopyWith<JoystickMoved> get copyWith => _$JoystickMovedCopyWithImpl<JoystickMoved>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is JoystickMoved&&(identical(other.offset, offset) || other.offset == offset));
}


@override
int get hashCode => Object.hash(runtimeType,offset);

@override
String toString() {
  return 'TouchEvent.joystickMoved(offset: $offset)';
}


}

/// @nodoc
abstract mixin class $JoystickMovedCopyWith<$Res> implements $TouchEventCopyWith<$Res> {
  factory $JoystickMovedCopyWith(JoystickMoved value, $Res Function(JoystickMoved) _then) = _$JoystickMovedCopyWithImpl;
@useResult
$Res call({
 ScreenPoint offset
});


$ScreenPointCopyWith<$Res> get offset;

}
/// @nodoc
class _$JoystickMovedCopyWithImpl<$Res>
    implements $JoystickMovedCopyWith<$Res> {
  _$JoystickMovedCopyWithImpl(this._self, this._then);

  final JoystickMoved _self;
  final $Res Function(JoystickMoved) _then;

/// Create a copy of TouchEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? offset = null,}) {
  return _then(JoystickMoved(
offset: null == offset ? _self.offset : offset // ignore: cast_nullable_to_non_nullable
as ScreenPoint,
  ));
}

/// Create a copy of TouchEvent
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ScreenPointCopyWith<$Res> get offset {
  
  return $ScreenPointCopyWith<$Res>(_self.offset, (value) {
    return _then(_self.copyWith(offset: value));
  });
}
}

/// @nodoc


class JoystickReleased implements TouchEvent {
  const JoystickReleased();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is JoystickReleased);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'TouchEvent.joystickReleased()';
}


}




/// @nodoc


class ShortTap implements TouchEvent {
  const ShortTap({required this.position});
  

 final  ScreenPoint position;

/// Create a copy of TouchEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShortTapCopyWith<ShortTap> get copyWith => _$ShortTapCopyWithImpl<ShortTap>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ShortTap&&(identical(other.position, position) || other.position == position));
}


@override
int get hashCode => Object.hash(runtimeType,position);

@override
String toString() {
  return 'TouchEvent.shortTap(position: $position)';
}


}

/// @nodoc
abstract mixin class $ShortTapCopyWith<$Res> implements $TouchEventCopyWith<$Res> {
  factory $ShortTapCopyWith(ShortTap value, $Res Function(ShortTap) _then) = _$ShortTapCopyWithImpl;
@useResult
$Res call({
 ScreenPoint position
});


$ScreenPointCopyWith<$Res> get position;

}
/// @nodoc
class _$ShortTapCopyWithImpl<$Res>
    implements $ShortTapCopyWith<$Res> {
  _$ShortTapCopyWithImpl(this._self, this._then);

  final ShortTap _self;
  final $Res Function(ShortTap) _then;

/// Create a copy of TouchEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? position = null,}) {
  return _then(ShortTap(
position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as ScreenPoint,
  ));
}

/// Create a copy of TouchEvent
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ScreenPointCopyWith<$Res> get position {
  
  return $ScreenPointCopyWith<$Res>(_self.position, (value) {
    return _then(_self.copyWith(position: value));
  });
}
}

/// @nodoc


class InterfaceDown implements TouchEvent {
  const InterfaceDown({required this.id, required this.position});
  

 final  int id;
 final  ScreenPoint position;

/// Create a copy of TouchEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InterfaceDownCopyWith<InterfaceDown> get copyWith => _$InterfaceDownCopyWithImpl<InterfaceDown>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InterfaceDown&&(identical(other.id, id) || other.id == id)&&(identical(other.position, position) || other.position == position));
}


@override
int get hashCode => Object.hash(runtimeType,id,position);

@override
String toString() {
  return 'TouchEvent.interfaceDown(id: $id, position: $position)';
}


}

/// @nodoc
abstract mixin class $InterfaceDownCopyWith<$Res> implements $TouchEventCopyWith<$Res> {
  factory $InterfaceDownCopyWith(InterfaceDown value, $Res Function(InterfaceDown) _then) = _$InterfaceDownCopyWithImpl;
@useResult
$Res call({
 int id, ScreenPoint position
});


$ScreenPointCopyWith<$Res> get position;

}
/// @nodoc
class _$InterfaceDownCopyWithImpl<$Res>
    implements $InterfaceDownCopyWith<$Res> {
  _$InterfaceDownCopyWithImpl(this._self, this._then);

  final InterfaceDown _self;
  final $Res Function(InterfaceDown) _then;

/// Create a copy of TouchEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? id = null,Object? position = null,}) {
  return _then(InterfaceDown(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as ScreenPoint,
  ));
}

/// Create a copy of TouchEvent
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ScreenPointCopyWith<$Res> get position {
  
  return $ScreenPointCopyWith<$Res>(_self.position, (value) {
    return _then(_self.copyWith(position: value));
  });
}
}

/// @nodoc


class InterfaceMoved implements TouchEvent {
  const InterfaceMoved({required this.id, required this.position});
  

 final  int id;
 final  ScreenPoint position;

/// Create a copy of TouchEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InterfaceMovedCopyWith<InterfaceMoved> get copyWith => _$InterfaceMovedCopyWithImpl<InterfaceMoved>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InterfaceMoved&&(identical(other.id, id) || other.id == id)&&(identical(other.position, position) || other.position == position));
}


@override
int get hashCode => Object.hash(runtimeType,id,position);

@override
String toString() {
  return 'TouchEvent.interfaceMoved(id: $id, position: $position)';
}


}

/// @nodoc
abstract mixin class $InterfaceMovedCopyWith<$Res> implements $TouchEventCopyWith<$Res> {
  factory $InterfaceMovedCopyWith(InterfaceMoved value, $Res Function(InterfaceMoved) _then) = _$InterfaceMovedCopyWithImpl;
@useResult
$Res call({
 int id, ScreenPoint position
});


$ScreenPointCopyWith<$Res> get position;

}
/// @nodoc
class _$InterfaceMovedCopyWithImpl<$Res>
    implements $InterfaceMovedCopyWith<$Res> {
  _$InterfaceMovedCopyWithImpl(this._self, this._then);

  final InterfaceMoved _self;
  final $Res Function(InterfaceMoved) _then;

/// Create a copy of TouchEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? id = null,Object? position = null,}) {
  return _then(InterfaceMoved(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as ScreenPoint,
  ));
}

/// Create a copy of TouchEvent
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ScreenPointCopyWith<$Res> get position {
  
  return $ScreenPointCopyWith<$Res>(_self.position, (value) {
    return _then(_self.copyWith(position: value));
  });
}
}

/// @nodoc


class InterfaceUp implements TouchEvent {
  const InterfaceUp({required this.id, required this.position});
  

 final  int id;
 final  ScreenPoint position;

/// Create a copy of TouchEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InterfaceUpCopyWith<InterfaceUp> get copyWith => _$InterfaceUpCopyWithImpl<InterfaceUp>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InterfaceUp&&(identical(other.id, id) || other.id == id)&&(identical(other.position, position) || other.position == position));
}


@override
int get hashCode => Object.hash(runtimeType,id,position);

@override
String toString() {
  return 'TouchEvent.interfaceUp(id: $id, position: $position)';
}


}

/// @nodoc
abstract mixin class $InterfaceUpCopyWith<$Res> implements $TouchEventCopyWith<$Res> {
  factory $InterfaceUpCopyWith(InterfaceUp value, $Res Function(InterfaceUp) _then) = _$InterfaceUpCopyWithImpl;
@useResult
$Res call({
 int id, ScreenPoint position
});


$ScreenPointCopyWith<$Res> get position;

}
/// @nodoc
class _$InterfaceUpCopyWithImpl<$Res>
    implements $InterfaceUpCopyWith<$Res> {
  _$InterfaceUpCopyWithImpl(this._self, this._then);

  final InterfaceUp _self;
  final $Res Function(InterfaceUp) _then;

/// Create a copy of TouchEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? id = null,Object? position = null,}) {
  return _then(InterfaceUp(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as ScreenPoint,
  ));
}

/// Create a copy of TouchEvent
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ScreenPointCopyWith<$Res> get position {
  
  return $ScreenPointCopyWith<$Res>(_self.position, (value) {
    return _then(_self.copyWith(position: value));
  });
}
}

/// @nodoc


class TouchIgnored implements TouchEvent {
  const TouchIgnored();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TouchIgnored);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'TouchEvent.ignored()';
}


}




// dart format on
