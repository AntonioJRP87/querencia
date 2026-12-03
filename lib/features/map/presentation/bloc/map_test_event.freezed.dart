// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'map_test_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MapTestEvent {

 String get fileName;
/// Create a copy of MapTestEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MapTestEventCopyWith<MapTestEvent> get copyWith => _$MapTestEventCopyWithImpl<MapTestEvent>(this as MapTestEvent, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MapTestEvent&&(identical(other.fileName, fileName) || other.fileName == fileName));
}


@override
int get hashCode => Object.hash(runtimeType,fileName);

@override
String toString() {
  return 'MapTestEvent(fileName: $fileName)';
}


}

/// @nodoc
abstract mixin class $MapTestEventCopyWith<$Res>  {
  factory $MapTestEventCopyWith(MapTestEvent value, $Res Function(MapTestEvent) _then) = _$MapTestEventCopyWithImpl;
@useResult
$Res call({
 String fileName
});




}
/// @nodoc
class _$MapTestEventCopyWithImpl<$Res>
    implements $MapTestEventCopyWith<$Res> {
  _$MapTestEventCopyWithImpl(this._self, this._then);

  final MapTestEvent _self;
  final $Res Function(MapTestEvent) _then;

/// Create a copy of MapTestEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? fileName = null,}) {
  return _then(_self.copyWith(
fileName: null == fileName ? _self.fileName : fileName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [MapTestEvent].
extension MapTestEventPatterns on MapTestEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( MapTestOpened value)?  opened,required TResult orElse(),}){
final _that = this;
switch (_that) {
case MapTestOpened() when opened != null:
return opened(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( MapTestOpened value)  opened,}){
final _that = this;
switch (_that) {
case MapTestOpened():
return opened(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( MapTestOpened value)?  opened,}){
final _that = this;
switch (_that) {
case MapTestOpened() when opened != null:
return opened(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String fileName)?  opened,required TResult orElse(),}) {final _that = this;
switch (_that) {
case MapTestOpened() when opened != null:
return opened(_that.fileName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String fileName)  opened,}) {final _that = this;
switch (_that) {
case MapTestOpened():
return opened(_that.fileName);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String fileName)?  opened,}) {final _that = this;
switch (_that) {
case MapTestOpened() when opened != null:
return opened(_that.fileName);case _:
  return null;

}
}

}

/// @nodoc


class MapTestOpened implements MapTestEvent {
  const MapTestOpened(this.fileName);
  

@override final  String fileName;

/// Create a copy of MapTestEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MapTestOpenedCopyWith<MapTestOpened> get copyWith => _$MapTestOpenedCopyWithImpl<MapTestOpened>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MapTestOpened&&(identical(other.fileName, fileName) || other.fileName == fileName));
}


@override
int get hashCode => Object.hash(runtimeType,fileName);

@override
String toString() {
  return 'MapTestEvent.opened(fileName: $fileName)';
}


}

/// @nodoc
abstract mixin class $MapTestOpenedCopyWith<$Res> implements $MapTestEventCopyWith<$Res> {
  factory $MapTestOpenedCopyWith(MapTestOpened value, $Res Function(MapTestOpened) _then) = _$MapTestOpenedCopyWithImpl;
@override @useResult
$Res call({
 String fileName
});




}
/// @nodoc
class _$MapTestOpenedCopyWithImpl<$Res>
    implements $MapTestOpenedCopyWith<$Res> {
  _$MapTestOpenedCopyWithImpl(this._self, this._then);

  final MapTestOpened _self;
  final $Res Function(MapTestOpened) _then;

/// Create a copy of MapTestEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? fileName = null,}) {
  return _then(MapTestOpened(
null == fileName ? _self.fileName : fileName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
