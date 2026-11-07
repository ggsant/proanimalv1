// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'animal_photo.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AnimalPhoto {

 String get id; String get fileName; Uint8List get bytes;
/// Create a copy of AnimalPhoto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AnimalPhotoCopyWith<AnimalPhoto> get copyWith => _$AnimalPhotoCopyWithImpl<AnimalPhoto>(this as AnimalPhoto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AnimalPhoto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AnimalPhoto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.fileName, _this.fileName) || other.fileName == _this.fileName)&&const DeepCollectionEquality().equals(other.bytes, _this.bytes));
}


@override
int get hashCode {
  final _this = this as AnimalPhoto;
  return Object.hash(runtimeType,_this.id,_this.fileName,const DeepCollectionEquality().hash(_this.bytes));
}

@override
String toString() {
  final _this = this as AnimalPhoto;
  return 'AnimalPhoto(id: ${_this.id}, fileName: ${_this.fileName}, bytes: ${_this.bytes})';
}


}

/// @nodoc
abstract mixin class $AnimalPhotoCopyWith<$Res>  {
  factory $AnimalPhotoCopyWith(AnimalPhoto value, $Res Function(AnimalPhoto) _then) = _$AnimalPhotoCopyWithImpl;
@useResult
$Res call({
 String id, String fileName, Uint8List bytes
});




}
/// @nodoc
class _$AnimalPhotoCopyWithImpl<$Res>
    implements $AnimalPhotoCopyWith<$Res> {
  _$AnimalPhotoCopyWithImpl(this._self, this._then);

  final AnimalPhoto _self;
  final $Res Function(AnimalPhoto) _then;

/// Create a copy of AnimalPhoto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? fileName = null,Object? bytes = null,}) {
  return _then(AnimalPhoto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fileName: null == fileName ? _self.fileName : fileName // ignore: cast_nullable_to_non_nullable
as String,bytes: null == bytes ? _self.bytes : bytes // ignore: cast_nullable_to_non_nullable
as Uint8List,
  ));
}

}


/// Adds pattern-matching-related methods to [AnimalPhoto].
extension AnimalPhotoPatterns on AnimalPhoto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AnimalPhoto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AnimalPhoto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AnimalPhoto value)  $default,){
final _that = this;
switch (_that) {
case _AnimalPhoto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AnimalPhoto value)?  $default,){
final _that = this;
switch (_that) {
case _AnimalPhoto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String fileName,  Uint8List bytes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AnimalPhoto() when $default != null:
return $default(_that.id,_that.fileName,_that.bytes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String fileName,  Uint8List bytes)  $default,) {final _that = this;
switch (_that) {
case _AnimalPhoto():
return $default(_that.id,_that.fileName,_that.bytes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String fileName,  Uint8List bytes)?  $default,) {final _that = this;
switch (_that) {
case _AnimalPhoto() when $default != null:
return $default(_that.id,_that.fileName,_that.bytes);case _:
  return null;

}
}

}

/// @nodoc


class _AnimalPhoto implements AnimalPhoto {
  const _AnimalPhoto({required this.id, required this.fileName, required this.bytes});
  

@override final  String id;
@override final  String fileName;
@override final  Uint8List bytes;

/// Create a copy of AnimalPhoto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AnimalPhotoCopyWith<_AnimalPhoto> get copyWith => __$AnimalPhotoCopyWithImpl<_AnimalPhoto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AnimalPhoto&&(identical(other.id, id) || other.id == id)&&(identical(other.fileName, fileName) || other.fileName == fileName)&&const DeepCollectionEquality().equals(other.bytes, bytes));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,fileName,const DeepCollectionEquality().hash(bytes));
}

@override
String toString() {
    return 'AnimalPhoto(id: $id, fileName: $fileName, bytes: $bytes)';
}


}

/// @nodoc
abstract mixin class _$AnimalPhotoCopyWith<$Res> implements $AnimalPhotoCopyWith<$Res> {
  factory _$AnimalPhotoCopyWith(_AnimalPhoto value, $Res Function(_AnimalPhoto) _then) = __$AnimalPhotoCopyWithImpl;
@override @useResult
$Res call({
 String id, String fileName, Uint8List bytes
});




}
/// @nodoc
class __$AnimalPhotoCopyWithImpl<$Res>
    implements _$AnimalPhotoCopyWith<$Res> {
  __$AnimalPhotoCopyWithImpl(this._self, this._then);

  final _AnimalPhoto _self;
  final $Res Function(_AnimalPhoto) _then;

/// Create a copy of AnimalPhoto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? fileName = null,Object? bytes = null,}) {
  return _then(_AnimalPhoto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fileName: null == fileName ? _self.fileName : fileName // ignore: cast_nullable_to_non_nullable
as String,bytes: null == bytes ? _self.bytes : bytes // ignore: cast_nullable_to_non_nullable
as Uint8List,
  ));
}


}

// dart format on
