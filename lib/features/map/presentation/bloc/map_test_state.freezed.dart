// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'map_test_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MapTestState {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MapTestState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'MapTestState()';
}


}

/// @nodoc
class $MapTestStateCopyWith<$Res>  {
$MapTestStateCopyWith(MapTestState _, $Res Function(MapTestState) __);
}


/// Adds pattern-matching-related methods to [MapTestState].
extension MapTestStatePatterns on MapTestState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( MapTestLoading value)?  loading,TResult Function( MapTestReady value)?  ready,TResult Function( MapTestFailed value)?  failed,required TResult orElse(),}){
final _that = this;
switch (_that) {
case MapTestLoading() when loading != null:
return loading(_that);case MapTestReady() when ready != null:
return ready(_that);case MapTestFailed() when failed != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( MapTestLoading value)  loading,required TResult Function( MapTestReady value)  ready,required TResult Function( MapTestFailed value)  failed,}){
final _that = this;
switch (_that) {
case MapTestLoading():
return loading(_that);case MapTestReady():
return ready(_that);case MapTestFailed():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( MapTestLoading value)?  loading,TResult? Function( MapTestReady value)?  ready,TResult? Function( MapTestFailed value)?  failed,}){
final _that = this;
switch (_that) {
case MapTestLoading() when loading != null:
return loading(_that);case MapTestReady() when ready != null:
return ready(_that);case MapTestFailed() when failed != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( WorldMap map,  WorldTimeInputs? worldTime)?  ready,TResult Function( Failure failure)?  failed,required TResult orElse(),}) {final _that = this;
switch (_that) {
case MapTestLoading() when loading != null:
return loading();case MapTestReady() when ready != null:
return ready(_that.map,_that.worldTime);case MapTestFailed() when failed != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( WorldMap map,  WorldTimeInputs? worldTime)  ready,required TResult Function( Failure failure)  failed,}) {final _that = this;
switch (_that) {
case MapTestLoading():
return loading();case MapTestReady():
return ready(_that.map,_that.worldTime);case MapTestFailed():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( WorldMap map,  WorldTimeInputs? worldTime)?  ready,TResult? Function( Failure failure)?  failed,}) {final _that = this;
switch (_that) {
case MapTestLoading() when loading != null:
return loading();case MapTestReady() when ready != null:
return ready(_that.map,_that.worldTime);case MapTestFailed() when failed != null:
return failed(_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class MapTestLoading implements MapTestState {
  const MapTestLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MapTestLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'MapTestState.loading()';
}


}




/// @nodoc


class MapTestReady implements MapTestState {
  const MapTestReady(this.map, {this.worldTime});
  

 final  WorldMap map;
 final  WorldTimeInputs? worldTime;

/// Create a copy of MapTestState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MapTestReadyCopyWith<MapTestReady> get copyWith => _$MapTestReadyCopyWithImpl<MapTestReady>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MapTestReady&&(identical(other.map, map) || other.map == map)&&(identical(other.worldTime, worldTime) || other.worldTime == worldTime));
}


@override
int get hashCode => Object.hash(runtimeType,map,worldTime);

@override
String toString() {
  return 'MapTestState.ready(map: $map, worldTime: $worldTime)';
}


}

/// @nodoc
abstract mixin class $MapTestReadyCopyWith<$Res> implements $MapTestStateCopyWith<$Res> {
  factory $MapTestReadyCopyWith(MapTestReady value, $Res Function(MapTestReady) _then) = _$MapTestReadyCopyWithImpl;
@useResult
$Res call({
 WorldMap map, WorldTimeInputs? worldTime
});


$WorldMapCopyWith<$Res> get map;

}
/// @nodoc
class _$MapTestReadyCopyWithImpl<$Res>
    implements $MapTestReadyCopyWith<$Res> {
  _$MapTestReadyCopyWithImpl(this._self, this._then);

  final MapTestReady _self;
  final $Res Function(MapTestReady) _then;

/// Create a copy of MapTestState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? map = null,Object? worldTime = freezed,}) {
  return _then(MapTestReady(
null == map ? _self.map : map // ignore: cast_nullable_to_non_nullable
as WorldMap,worldTime: freezed == worldTime ? _self.worldTime : worldTime // ignore: cast_nullable_to_non_nullable
as WorldTimeInputs?,
  ));
}

/// Create a copy of MapTestState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WorldMapCopyWith<$Res> get map {
  
  return $WorldMapCopyWith<$Res>(_self.map, (value) {
    return _then(_self.copyWith(map: value));
  });
}
}

/// @nodoc


class MapTestFailed implements MapTestState {
  const MapTestFailed(this.failure);
  

 final  Failure failure;

/// Create a copy of MapTestState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MapTestFailedCopyWith<MapTestFailed> get copyWith => _$MapTestFailedCopyWithImpl<MapTestFailed>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MapTestFailed&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode => Object.hash(runtimeType,failure);

@override
String toString() {
  return 'MapTestState.failed(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $MapTestFailedCopyWith<$Res> implements $MapTestStateCopyWith<$Res> {
  factory $MapTestFailedCopyWith(MapTestFailed value, $Res Function(MapTestFailed) _then) = _$MapTestFailedCopyWithImpl;
@useResult
$Res call({
 Failure failure
});




}
/// @nodoc
class _$MapTestFailedCopyWithImpl<$Res>
    implements $MapTestFailedCopyWith<$Res> {
  _$MapTestFailedCopyWithImpl(this._self, this._then);

  final MapTestFailed _self;
  final $Res Function(MapTestFailed) _then;

/// Create a copy of MapTestState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(MapTestFailed(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure,
  ));
}


}

// dart format on
