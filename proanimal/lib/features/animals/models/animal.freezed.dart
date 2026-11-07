// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'animal.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Animal {

/// Identificador local estável: não muda ao editar.
 String get id; String get name; DateTime get updatedAt; AnimalSpecies? get species; AnimalSex? get sex; AnimalSize? get size; AnimalAgeGroup? get ageGroup;/// Idade estimada em anos (opcional).
 int? get ageYears; String get breed; String get description; String get care; String get publicLocation;/// Observações da equipe. Nunca públicas.
 String get internalNotes; List<AnimalPhoto> get photos; String? get mainPhotoId;
/// Create a copy of Animal
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AnimalCopyWith<Animal> get copyWith => _$AnimalCopyWithImpl<Animal>(this as Animal, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Animal;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Animal&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.species, _this.species) || other.species == _this.species)&&(identical(other.sex, _this.sex) || other.sex == _this.sex)&&(identical(other.size, _this.size) || other.size == _this.size)&&(identical(other.ageGroup, _this.ageGroup) || other.ageGroup == _this.ageGroup)&&(identical(other.ageYears, _this.ageYears) || other.ageYears == _this.ageYears)&&(identical(other.breed, _this.breed) || other.breed == _this.breed)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.care, _this.care) || other.care == _this.care)&&(identical(other.publicLocation, _this.publicLocation) || other.publicLocation == _this.publicLocation)&&(identical(other.internalNotes, _this.internalNotes) || other.internalNotes == _this.internalNotes)&&const DeepCollectionEquality().equals(other.photos, _this.photos)&&(identical(other.mainPhotoId, _this.mainPhotoId) || other.mainPhotoId == _this.mainPhotoId));
}


@override
int get hashCode {
  final _this = this as Animal;
  return Object.hash(runtimeType,_this.id,_this.name,_this.updatedAt,_this.species,_this.sex,_this.size,_this.ageGroup,_this.ageYears,_this.breed,_this.description,_this.care,_this.publicLocation,_this.internalNotes,const DeepCollectionEquality().hash(_this.photos),_this.mainPhotoId);
}

@override
String toString() {
  final _this = this as Animal;
  return 'Animal(id: ${_this.id}, name: ${_this.name}, updatedAt: ${_this.updatedAt}, species: ${_this.species}, sex: ${_this.sex}, size: ${_this.size}, ageGroup: ${_this.ageGroup}, ageYears: ${_this.ageYears}, breed: ${_this.breed}, description: ${_this.description}, care: ${_this.care}, publicLocation: ${_this.publicLocation}, internalNotes: ${_this.internalNotes}, photos: ${_this.photos}, mainPhotoId: ${_this.mainPhotoId})';
}


}

