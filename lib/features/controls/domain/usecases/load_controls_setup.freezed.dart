// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'load_controls_setup.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$LoadControlsSetupParams {

 String get fileName;
/// Create a copy of LoadControlsSetupParams
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LoadControlsSetupParamsCopyWith<LoadControlsSetupParams> get copyWith => _$LoadControlsSetupParamsCopyWithImpl<LoadControlsSetupParams>(this as LoadControlsSetupParams, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LoadControlsSetupParams&&(identical(other.fileName, fileName) || other.fileName == fileName));
}


@override
int get hashCode => Object.hash(runtimeType,fileName);

@override
String toString() {
  return 'LoadControlsSetupParams(fileName: $fileName)';
}


}

/// @nodoc
abstract mixin class $LoadControlsSetupParamsCopyWith<$Res>  {
  factory $LoadControlsSetupParamsCopyWith(LoadControlsSetupParams value, $Res Function(LoadControlsSetupParams) _then) = _$LoadControlsSetupParamsCopyWithImpl;
@useResult
$Res call({
 String fileName
});




}
/// @nodoc
class _$LoadControlsSetupParamsCopyWithImpl<$Res>
    implements $LoadControlsSetupParamsCopyWith<$Res> {
  _$LoadControlsSetupParamsCopyWithImpl(this._self, this._then);

  final LoadControlsSetupParams _self;
  final $Res Function(LoadControlsSetupParams) _then;

/// Create a copy of LoadControlsSetupParams
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? fileName = null,}) {
  return _then(_self.copyWith(
fileName: null == fileName ? _self.fileName : fileName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [LoadControlsSetupParams].
extension LoadControlsSetupParamsPatterns on LoadControlsSetupParams {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LoadControlsSetupParams value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LoadControlsSetupParams() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LoadControlsSetupParams value)  $default,){
final _that = this;
switch (_that) {
case _LoadControlsSetupParams():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LoadControlsSetupParams value)?  $default,){
final _that = this;
switch (_that) {
case _LoadControlsSetupParams() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String fileName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LoadControlsSetupParams() when $default != null:
return $default(_that.fileName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String fileName)  $default,) {final _that = this;
switch (_that) {
case _LoadControlsSetupParams():
return $default(_that.fileName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String fileName)?  $default,) {final _that = this;
switch (_that) {
case _LoadControlsSetupParams() when $default != null:
return $default(_that.fileName);case _:
  return null;

}
}

}

/// @nodoc


class _LoadControlsSetupParams implements LoadControlsSetupParams {
  const _LoadControlsSetupParams({required this.fileName});
  

@override final  String fileName;

/// Create a copy of LoadControlsSetupParams
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LoadControlsSetupParamsCopyWith<_LoadControlsSetupParams> get copyWith => __$LoadControlsSetupParamsCopyWithImpl<_LoadControlsSetupParams>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LoadControlsSetupParams&&(identical(other.fileName, fileName) || other.fileName == fileName));
}


@override
int get hashCode => Object.hash(runtimeType,fileName);

@override
String toString() {
  return 'LoadControlsSetupParams(fileName: $fileName)';
}


}

/// @nodoc
abstract mixin class _$LoadControlsSetupParamsCopyWith<$Res> implements $LoadControlsSetupParamsCopyWith<$Res> {
  factory _$LoadControlsSetupParamsCopyWith(_LoadControlsSetupParams value, $Res Function(_LoadControlsSetupParams) _then) = __$LoadControlsSetupParamsCopyWithImpl;
@override @useResult
$Res call({
 String fileName
});




}
/// @nodoc
class __$LoadControlsSetupParamsCopyWithImpl<$Res>
    implements _$LoadControlsSetupParamsCopyWith<$Res> {
  __$LoadControlsSetupParamsCopyWithImpl(this._self, this._then);

  final _LoadControlsSetupParams _self;
  final $Res Function(_LoadControlsSetupParams) _then;

/// Create a copy of LoadControlsSetupParams
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? fileName = null,}) {
  return _then(_LoadControlsSetupParams(
fileName: null == fileName ? _self.fileName : fileName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
