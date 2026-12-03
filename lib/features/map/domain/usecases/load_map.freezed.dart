// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'load_map.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$LoadMapParams {

 String get fileName; bool get requireStart; bool get requireWalkable;
/// Create a copy of LoadMapParams
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LoadMapParamsCopyWith<LoadMapParams> get copyWith => _$LoadMapParamsCopyWithImpl<LoadMapParams>(this as LoadMapParams, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LoadMapParams&&(identical(other.fileName, fileName) || other.fileName == fileName)&&(identical(other.requireStart, requireStart) || other.requireStart == requireStart)&&(identical(other.requireWalkable, requireWalkable) || other.requireWalkable == requireWalkable));
}


@override
int get hashCode => Object.hash(runtimeType,fileName,requireStart,requireWalkable);

@override
String toString() {
  return 'LoadMapParams(fileName: $fileName, requireStart: $requireStart, requireWalkable: $requireWalkable)';
}


}

/// @nodoc
abstract mixin class $LoadMapParamsCopyWith<$Res>  {
  factory $LoadMapParamsCopyWith(LoadMapParams value, $Res Function(LoadMapParams) _then) = _$LoadMapParamsCopyWithImpl;
@useResult
$Res call({
 String fileName, bool requireStart, bool requireWalkable
});




}
/// @nodoc
class _$LoadMapParamsCopyWithImpl<$Res>
    implements $LoadMapParamsCopyWith<$Res> {
  _$LoadMapParamsCopyWithImpl(this._self, this._then);

  final LoadMapParams _self;
  final $Res Function(LoadMapParams) _then;

/// Create a copy of LoadMapParams
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? fileName = null,Object? requireStart = null,Object? requireWalkable = null,}) {
  return _then(_self.copyWith(
fileName: null == fileName ? _self.fileName : fileName // ignore: cast_nullable_to_non_nullable
as String,requireStart: null == requireStart ? _self.requireStart : requireStart // ignore: cast_nullable_to_non_nullable
as bool,requireWalkable: null == requireWalkable ? _self.requireWalkable : requireWalkable // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [LoadMapParams].
extension LoadMapParamsPatterns on LoadMapParams {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LoadMapParams value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LoadMapParams() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LoadMapParams value)  $default,){
final _that = this;
switch (_that) {
case _LoadMapParams():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LoadMapParams value)?  $default,){
final _that = this;
switch (_that) {
case _LoadMapParams() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String fileName,  bool requireStart,  bool requireWalkable)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LoadMapParams() when $default != null:
return $default(_that.fileName,_that.requireStart,_that.requireWalkable);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String fileName,  bool requireStart,  bool requireWalkable)  $default,) {final _that = this;
switch (_that) {
case _LoadMapParams():
return $default(_that.fileName,_that.requireStart,_that.requireWalkable);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String fileName,  bool requireStart,  bool requireWalkable)?  $default,) {final _that = this;
switch (_that) {
case _LoadMapParams() when $default != null:
return $default(_that.fileName,_that.requireStart,_that.requireWalkable);case _:
  return null;

}
}

}

/// @nodoc


class _LoadMapParams implements LoadMapParams {
  const _LoadMapParams({required this.fileName, this.requireStart = false, this.requireWalkable = false});
  

@override final  String fileName;
@override@JsonKey() final  bool requireStart;
@override@JsonKey() final  bool requireWalkable;

/// Create a copy of LoadMapParams
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LoadMapParamsCopyWith<_LoadMapParams> get copyWith => __$LoadMapParamsCopyWithImpl<_LoadMapParams>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LoadMapParams&&(identical(other.fileName, fileName) || other.fileName == fileName)&&(identical(other.requireStart, requireStart) || other.requireStart == requireStart)&&(identical(other.requireWalkable, requireWalkable) || other.requireWalkable == requireWalkable));
}


@override
int get hashCode => Object.hash(runtimeType,fileName,requireStart,requireWalkable);

@override
String toString() {
  return 'LoadMapParams(fileName: $fileName, requireStart: $requireStart, requireWalkable: $requireWalkable)';
}


}

/// @nodoc
abstract mixin class _$LoadMapParamsCopyWith<$Res> implements $LoadMapParamsCopyWith<$Res> {
  factory _$LoadMapParamsCopyWith(_LoadMapParams value, $Res Function(_LoadMapParams) _then) = __$LoadMapParamsCopyWithImpl;
@override @useResult
$Res call({
 String fileName, bool requireStart, bool requireWalkable
});




}
/// @nodoc
class __$LoadMapParamsCopyWithImpl<$Res>
    implements _$LoadMapParamsCopyWith<$Res> {
  __$LoadMapParamsCopyWithImpl(this._self, this._then);

  final _LoadMapParams _self;
  final $Res Function(_LoadMapParams) _then;

/// Create a copy of LoadMapParams
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? fileName = null,Object? requireStart = null,Object? requireWalkable = null,}) {
  return _then(_LoadMapParams(
fileName: null == fileName ? _self.fileName : fileName // ignore: cast_nullable_to_non_nullable
as String,requireStart: null == requireStart ? _self.requireStart : requireStart // ignore: cast_nullable_to_non_nullable
as bool,requireWalkable: null == requireWalkable ? _self.requireWalkable : requireWalkable // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
