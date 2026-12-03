// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'design_data_issue.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DesignDataIssue {

 String get file; String get path; String get reason;
/// Create a copy of DesignDataIssue
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DesignDataIssueCopyWith<DesignDataIssue> get copyWith => _$DesignDataIssueCopyWithImpl<DesignDataIssue>(this as DesignDataIssue, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DesignDataIssue&&(identical(other.file, file) || other.file == file)&&(identical(other.path, path) || other.path == path)&&(identical(other.reason, reason) || other.reason == reason));
}


@override
int get hashCode => Object.hash(runtimeType,file,path,reason);



}

/// @nodoc
abstract mixin class $DesignDataIssueCopyWith<$Res>  {
  factory $DesignDataIssueCopyWith(DesignDataIssue value, $Res Function(DesignDataIssue) _then) = _$DesignDataIssueCopyWithImpl;
@useResult
$Res call({
 String file, String path, String reason
});




}
/// @nodoc
class _$DesignDataIssueCopyWithImpl<$Res>
    implements $DesignDataIssueCopyWith<$Res> {
  _$DesignDataIssueCopyWithImpl(this._self, this._then);

  final DesignDataIssue _self;
  final $Res Function(DesignDataIssue) _then;

/// Create a copy of DesignDataIssue
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? file = null,Object? path = null,Object? reason = null,}) {
  return _then(_self.copyWith(
file: null == file ? _self.file : file // ignore: cast_nullable_to_non_nullable
as String,path: null == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [DesignDataIssue].
extension DesignDataIssuePatterns on DesignDataIssue {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DesignDataIssue value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DesignDataIssue() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DesignDataIssue value)  $default,){
final _that = this;
switch (_that) {
case _DesignDataIssue():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DesignDataIssue value)?  $default,){
final _that = this;
switch (_that) {
case _DesignDataIssue() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String file,  String path,  String reason)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DesignDataIssue() when $default != null:
return $default(_that.file,_that.path,_that.reason);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String file,  String path,  String reason)  $default,) {final _that = this;
switch (_that) {
case _DesignDataIssue():
return $default(_that.file,_that.path,_that.reason);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String file,  String path,  String reason)?  $default,) {final _that = this;
switch (_that) {
case _DesignDataIssue() when $default != null:
return $default(_that.file,_that.path,_that.reason);case _:
  return null;

}
}

}

/// @nodoc


class _DesignDataIssue extends DesignDataIssue {
  const _DesignDataIssue({required this.file, required this.path, required this.reason}): super._();
  

@override final  String file;
@override final  String path;
@override final  String reason;

/// Create a copy of DesignDataIssue
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DesignDataIssueCopyWith<_DesignDataIssue> get copyWith => __$DesignDataIssueCopyWithImpl<_DesignDataIssue>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DesignDataIssue&&(identical(other.file, file) || other.file == file)&&(identical(other.path, path) || other.path == path)&&(identical(other.reason, reason) || other.reason == reason));
}


@override
int get hashCode => Object.hash(runtimeType,file,path,reason);



}

/// @nodoc
abstract mixin class _$DesignDataIssueCopyWith<$Res> implements $DesignDataIssueCopyWith<$Res> {
  factory _$DesignDataIssueCopyWith(_DesignDataIssue value, $Res Function(_DesignDataIssue) _then) = __$DesignDataIssueCopyWithImpl;
@override @useResult
$Res call({
 String file, String path, String reason
});




}
/// @nodoc
class __$DesignDataIssueCopyWithImpl<$Res>
    implements _$DesignDataIssueCopyWith<$Res> {
  __$DesignDataIssueCopyWithImpl(this._self, this._then);

  final _DesignDataIssue _self;
  final $Res Function(_DesignDataIssue) _then;

/// Create a copy of DesignDataIssue
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? file = null,Object? path = null,Object? reason = null,}) {
  return _then(_DesignDataIssue(
file: null == file ? _self.file : file // ignore: cast_nullable_to_non_nullable
as String,path: null == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