/// @nodoc
abstract mixin class $AnimalCopyWith<$Res>  {
  factory $AnimalCopyWith(Animal value, $Res Function(Animal) _then) = _$AnimalCopyWithImpl;
@useResult
$Res call({
 String id, String name, DateTime updatedAt, AnimalSpecies? species, AnimalSex? sex, AnimalSize? size, AnimalAgeGroup? ageGroup, int? ageYears, String breed, String description, String care, String publicLocation, String internalNotes, List<AnimalPhoto> photos, String? mainPhotoId
});




}
/// @nodoc
class _$AnimalCopyWithImpl<$Res>
    implements $AnimalCopyWith<$Res> {
  _$AnimalCopyWithImpl(this._self, this._then);

  final Animal _self;
  final $Res Function(Animal) _then;

/// Create a copy of Animal
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? updatedAt = null,Object? species = freezed,Object? sex = freezed,Object? size = freezed,Object? ageGroup = freezed,Object? ageYears = freezed,Object? breed = null,Object? description = null,Object? care = null,Object? publicLocation = null,Object? internalNotes = null,Object? photos = null,Object? mainPhotoId = freezed,}) {
  return _then(Animal(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,species: freezed == species ? _self.species : species // ignore: cast_nullable_to_non_nullable
as AnimalSpecies?,sex: freezed == sex ? _self.sex : sex // ignore: cast_nullable_to_non_nullable
as AnimalSex?,size: freezed == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as AnimalSize?,ageGroup: freezed == ageGroup ? _self.ageGroup : ageGroup // ignore: cast_nullable_to_non_nullable
as AnimalAgeGroup?,ageYears: freezed == ageYears ? _self.ageYears : ageYears // ignore: cast_nullable_to_non_nullable
as int?,breed: null == breed ? _self.breed : breed // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,care: null == care ? _self.care : care // ignore: cast_nullable_to_non_nullable
as String,publicLocation: null == publicLocation ? _self.publicLocation : publicLocation // ignore: cast_nullable_to_non_nullable
as String,internalNotes: null == internalNotes ? _self.internalNotes : internalNotes // ignore: cast_nullable_to_non_nullable
as String,photos: null == photos ? _self.photos : photos // ignore: cast_nullable_to_non_nullable
as List<AnimalPhoto>,mainPhotoId: freezed == mainPhotoId ? _self.mainPhotoId : mainPhotoId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Animal].
extension AnimalPatterns on Animal {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Animal value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Animal() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Animal value)  $default,){
final _that = this;
switch (_that) {
case _Animal():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Animal value)?  $default,){
final _that = this;
switch (_that) {
case _Animal() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  DateTime updatedAt,  AnimalSpecies? species,  AnimalSex? sex,  AnimalSize? size,  AnimalAgeGroup? ageGroup,  int? ageYears,  String breed,  String description,  String care,  String publicLocation,  String internalNotes,  List<AnimalPhoto> photos,  String? mainPhotoId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Animal() when $default != null:
return $default(_that.id,_that.name,_that.updatedAt,_that.species,_that.sex,_that.size,_that.ageGroup,_that.ageYears,_that.breed,_that.description,_that.care,_that.publicLocation,_that.internalNotes,_that.photos,_that.mainPhotoId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  DateTime updatedAt,  AnimalSpecies? species,  AnimalSex? sex,  AnimalSize? size,  AnimalAgeGroup? ageGroup,  int? ageYears,  String breed,  String description,  String care,  String publicLocation,  String internalNotes,  List<AnimalPhoto> photos,  String? mainPhotoId)  $default,) {final _that = this;
switch (_that) {
case _Animal():
return $default(_that.id,_that.name,_that.updatedAt,_that.species,_that.sex,_that.size,_that.ageGroup,_that.ageYears,_that.breed,_that.description,_that.care,_that.publicLocation,_that.internalNotes,_that.photos,_that.mainPhotoId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  DateTime updatedAt,  AnimalSpecies? species,  AnimalSex? sex,  AnimalSize? size,  AnimalAgeGroup? ageGroup,  int? ageYears,  String breed,  String description,  String care,  String publicLocation,  String internalNotes,  List<AnimalPhoto> photos,  String? mainPhotoId)?  $default,) {final _that = this;
switch (_that) {
case _Animal() when $default != null:
return $default(_that.id,_that.name,_that.updatedAt,_that.species,_that.sex,_that.size,_that.ageGroup,_that.ageYears,_that.breed,_that.description,_that.care,_that.publicLocation,_that.internalNotes,_that.photos,_that.mainPhotoId);case _:
  return null;

}
}

}

/// @nodoc


class _Animal extends Animal {
  const _Animal({required this.id, required this.name, required this.updatedAt, this.species, this.sex, this.size, this.ageGroup, this.ageYears, this.breed = '', this.description = '', this.care = '', this.publicLocation = '', this.internalNotes = '',  List<AnimalPhoto> photos = const <AnimalPhoto>[], this.mainPhotoId}): _photos = photos,super._();
  

/// Identificador local estável: não muda ao editar.
@override final  String id;
@override final  String name;
@override final  DateTime updatedAt;
@override final  AnimalSpecies? species;
@override final  AnimalSex? sex;
@override final  AnimalSize? size;
@override final  AnimalAgeGroup? ageGroup;
/// Idade estimada em anos (opcional).
@override final  int? ageYears;
@override@JsonKey() final  String breed;
@override@JsonKey() final  String description;
@override@JsonKey() final  String care;
@override@JsonKey() final  String publicLocation;
/// Observações da equipe. Nunca públicas.
@override@JsonKey() final  String internalNotes;
 final  List<AnimalPhoto> _photos;
@override@JsonKey() List<AnimalPhoto> get photos {
  if (_photos is EqualUnmodifiableListView) return _photos;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_photos);
}

@override final  String? mainPhotoId;

/// Create a copy of Animal
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AnimalCopyWith<_Animal> get copyWith => __$AnimalCopyWithImpl<_Animal>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Animal&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.species, species) || other.species == species)&&(identical(other.sex, sex) || other.sex == sex)&&(identical(other.size, size) || other.size == size)&&(identical(other.ageGroup, ageGroup) || other.ageGroup == ageGroup)&&(identical(other.ageYears, ageYears) || other.ageYears == ageYears)&&(identical(other.breed, breed) || other.breed == breed)&&(identical(other.description, description) || other.description == description)&&(identical(other.care, care) || other.care == care)&&(identical(other.publicLocation, publicLocation) || other.publicLocation == publicLocation)&&(identical(other.internalNotes, internalNotes) || other.internalNotes == internalNotes)&&const DeepCollectionEquality().equals(other.photos, _photos)&&(identical(other.mainPhotoId, mainPhotoId) || other.mainPhotoId == mainPhotoId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,name,updatedAt,species,sex,size,ageGroup,ageYears,breed,description,care,publicLocation,internalNotes,const DeepCollectionEquality().hash(_photos),mainPhotoId);
}

