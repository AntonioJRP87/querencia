// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'action_candidate.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ActionCandidate {

 String get id; ActionDefinition get definition; Footprint get footprint; double get depth;
/// Create a copy of ActionCandidate
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ActionCandidateCopyWith<ActionCandidate> get copyWith => _$ActionCandidateCopyWithImpl<ActionCandidate>(this as ActionCandidate, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ActionCandidate&&(identical(other.id, id) || other.id == id)&&(identical(other.definition, definition) || other.definition == definition)&&(identical(other.footprint, footprint) || other.footprint == footprint)&&(identical(other.depth, depth) || other.depth == depth));
}


@override
int get hashCode => Object.hash(runtimeType,id,definition,footprint,depth);

@override
String toString() {
  return 'ActionCandidate(id: $id, definition: $definition, footprint: $footprint, depth: $depth)';
}


}

/// @nodoc
abstract mixin class $ActionCandidateCopyWith<$Res>  {
  factory $ActionCandidateCopyWith(ActionCandidate value, $Res Function(ActionCandidate) _then) = _$ActionCandidateCopyWithImpl;
@useResult
$Res call({
 String id, ActionDefinition definition, Footprint footprint, double depth
});


$ActionDefinitionCopyWith<$Res> get definition;$FootprintCopyWith<$Res> get footprint;

}
/// @nodoc
class _$ActionCandidateCopyWithImpl<$Res>
    implements $ActionCandidateCopyWith<$Res> {
  _$ActionCandidateCopyWithImpl(this._self, this._then);

  final ActionCandidate _self;
  final $Res Function(ActionCandidate) _then;

/// Create a copy of ActionCandidate
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? definition = null,Object? footprint = null,Object? depth = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,definition: null == definition ? _self.definition : definition // ignore: cast_nullable_to_non_nullable
as ActionDefinition,footprint: null == footprint ? _self.footprint : footprint // ignore: cast_nullable_to_non_nullable
as Footprint,depth: null == depth ? _self.depth : depth // ignore: cast_nullable_to_non_nullable
as double,
  ));
}
/// Create a copy of ActionCandidate
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ActionDefinitionCopyWith<$Res> get definition {
  
  return $ActionDefinitionCopyWith<$Res>(_self.definition, (value) {
    return _then(_self.copyWith(definition: value));
  });
}/// Create a copy of ActionCandidate
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FootprintCopyWith<$Res> get footprint {
  
  return $FootprintCopyWith<$Res>(_self.footprint, (value) {
    return _then(_self.copyWith(footprint: value));
  });
}
}


/// Adds pattern-matching-related methods to [ActionCandidate].
extension ActionCandidatePatterns on ActionCandidate {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ActionCandidate value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ActionCandidate() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ActionCandidate value)  $default,){
final _that = this;
switch (_that) {
case _ActionCandidate():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ActionCandidate value)?  $default,){
final _that = this;
switch (_that) {
case _ActionCandidate() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  ActionDefinition definition,  Footprint footprint,  double depth)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ActionCandidate() when $default != null:
return $default(_that.id,_that.definition,_that.footprint,_that.depth);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  ActionDefinition definition,  Footprint footprint,  double depth)  $default,) {final _that = this;
switch (_that) {
case _ActionCandidate():
return $default(_that.id,_that.definition,_that.footprint,_that.depth);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  ActionDefinition definition,  Footprint footprint,  double depth)?  $default,) {final _that = this;
switch (_that) {
case _ActionCandidate() when $default != null:
return $default(_that.id,_that.definition,_that.footprint,_that.depth);case _:
  return null;

}
}

}

/// @nodoc


class _ActionCandidate implements ActionCandidate {
  const _ActionCandidate({required this.id, required this.definition, required this.footprint, required this.depth});
  

@override final  String id;
@override final  ActionDefinition definition;
@override final  Footprint footprint;
@override final  double depth;

/// Create a copy of ActionCandidate
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ActionCandidateCopyWith<_ActionCandidate> get copyWith => __$ActionCandidateCopyWithImpl<_ActionCandidate>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ActionCandidate&&(identical(other.id, id) || other.id == id)&&(identical(other.definition, definition) || other.definition == definition)&&(identical(other.footprint, footprint) || other.footprint == footprint)&&(identical(other.depth, depth) || other.depth == depth));
}


@override
int get hashCode => Object.hash(runtimeType,id,definition,footprint,depth);

@override
String toString() {
  return 'ActionCandidate(id: $id, definition: $definition, footprint: $footprint, depth: $depth)';
}


}

/// @nodoc
abstract mixin class _$ActionCandidateCopyWith<$Res> implements $ActionCandidateCopyWith<$Res> {
  factory _$ActionCandidateCopyWith(_ActionCandidate value, $Res Function(_ActionCandidate) _then) = __$ActionCandidateCopyWithImpl;
@override @useResult
$Res call({
 String id, ActionDefinition definition, Footprint footprint, double depth
});


@override $ActionDefinitionCopyWith<$Res> get definition;@override $FootprintCopyWith<$Res> get footprint;

}
/// @nodoc
class __$ActionCandidateCopyWithImpl<$Res>
    implements _$ActionCandidateCopyWith<$Res> {
  __$ActionCandidateCopyWithImpl(this._self, this._then);

  final _ActionCandidate _self;
  final $Res Function(_ActionCandidate) _then;

/// Create a copy of ActionCandidate
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? definition = null,Object? footprint = null,Object? depth = null,}) {
  return _then(_ActionCandidate(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,definition: null == definition ? _self.definition : definition // ignore: cast_nullable_to_non_nullable
as ActionDefinition,footprint: null == footprint ? _self.footprint : footprint // ignore: cast_nullable_to_non_nullable
as Footprint,depth: null == depth ? _self.depth : depth // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

/// Create a copy of ActionCandidate
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ActionDefinitionCopyWith<$Res> get definition {
  
  return $ActionDefinitionCopyWith<$Res>(_self.definition, (value) {
    return _then(_self.copyWith(definition: value));
  });
}/// Create a copy of ActionCandidate
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FootprintCopyWith<$Res> get footprint {
  
  return $FootprintCopyWith<$Res>(_self.footprint, (value) {
    return _then(_self.copyWith(footprint: value));
  });
}
}

// dart format on
