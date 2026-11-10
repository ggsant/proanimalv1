// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'animal_filters.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AnimalFilters {

/// Texto digitado na busca (nome, raça ou cidade).
 String get query; AnimalSpecies? get species; AnimalSize? get size; AnimalSex? get sex; AnimalAgeGroup? get ageGroup;
/// Create a copy of AnimalFilters
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AnimalFiltersCopyWith<AnimalFilters> get copyWith => _$AnimalFiltersCopyWithImpl<AnimalFilters>(this as AnimalFilters, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AnimalFilters;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AnimalFilters&&(identical(other.query, _this.query) || other.query == _this.query)&&(identical(other.species, _this.species) || other.species == _this.species)&&(identical(other.size, _this.size) || other.size == _this.size)&&(identical(other.sex, _this.sex) || other.sex == _this.sex)&&(identical(other.ageGroup, _this.ageGroup) || other.ageGroup == _this.ageGroup));
}


@override
int get hashCode {
  final _this = this as AnimalFilters;
  return Object.hash(runtimeType,_this.query,_this.species,_this.size,_this.sex,_this.ageGroup);
}

@override
String toString() {
  final _this = this as AnimalFilters;
  return 'AnimalFilters(query: ${_this.query}, species: ${_this.species}, size: ${_this.size}, sex: ${_this.sex}, ageGroup: ${_this.ageGroup})';
}


}

/// @nodoc
abstract mixin class $AnimalFiltersCopyWith<$Res>  {
  factory $AnimalFiltersCopyWith(AnimalFilters value, $Res Function(AnimalFilters) _then) = _$AnimalFiltersCopyWithImpl;
@useResult
$Res call({
 String query, AnimalSpecies? species, AnimalSize? size, AnimalSex? sex, AnimalAgeGroup? ageGroup
});




}
/// @nodoc
class _$AnimalFiltersCopyWithImpl<$Res>
    implements $AnimalFiltersCopyWith<$Res> {
  _$AnimalFiltersCopyWithImpl(this._self, this._then);

  final AnimalFilters _self;
  final $Res Function(AnimalFilters) _then;

/// Create a copy of AnimalFilters
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? query = null,Object? species = freezed,Object? size = freezed,Object? sex = freezed,Object? ageGroup = freezed,}) {
  return _then(AnimalFilters(
query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,species: freezed == species ? _self.species : species // ignore: cast_nullable_to_non_nullable
as AnimalSpecies?,size: freezed == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as AnimalSize?,sex: freezed == sex ? _self.sex : sex // ignore: cast_nullable_to_non_nullable
as AnimalSex?,ageGroup: freezed == ageGroup ? _self.ageGroup : ageGroup // ignore: cast_nullable_to_non_nullable
as AnimalAgeGroup?,
  ));
}

}


/// Adds pattern-matching-related methods to [AnimalFilters].
extension AnimalFiltersPatterns on AnimalFilters {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AnimalFilters value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AnimalFilters() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AnimalFilters value)  $default,){
final _that = this;
switch (_that) {
case _AnimalFilters():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AnimalFilters value)?  $default,){
final _that = this;
switch (_that) {
case _AnimalFilters() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String query,  AnimalSpecies? species,  AnimalSize? size,  AnimalSex? sex,  AnimalAgeGroup? ageGroup)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AnimalFilters() when $default != null:
return $default(_that.query,_that.species,_that.size,_that.sex,_that.ageGroup);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String query,  AnimalSpecies? species,  AnimalSize? size,  AnimalSex? sex,  AnimalAgeGroup? ageGroup)  $default,) {final _that = this;
switch (_that) {
case _AnimalFilters():
return $default(_that.query,_that.species,_that.size,_that.sex,_that.ageGroup);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String query,  AnimalSpecies? species,  AnimalSize? size,  AnimalSex? sex,  AnimalAgeGroup? ageGroup)?  $default,) {final _that = this;
switch (_that) {
case _AnimalFilters() when $default != null:
return $default(_that.query,_that.species,_that.size,_that.sex,_that.ageGroup);case _:
  return null;

}
}

}

/// @nodoc


class _AnimalFilters extends AnimalFilters {
  const _AnimalFilters({this.query = '', this.species, this.size, this.sex, this.ageGroup}): super._();
  

/// Texto digitado na busca (nome, raça ou cidade).
@override@JsonKey() final  String query;
@override final  AnimalSpecies? species;
@override final  AnimalSize? size;
@override final  AnimalSex? sex;
@override final  AnimalAgeGroup? ageGroup;

/// Create a copy of AnimalFilters
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AnimalFiltersCopyWith<_AnimalFilters> get copyWith => __$AnimalFiltersCopyWithImpl<_AnimalFilters>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AnimalFilters&&(identical(other.query, query) || other.query == query)&&(identical(other.species, species) || other.species == species)&&(identical(other.size, size) || other.size == size)&&(identical(other.sex, sex) || other.sex == sex)&&(identical(other.ageGroup, ageGroup) || other.ageGroup == ageGroup));
}


@override
int get hashCode {
    return Object.hash(runtimeType,query,species,size,sex,ageGroup);
}

@override
String toString() {
    return 'AnimalFilters(query: $query, species: $species, size: $size, sex: $sex, ageGroup: $ageGroup)';
}


}

/// @nodoc
abstract mixin class _$AnimalFiltersCopyWith<$Res> implements $AnimalFiltersCopyWith<$Res> {
  factory _$AnimalFiltersCopyWith(_AnimalFilters value, $Res Function(_AnimalFilters) _then) = __$AnimalFiltersCopyWithImpl;
@override @useResult
$Res call({
 String query, AnimalSpecies? species, AnimalSize? size, AnimalSex? sex, AnimalAgeGroup? ageGroup
});




}
/// @nodoc
class __$AnimalFiltersCopyWithImpl<$Res>
    implements _$AnimalFiltersCopyWith<$Res> {
  __$AnimalFiltersCopyWithImpl(this._self, this._then);

  final _AnimalFilters _self;
  final $Res Function(_AnimalFilters) _then;

/// Create a copy of AnimalFilters
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? query = null,Object? species = freezed,Object? size = freezed,Object? sex = freezed,Object? ageGroup = freezed,}) {
  return _then(_AnimalFilters(
query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,species: freezed == species ? _self.species : species // ignore: cast_nullable_to_non_nullable
as AnimalSpecies?,size: freezed == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as AnimalSize?,sex: freezed == sex ? _self.sex : sex // ignore: cast_nullable_to_non_nullable
as AnimalSex?,ageGroup: freezed == ageGroup ? _self.ageGroup : ageGroup // ignore: cast_nullable_to_non_nullable
as AnimalAgeGroup?,
  ));
}


}

// dart format on
