// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'route_step.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RouteStep {

/// The place to go to in this step. It is never beyond a point of the
/// route, so a straight move to it never cuts a corner.
 MapPoint get target;/// The points of the route that are still to be reached, in order.
 List<MapPoint> get remaining;/// Whether the end of the route is [target] (or the route had nothing to
/// walk to).
 bool get arrived;
/// Create a copy of RouteStep
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RouteStepCopyWith<RouteStep> get copyWith => _$RouteStepCopyWithImpl<RouteStep>(this as RouteStep, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RouteStep&&(identical(other.target, target) || other.target == target)&&const DeepCollectionEquality().equals(other.remaining, remaining)&&(identical(other.arrived, arrived) || other.arrived == arrived));
}


@override
int get hashCode => Object.hash(runtimeType,target,const DeepCollectionEquality().hash(remaining),arrived);

@override
String toString() {
  return 'RouteStep(target: $target, remaining: $remaining, arrived: $arrived)';
}


}

/// @nodoc
abstract mixin class $RouteStepCopyWith<$Res>  {
  factory $RouteStepCopyWith(RouteStep value, $Res Function(RouteStep) _then) = _$RouteStepCopyWithImpl;
@useResult
$Res call({
 MapPoint target, List<MapPoint> remaining, bool arrived
});


$MapPointCopyWith<$Res> get target;

}
/// @nodoc
class _$RouteStepCopyWithImpl<$Res>
    implements $RouteStepCopyWith<$Res> {
  _$RouteStepCopyWithImpl(this._self, this._then);

  final RouteStep _self;
  final $Res Function(RouteStep) _then;

/// Create a copy of RouteStep
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? target = null,Object? remaining = null,Object? arrived = null,}) {
  return _then(_self.copyWith(
target: null == target ? _self.target : target // ignore: cast_nullable_to_non_nullable
as MapPoint,remaining: null == remaining ? _self.remaining : remaining // ignore: cast_nullable_to_non_nullable
as List<MapPoint>,arrived: null == arrived ? _self.arrived : arrived // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of RouteStep
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MapPointCopyWith<$Res> get target {
  
  return $MapPointCopyWith<$Res>(_self.target, (value) {
    return _then(_self.copyWith(target: value));
  });
}
}


/// Adds pattern-matching-related methods to [RouteStep].
extension RouteStepPatterns on RouteStep {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RouteStep value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RouteStep() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RouteStep value)  $default,){
final _that = this;
switch (_that) {
case _RouteStep():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RouteStep value)?  $default,){
final _that = this;
switch (_that) {
case _RouteStep() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( MapPoint target,  List<MapPoint> remaining,  bool arrived)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RouteStep() when $default != null:
return $default(_that.target,_that.remaining,_that.arrived);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( MapPoint target,  List<MapPoint> remaining,  bool arrived)  $default,) {final _that = this;
switch (_that) {
case _RouteStep():
return $default(_that.target,_that.remaining,_that.arrived);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( MapPoint target,  List<MapPoint> remaining,  bool arrived)?  $default,) {final _that = this;
switch (_that) {
case _RouteStep() when $default != null:
return $default(_that.target,_that.remaining,_that.arrived);case _:
  return null;

}
}

}

/// @nodoc


class _RouteStep implements RouteStep {
  const _RouteStep({required this.target, required final  List<MapPoint> remaining, required this.arrived}): _remaining = remaining;
  

/// The place to go to in this step. It is never beyond a point of the
/// route, so a straight move to it never cuts a corner.
@override final  MapPoint target;
/// The points of the route that are still to be reached, in order.
 final  List<MapPoint> _remaining;
/// The points of the route that are still to be reached, in order.
@override List<MapPoint> get remaining {
  if (_remaining is EqualUnmodifiableListView) return _remaining;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_remaining);
}

/// Whether the end of the route is [target] (or the route had nothing to
/// walk to).
@override final  bool arrived;

/// Create a copy of RouteStep
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RouteStepCopyWith<_RouteStep> get copyWith => __$RouteStepCopyWithImpl<_RouteStep>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RouteStep&&(identical(other.target, target) || other.target == target)&&const DeepCollectionEquality().equals(other._remaining, _remaining)&&(identical(other.arrived, arrived) || other.arrived == arrived));
}


@override
int get hashCode => Object.hash(runtimeType,target,const DeepCollectionEquality().hash(_remaining),arrived);

@override
String toString() {
  return 'RouteStep(target: $target, remaining: $remaining, arrived: $arrived)';
}


}

/// @nodoc
abstract mixin class _$RouteStepCopyWith<$Res> implements $RouteStepCopyWith<$Res> {
  factory _$RouteStepCopyWith(_RouteStep value, $Res Function(_RouteStep) _then) = __$RouteStepCopyWithImpl;
@override @useResult
$Res call({
 MapPoint target, List<MapPoint> remaining, bool arrived
});


@override $MapPointCopyWith<$Res> get target;

}
/// @nodoc
class __$RouteStepCopyWithImpl<$Res>
    implements _$RouteStepCopyWith<$Res> {
  __$RouteStepCopyWithImpl(this._self, this._then);

  final _RouteStep _self;
  final $Res Function(_RouteStep) _then;

/// Create a copy of RouteStep
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? target = null,Object? remaining = null,Object? arrived = null,}) {
  return _then(_RouteStep(
target: null == target ? _self.target : target // ignore: cast_nullable_to_non_nullable
as MapPoint,remaining: null == remaining ? _self._remaining : remaining // ignore: cast_nullable_to_non_nullable
as List<MapPoint>,arrived: null == arrived ? _self.arrived : arrived // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of RouteStep
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MapPointCopyWith<$Res> get target {
  
  return $MapPointCopyWith<$Res>(_self.target, (value) {
    return _then(_self.copyWith(target: value));
  });
}
}

// dart format on
