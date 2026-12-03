// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'follower_plan.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$FollowerPlan {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FollowerPlan);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'FollowerPlan()';
}


}

/// @nodoc
class $FollowerPlanCopyWith<$Res>  {
$FollowerPlanCopyWith(FollowerPlan _, $Res Function(FollowerPlan) __);
}


/// Adds pattern-matching-related methods to [FollowerPlan].
extension FollowerPlanPatterns on FollowerPlan {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( FollowerStay value)?  stay,TResult Function( FollowerGoTo value)?  goTo,required TResult orElse(),}){
final _that = this;
switch (_that) {
case FollowerStay() when stay != null:
return stay(_that);case FollowerGoTo() when goTo != null:
return goTo(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( FollowerStay value)  stay,required TResult Function( FollowerGoTo value)  goTo,}){
final _that = this;
switch (_that) {
case FollowerStay():
return stay(_that);case FollowerGoTo():
return goTo(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( FollowerStay value)?  stay,TResult? Function( FollowerGoTo value)?  goTo,}){
final _that = this;
switch (_that) {
case FollowerStay() when stay != null:
return stay(_that);case FollowerGoTo() when goTo != null:
return goTo(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  stay,TResult Function( MapPoint goal)?  goTo,required TResult orElse(),}) {final _that = this;
switch (_that) {
case FollowerStay() when stay != null:
return stay();case FollowerGoTo() when goTo != null:
return goTo(_that.goal);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  stay,required TResult Function( MapPoint goal)  goTo,}) {final _that = this;
switch (_that) {
case FollowerStay():
return stay();case FollowerGoTo():
return goTo(_that.goal);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  stay,TResult? Function( MapPoint goal)?  goTo,}) {final _that = this;
switch (_that) {
case FollowerStay() when stay != null:
return stay();case FollowerGoTo() when goTo != null:
return goTo(_that.goal);case _:
  return null;

}
}

}

/// @nodoc


class FollowerStay implements FollowerPlan {
  const FollowerStay();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FollowerStay);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'FollowerPlan.stay()';
}


}




/// @nodoc


class FollowerGoTo implements FollowerPlan {
  const FollowerGoTo(this.goal);
  

 final  MapPoint goal;

/// Create a copy of FollowerPlan
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FollowerGoToCopyWith<FollowerGoTo> get copyWith => _$FollowerGoToCopyWithImpl<FollowerGoTo>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FollowerGoTo&&(identical(other.goal, goal) || other.goal == goal));
}


@override
int get hashCode => Object.hash(runtimeType,goal);

@override
String toString() {
  return 'FollowerPlan.goTo(goal: $goal)';
}


}

/// @nodoc
abstract mixin class $FollowerGoToCopyWith<$Res> implements $FollowerPlanCopyWith<$Res> {
  factory $FollowerGoToCopyWith(FollowerGoTo value, $Res Function(FollowerGoTo) _then) = _$FollowerGoToCopyWithImpl;
@useResult
$Res call({
 MapPoint goal
});


$MapPointCopyWith<$Res> get goal;

}
/// @nodoc
class _$FollowerGoToCopyWithImpl<$Res>
    implements $FollowerGoToCopyWith<$Res> {
  _$FollowerGoToCopyWithImpl(this._self, this._then);

  final FollowerGoTo _self;
  final $Res Function(FollowerGoTo) _then;

/// Create a copy of FollowerPlan
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? goal = null,}) {
  return _then(FollowerGoTo(
null == goal ? _self.goal : goal // ignore: cast_nullable_to_non_nullable
as MapPoint,
  ));
}

/// Create a copy of FollowerPlan
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MapPointCopyWith<$Res> get goal {
  
  return $MapPointCopyWith<$Res>(_self.goal, (value) {
    return _then(_self.copyWith(goal: value));
  });
}
}

// dart format on
