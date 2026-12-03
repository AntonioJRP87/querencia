// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'time_rules.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TimeRules {

 int get stepMinutes; int get maxCatchUpDays; int get autosaveSeconds;
/// Create a copy of TimeRules
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TimeRulesCopyWith<TimeRules> get copyWith => _$TimeRulesCopyWithImpl<TimeRules>(this as TimeRules, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TimeRules&&(identical(other.stepMinutes, stepMinutes) || other.stepMinutes == stepMinutes)&&(identical(other.maxCatchUpDays, maxCatchUpDays) || other.maxCatchUpDays == maxCatchUpDays)&&(identical(other.autosaveSeconds, autosaveSeconds) || other.autosaveSeconds == autosaveSeconds));
}


@override
int get hashCode => Object.hash(runtimeType,stepMinutes,maxCatchUpDays,autosaveSeconds);

@override
String toString() {
  return 'TimeRules(stepMinutes: $stepMinutes, maxCatchUpDays: $maxCatchUpDays, autosaveSeconds: $autosaveSeconds)';
}


}

/// @nodoc
abstract mixin class $TimeRulesCopyWith<$Res>  {
  factory $TimeRulesCopyWith(TimeRules value, $Res Function(TimeRules) _then) = _$TimeRulesCopyWithImpl;
@useResult
$Res call({
 int stepMinutes, int maxCatchUpDays, int autosaveSeconds
});




}
/// @nodoc
class _$TimeRulesCopyWithImpl<$Res>
    implements $TimeRulesCopyWith<$Res> {
  _$TimeRulesCopyWithImpl(this._self, this._then);

  final TimeRules _self;
  final $Res Function(TimeRules) _then;

/// Create a copy of TimeRules
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? stepMinutes = null,Object? maxCatchUpDays = null,Object? autosaveSeconds = null,}) {
  return _then(_self.copyWith(
stepMinutes: null == stepMinutes ? _self.stepMinutes : stepMinutes // ignore: cast_nullable_to_non_nullable
as int,maxCatchUpDays: null == maxCatchUpDays ? _self.maxCatchUpDays : maxCatchUpDays // ignore: cast_nullable_to_non_nullable
as int,autosaveSeconds: null == autosaveSeconds ? _self.autosaveSeconds : autosaveSeconds // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [TimeRules].
extension TimeRulesPatterns on TimeRules {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TimeRules value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TimeRules() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TimeRules value)  $default,){
final _that = this;
switch (_that) {
case _TimeRules():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TimeRules value)?  $default,){
final _that = this;
switch (_that) {
case _TimeRules() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int stepMinutes,  int maxCatchUpDays,  int autosaveSeconds)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TimeRules() when $default != null:
return $default(_that.stepMinutes,_that.maxCatchUpDays,_that.autosaveSeconds);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int stepMinutes,  int maxCatchUpDays,  int autosaveSeconds)  $default,) {final _that = this;
switch (_that) {
case _TimeRules():
return $default(_that.stepMinutes,_that.maxCatchUpDays,_that.autosaveSeconds);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int stepMinutes,  int maxCatchUpDays,  int autosaveSeconds)?  $default,) {final _that = this;
switch (_that) {
case _TimeRules() when $default != null:
return $default(_that.stepMinutes,_that.maxCatchUpDays,_that.autosaveSeconds);case _:
  return null;

}
}

}

/// @nodoc


class _TimeRules extends TimeRules {
  const _TimeRules({required this.stepMinutes, required this.maxCatchUpDays, required this.autosaveSeconds}): super._();
  

@override final  int stepMinutes;
@override final  int maxCatchUpDays;
@override final  int autosaveSeconds;

/// Create a copy of TimeRules
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TimeRulesCopyWith<_TimeRules> get copyWith => __$TimeRulesCopyWithImpl<_TimeRules>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TimeRules&&(identical(other.stepMinutes, stepMinutes) || other.stepMinutes == stepMinutes)&&(identical(other.maxCatchUpDays, maxCatchUpDays) || other.maxCatchUpDays == maxCatchUpDays)&&(identical(other.autosaveSeconds, autosaveSeconds) || other.autosaveSeconds == autosaveSeconds));
}


@override
int get hashCode => Object.hash(runtimeType,stepMinutes,maxCatchUpDays,autosaveSeconds);

@override
String toString() {
  return 'TimeRules(stepMinutes: $stepMinutes, maxCatchUpDays: $maxCatchUpDays, autosaveSeconds: $autosaveSeconds)';
}


}

/// @nodoc
abstract mixin class _$TimeRulesCopyWith<$Res> implements $TimeRulesCopyWith<$Res> {
  factory _$TimeRulesCopyWith(_TimeRules value, $Res Function(_TimeRules) _then) = __$TimeRulesCopyWithImpl;
@override @useResult
$Res call({
 int stepMinutes, int maxCatchUpDays, int autosaveSeconds
});




}
/// @nodoc
class __$TimeRulesCopyWithImpl<$Res>
    implements _$TimeRulesCopyWith<$Res> {
  __$TimeRulesCopyWithImpl(this._self, this._then);

  final _TimeRules _self;
  final $Res Function(_TimeRules) _then;

/// Create a copy of TimeRules
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? stepMinutes = null,Object? maxCatchUpDays = null,Object? autosaveSeconds = null,}) {
  return _then(_TimeRules(
stepMinutes: null == stepMinutes ? _self.stepMinutes : stepMinutes // ignore: cast_nullable_to_non_nullable
as int,maxCatchUpDays: null == maxCatchUpDays ? _self.maxCatchUpDays : maxCatchUpDays // ignore: cast_nullable_to_non_nullable
as int,autosaveSeconds: null == autosaveSeconds ? _self.autosaveSeconds : autosaveSeconds // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
