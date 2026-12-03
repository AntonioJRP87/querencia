// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'home_test_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$HomeTestEvent {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HomeTestEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'HomeTestEvent()';
}


}

/// @nodoc
class $HomeTestEventCopyWith<$Res>  {
$HomeTestEventCopyWith(HomeTestEvent _, $Res Function(HomeTestEvent) __);
}


/// Adds pattern-matching-related methods to [HomeTestEvent].
extension HomeTestEventPatterns on HomeTestEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( HomeTestStarted value)?  started,TResult Function( HomeTestTicked value)?  ticked,required TResult orElse(),}){
final _that = this;
switch (_that) {
case HomeTestStarted() when started != null:
return started(_that);case HomeTestTicked() when ticked != null:
return ticked(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( HomeTestStarted value)  started,required TResult Function( HomeTestTicked value)  ticked,}){
final _that = this;
switch (_that) {
case HomeTestStarted():
return started(_that);case HomeTestTicked():
return ticked(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( HomeTestStarted value)?  started,TResult? Function( HomeTestTicked value)?  ticked,}){
final _that = this;
switch (_that) {
case HomeTestStarted() when started != null:
return started(_that);case HomeTestTicked() when ticked != null:
return ticked(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( CatchUp catchUp)?  started,TResult Function()?  ticked,required TResult orElse(),}) {final _that = this;
switch (_that) {
case HomeTestStarted() when started != null:
return started(_that.catchUp);case HomeTestTicked() when ticked != null:
return ticked();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( CatchUp catchUp)  started,required TResult Function()  ticked,}) {final _that = this;
switch (_that) {
case HomeTestStarted():
return started(_that.catchUp);case HomeTestTicked():
return ticked();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( CatchUp catchUp)?  started,TResult? Function()?  ticked,}) {final _that = this;
switch (_that) {
case HomeTestStarted() when started != null:
return started(_that.catchUp);case HomeTestTicked() when ticked != null:
return ticked();case _:
  return null;

}
}

}

/// @nodoc


class HomeTestStarted implements HomeTestEvent {
  const HomeTestStarted(this.catchUp);
  

 final  CatchUp catchUp;

/// Create a copy of HomeTestEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HomeTestStartedCopyWith<HomeTestStarted> get copyWith => _$HomeTestStartedCopyWithImpl<HomeTestStarted>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HomeTestStarted&&(identical(other.catchUp, catchUp) || other.catchUp == catchUp));
}


@override
int get hashCode => Object.hash(runtimeType,catchUp);

@override
String toString() {
  return 'HomeTestEvent.started(catchUp: $catchUp)';
}


}

/// @nodoc
abstract mixin class $HomeTestStartedCopyWith<$Res> implements $HomeTestEventCopyWith<$Res> {
  factory $HomeTestStartedCopyWith(HomeTestStarted value, $Res Function(HomeTestStarted) _then) = _$HomeTestStartedCopyWithImpl;
@useResult
$Res call({
 CatchUp catchUp
});


$CatchUpCopyWith<$Res> get catchUp;

}
/// @nodoc
class _$HomeTestStartedCopyWithImpl<$Res>
    implements $HomeTestStartedCopyWith<$Res> {
  _$HomeTestStartedCopyWithImpl(this._self, this._then);

  final HomeTestStarted _self;
  final $Res Function(HomeTestStarted) _then;

/// Create a copy of HomeTestEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? catchUp = null,}) {
  return _then(HomeTestStarted(
null == catchUp ? _self.catchUp : catchUp // ignore: cast_nullable_to_non_nullable
as CatchUp,
  ));
}

/// Create a copy of HomeTestEvent
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CatchUpCopyWith<$Res> get catchUp {
  
  return $CatchUpCopyWith<$Res>(_self.catchUp, (value) {
    return _then(_self.copyWith(catchUp: value));
  });
}
}

/// @nodoc


class HomeTestTicked implements HomeTestEvent {
  const HomeTestTicked();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HomeTestTicked);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'HomeTestEvent.ticked()';
}


}




// dart format on
