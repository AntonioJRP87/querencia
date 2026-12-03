// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'autosave_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AutosaveEvent {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AutosaveEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'AutosaveEvent()';
}


}

/// @nodoc
class $AutosaveEventCopyWith<$Res>  {
$AutosaveEventCopyWith(AutosaveEvent _, $Res Function(AutosaveEvent) __);
}


/// Adds pattern-matching-related methods to [AutosaveEvent].
extension AutosaveEventPatterns on AutosaveEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( AutosaveStarted value)?  started,TResult Function( AutosaveSuspended value)?  suspended,TResult Function( AutosaveTicked value)?  ticked,TResult Function( AppLifecycleChanged value)?  lifecycleChanged,required TResult orElse(),}){
final _that = this;
switch (_that) {
case AutosaveStarted() when started != null:
return started(_that);case AutosaveSuspended() when suspended != null:
return suspended(_that);case AutosaveTicked() when ticked != null:
return ticked(_that);case AppLifecycleChanged() when lifecycleChanged != null:
return lifecycleChanged(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( AutosaveStarted value)  started,required TResult Function( AutosaveSuspended value)  suspended,required TResult Function( AutosaveTicked value)  ticked,required TResult Function( AppLifecycleChanged value)  lifecycleChanged,}){
final _that = this;
switch (_that) {
case AutosaveStarted():
return started(_that);case AutosaveSuspended():
return suspended(_that);case AutosaveTicked():
return ticked(_that);case AppLifecycleChanged():
return lifecycleChanged(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( AutosaveStarted value)?  started,TResult? Function( AutosaveSuspended value)?  suspended,TResult? Function( AutosaveTicked value)?  ticked,TResult? Function( AppLifecycleChanged value)?  lifecycleChanged,}){
final _that = this;
switch (_that) {
case AutosaveStarted() when started != null:
return started(_that);case AutosaveSuspended() when suspended != null:
return suspended(_that);case AutosaveTicked() when ticked != null:
return ticked(_that);case AppLifecycleChanged() when lifecycleChanged != null:
return lifecycleChanged(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  started,TResult Function()?  suspended,TResult Function()?  ticked,TResult Function( AppLifecycleState state)?  lifecycleChanged,required TResult orElse(),}) {final _that = this;
switch (_that) {
case AutosaveStarted() when started != null:
return started();case AutosaveSuspended() when suspended != null:
return suspended();case AutosaveTicked() when ticked != null:
return ticked();case AppLifecycleChanged() when lifecycleChanged != null:
return lifecycleChanged(_that.state);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  started,required TResult Function()  suspended,required TResult Function()  ticked,required TResult Function( AppLifecycleState state)  lifecycleChanged,}) {final _that = this;
switch (_that) {
case AutosaveStarted():
return started();case AutosaveSuspended():
return suspended();case AutosaveTicked():
return ticked();case AppLifecycleChanged():
return lifecycleChanged(_that.state);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  started,TResult? Function()?  suspended,TResult? Function()?  ticked,TResult? Function( AppLifecycleState state)?  lifecycleChanged,}) {final _that = this;
switch (_that) {
case AutosaveStarted() when started != null:
return started();case AutosaveSuspended() when suspended != null:
return suspended();case AutosaveTicked() when ticked != null:
return ticked();case AppLifecycleChanged() when lifecycleChanged != null:
return lifecycleChanged(_that.state);case _:
  return null;

}
}

}

/// @nodoc


class AutosaveStarted implements AutosaveEvent {
  const AutosaveStarted();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AutosaveStarted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'AutosaveEvent.started()';
}


}




/// @nodoc


class AutosaveSuspended implements AutosaveEvent {
  const AutosaveSuspended();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AutosaveSuspended);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'AutosaveEvent.suspended()';
}


}




/// @nodoc


class AutosaveTicked implements AutosaveEvent {
  const AutosaveTicked();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AutosaveTicked);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'AutosaveEvent.ticked()';
}


}




/// @nodoc


class AppLifecycleChanged implements AutosaveEvent {
  const AppLifecycleChanged(this.state);
  

 final  AppLifecycleState state;

/// Create a copy of AutosaveEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppLifecycleChangedCopyWith<AppLifecycleChanged> get copyWith => _$AppLifecycleChangedCopyWithImpl<AppLifecycleChanged>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppLifecycleChanged&&(identical(other.state, state) || other.state == state));
}


@override
int get hashCode => Object.hash(runtimeType,state);

@override
String toString() {
  return 'AutosaveEvent.lifecycleChanged(state: $state)';
}


}

/// @nodoc
abstract mixin class $AppLifecycleChangedCopyWith<$Res> implements $AutosaveEventCopyWith<$Res> {
  factory $AppLifecycleChangedCopyWith(AppLifecycleChanged value, $Res Function(AppLifecycleChanged) _then) = _$AppLifecycleChangedCopyWithImpl;
@useResult
$Res call({
 AppLifecycleState state
});




}
/// @nodoc
class _$AppLifecycleChangedCopyWithImpl<$Res>
    implements $AppLifecycleChangedCopyWith<$Res> {
  _$AppLifecycleChangedCopyWithImpl(this._self, this._then);

  final AppLifecycleChanged _self;
  final $Res Function(AppLifecycleChanged) _then;

/// Create a copy of AutosaveEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? state = null,}) {
  return _then(AppLifecycleChanged(
null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as AppLifecycleState,
  ));
}


}

// dart format on
