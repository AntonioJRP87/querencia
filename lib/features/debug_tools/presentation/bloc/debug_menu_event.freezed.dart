// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'debug_menu_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DebugMenuEvent {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DebugMenuEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'DebugMenuEvent()';
}


}

/// @nodoc
class $DebugMenuEventCopyWith<$Res>  {
$DebugMenuEventCopyWith(DebugMenuEvent _, $Res Function(DebugMenuEvent) __);
}


/// Adds pattern-matching-related methods to [DebugMenuEvent].
extension DebugMenuEventPatterns on DebugMenuEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( DebugSpeedSelected value)?  speedSelected,TResult Function( DebugDaysSkipped value)?  daysSkipped,TResult Function( DebugAbsenceSimulated value)?  absenceSimulated,TResult Function( DebugLanguageSelected value)?  languageSelected,required TResult orElse(),}){
final _that = this;
switch (_that) {
case DebugSpeedSelected() when speedSelected != null:
return speedSelected(_that);case DebugDaysSkipped() when daysSkipped != null:
return daysSkipped(_that);case DebugAbsenceSimulated() when absenceSimulated != null:
return absenceSimulated(_that);case DebugLanguageSelected() when languageSelected != null:
return languageSelected(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( DebugSpeedSelected value)  speedSelected,required TResult Function( DebugDaysSkipped value)  daysSkipped,required TResult Function( DebugAbsenceSimulated value)  absenceSimulated,required TResult Function( DebugLanguageSelected value)  languageSelected,}){
final _that = this;
switch (_that) {
case DebugSpeedSelected():
return speedSelected(_that);case DebugDaysSkipped():
return daysSkipped(_that);case DebugAbsenceSimulated():
return absenceSimulated(_that);case DebugLanguageSelected():
return languageSelected(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( DebugSpeedSelected value)?  speedSelected,TResult? Function( DebugDaysSkipped value)?  daysSkipped,TResult? Function( DebugAbsenceSimulated value)?  absenceSimulated,TResult? Function( DebugLanguageSelected value)?  languageSelected,}){
final _that = this;
switch (_that) {
case DebugSpeedSelected() when speedSelected != null:
return speedSelected(_that);case DebugDaysSkipped() when daysSkipped != null:
return daysSkipped(_that);case DebugAbsenceSimulated() when absenceSimulated != null:
return absenceSimulated(_that);case DebugLanguageSelected() when languageSelected != null:
return languageSelected(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( int speed)?  speedSelected,TResult Function( int days)?  daysSkipped,TResult Function( int days)?  absenceSimulated,TResult Function( AppLanguage language)?  languageSelected,required TResult orElse(),}) {final _that = this;
switch (_that) {
case DebugSpeedSelected() when speedSelected != null:
return speedSelected(_that.speed);case DebugDaysSkipped() when daysSkipped != null:
return daysSkipped(_that.days);case DebugAbsenceSimulated() when absenceSimulated != null:
return absenceSimulated(_that.days);case DebugLanguageSelected() when languageSelected != null:
return languageSelected(_that.language);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( int speed)  speedSelected,required TResult Function( int days)  daysSkipped,required TResult Function( int days)  absenceSimulated,required TResult Function( AppLanguage language)  languageSelected,}) {final _that = this;
switch (_that) {
case DebugSpeedSelected():
return speedSelected(_that.speed);case DebugDaysSkipped():
return daysSkipped(_that.days);case DebugAbsenceSimulated():
return absenceSimulated(_that.days);case DebugLanguageSelected():
return languageSelected(_that.language);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( int speed)?  speedSelected,TResult? Function( int days)?  daysSkipped,TResult? Function( int days)?  absenceSimulated,TResult? Function( AppLanguage language)?  languageSelected,}) {final _that = this;
switch (_that) {
case DebugSpeedSelected() when speedSelected != null:
return speedSelected(_that.speed);case DebugDaysSkipped() when daysSkipped != null:
return daysSkipped(_that.days);case DebugAbsenceSimulated() when absenceSimulated != null:
return absenceSimulated(_that.days);case DebugLanguageSelected() when languageSelected != null:
return languageSelected(_that.language);case _:
  return null;

}
}

}

/// @nodoc


class DebugSpeedSelected implements DebugMenuEvent {
  const DebugSpeedSelected(this.speed);
  

 final  int speed;

/// Create a copy of DebugMenuEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DebugSpeedSelectedCopyWith<DebugSpeedSelected> get copyWith => _$DebugSpeedSelectedCopyWithImpl<DebugSpeedSelected>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DebugSpeedSelected&&(identical(other.speed, speed) || other.speed == speed));
}


@override
int get hashCode => Object.hash(runtimeType,speed);

@override
String toString() {
  return 'DebugMenuEvent.speedSelected(speed: $speed)';
}


}

/// @nodoc
abstract mixin class $DebugSpeedSelectedCopyWith<$Res> implements $DebugMenuEventCopyWith<$Res> {
  factory $DebugSpeedSelectedCopyWith(DebugSpeedSelected value, $Res Function(DebugSpeedSelected) _then) = _$DebugSpeedSelectedCopyWithImpl;
@useResult
$Res call({
 int speed
});




}
/// @nodoc
class _$DebugSpeedSelectedCopyWithImpl<$Res>
    implements $DebugSpeedSelectedCopyWith<$Res> {
  _$DebugSpeedSelectedCopyWithImpl(this._self, this._then);

  final DebugSpeedSelected _self;
  final $Res Function(DebugSpeedSelected) _then;

/// Create a copy of DebugMenuEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? speed = null,}) {
  return _then(DebugSpeedSelected(
null == speed ? _self.speed : speed // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class DebugDaysSkipped implements DebugMenuEvent {
  const DebugDaysSkipped(this.days);
  

 final  int days;

/// Create a copy of DebugMenuEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DebugDaysSkippedCopyWith<DebugDaysSkipped> get copyWith => _$DebugDaysSkippedCopyWithImpl<DebugDaysSkipped>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DebugDaysSkipped&&(identical(other.days, days) || other.days == days));
}


@override
int get hashCode => Object.hash(runtimeType,days);

@override
String toString() {
  return 'DebugMenuEvent.daysSkipped(days: $days)';
}


}

/// @nodoc
abstract mixin class $DebugDaysSkippedCopyWith<$Res> implements $DebugMenuEventCopyWith<$Res> {
  factory $DebugDaysSkippedCopyWith(DebugDaysSkipped value, $Res Function(DebugDaysSkipped) _then) = _$DebugDaysSkippedCopyWithImpl;
@useResult
$Res call({
 int days
});




}
/// @nodoc
class _$DebugDaysSkippedCopyWithImpl<$Res>
    implements $DebugDaysSkippedCopyWith<$Res> {
  _$DebugDaysSkippedCopyWithImpl(this._self, this._then);

  final DebugDaysSkipped _self;
  final $Res Function(DebugDaysSkipped) _then;

/// Create a copy of DebugMenuEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? days = null,}) {
  return _then(DebugDaysSkipped(
null == days ? _self.days : days // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class DebugAbsenceSimulated implements DebugMenuEvent {
  const DebugAbsenceSimulated(this.days);
  

 final  int days;

/// Create a copy of DebugMenuEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DebugAbsenceSimulatedCopyWith<DebugAbsenceSimulated> get copyWith => _$DebugAbsenceSimulatedCopyWithImpl<DebugAbsenceSimulated>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DebugAbsenceSimulated&&(identical(other.days, days) || other.days == days));
}


@override
int get hashCode => Object.hash(runtimeType,days);

@override
String toString() {
  return 'DebugMenuEvent.absenceSimulated(days: $days)';
}


}

/// @nodoc
abstract mixin class $DebugAbsenceSimulatedCopyWith<$Res> implements $DebugMenuEventCopyWith<$Res> {
  factory $DebugAbsenceSimulatedCopyWith(DebugAbsenceSimulated value, $Res Function(DebugAbsenceSimulated) _then) = _$DebugAbsenceSimulatedCopyWithImpl;
@useResult
$Res call({
 int days
});




}
/// @nodoc
class _$DebugAbsenceSimulatedCopyWithImpl<$Res>
    implements $DebugAbsenceSimulatedCopyWith<$Res> {
  _$DebugAbsenceSimulatedCopyWithImpl(this._self, this._then);

  final DebugAbsenceSimulated _self;
  final $Res Function(DebugAbsenceSimulated) _then;

/// Create a copy of DebugMenuEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? days = null,}) {
  return _then(DebugAbsenceSimulated(
null == days ? _self.days : days // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class DebugLanguageSelected implements DebugMenuEvent {
  const DebugLanguageSelected(this.language);
  

 final  AppLanguage language;

/// Create a copy of DebugMenuEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DebugLanguageSelectedCopyWith<DebugLanguageSelected> get copyWith => _$DebugLanguageSelectedCopyWithImpl<DebugLanguageSelected>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DebugLanguageSelected&&(identical(other.language, language) || other.language == language));
}


@override
int get hashCode => Object.hash(runtimeType,language);

@override
String toString() {
  return 'DebugMenuEvent.languageSelected(language: $language)';
}


}

/// @nodoc
abstract mixin class $DebugLanguageSelectedCopyWith<$Res> implements $DebugMenuEventCopyWith<$Res> {
  factory $DebugLanguageSelectedCopyWith(DebugLanguageSelected value, $Res Function(DebugLanguageSelected) _then) = _$DebugLanguageSelectedCopyWithImpl;
@useResult
$Res call({
 AppLanguage language
});




}
/// @nodoc
class _$DebugLanguageSelectedCopyWithImpl<$Res>
    implements $DebugLanguageSelectedCopyWith<$Res> {
  _$DebugLanguageSelectedCopyWithImpl(this._self, this._then);

  final DebugLanguageSelected _self;
  final $Res Function(DebugLanguageSelected) _then;

/// Create a copy of DebugMenuEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? language = null,}) {
  return _then(DebugLanguageSelected(
null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as AppLanguage,
  ));
}


}

// dart format on