@override
String toString() {
    return 'Animal(id: $id, name: $name, updatedAt: $updatedAt, species: $species, sex: $sex, size: $size, ageGroup: $ageGroup, ageYears: $ageYears, breed: $breed, description: $description, care: $care, publicLocation: $publicLocation, internalNotes: $internalNotes, photos: $photos, mainPhotoId: $mainPhotoId)';
}


}

/// @nodoc
abstract mixin class _$AnimalCopyWith<$Res> implements $AnimalCopyWith<$Res> {
  factory _$AnimalCopyWith(_Animal value, $Res Function(_Animal) _then) = __$AnimalCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, DateTime updatedAt, AnimalSpecies? species, AnimalSex? sex, AnimalSize? size, AnimalAgeGroup? ageGroup, int? ageYears, String breed, String description, String care, String publicLocation, String internalNotes, List<AnimalPhoto> photos, String? mainPhotoId
});




}
/// @nodoc
class __$AnimalCopyWithImpl<$Res>
    implements _$AnimalCopyWith<$Res> {
  __$AnimalCopyWithImpl(this._self, this._then);

  final _Animal _self;
  final $Res Function(_Animal) _then;

/// Create a copy of Animal
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? updatedAt = null,Object? species = freezed,Object? sex = freezed,Object? size = freezed,Object? ageGroup = freezed,Object? ageYears = freezed,Object? breed = null,Object? description = null,Object? care = null,Object? publicLocation = null,Object? internalNotes = null,Object? photos = null,Object? mainPhotoId = freezed,}) {
  return _then(_Animal(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,species: freezed == species ? _self.species : species // ignore: cast_nullable_to_non_nullable
as AnimalSpecies?,sex: freezed == sex ? _self.sex : sex // ignore: cast_nullable_to_non_nullable
as AnimalSex?,size: freezed == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as AnimalSize?,ageGroup: freezed == ageGroup ? _self.ageGroup : ageGroup // ignore: cast_nullable_to_non_nullable
as AnimalAgeGroup?,ageYears: freezed == ageYears ? _self.ageYears : ageYears // ignore: cast_nullable_to_non_nullable
as int?,breed: null == breed ? _self.breed : breed // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,care: null == care ? _self.care : care // ignore: cast_nullable_to_non_nullable
as String,publicLocation: null == publicLocation ? _self.publicLocation : publicLocation // ignore: cast_nullable_to_non_nullable
as String,internalNotes: null == internalNotes ? _self.internalNotes : internalNotes // ignore: cast_nullable_to_non_nullable
as String,photos: null == photos ? _self._photos : photos // ignore: cast_nullable_to_non_nullable
as List<AnimalPhoto>,mainPhotoId: freezed == mainPhotoId ? _self.mainPhotoId : mainPhotoId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
