// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pa_image_gallery.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PaImageItem {

 String get id; ImageProvider<Object> get image;/// Nome para identificar a foto em dicas e leitura de tela.
 String get label;
/// Create a copy of PaImageItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PaImageItemCopyWith<PaImageItem> get copyWith => _$PaImageItemCopyWithImpl<PaImageItem>(this as PaImageItem, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PaImageItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PaImageItem&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.image, _this.image) || other.image == _this.image)&&(identical(other.label, _this.label) || other.label == _this.label));
}


@override
int get hashCode {
  final _this = this as PaImageItem;
  return Object.hash(runtimeType,_this.id,_this.image,_this.label);
}

@override
String toString() {
  final _this = this as PaImageItem;
  return 'PaImageItem(id: ${_this.id}, image: ${_this.image}, label: ${_this.label})';
}


}

/// @nodoc
abstract mixin class $PaImageItemCopyWith<$Res>  {
  factory $PaImageItemCopyWith(PaImageItem value, $Res Function(PaImageItem) _then) = _$PaImageItemCopyWithImpl;
@useResult
$Res call({
 String id, ImageProvider<Object> image, String label
});




}
/// @nodoc
class _$PaImageItemCopyWithImpl<$Res>
    implements $PaImageItemCopyWith<$Res> {
  _$PaImageItemCopyWithImpl(this._self, this._then);

  final PaImageItem _self;
  final $Res Function(PaImageItem) _then;

/// Create a copy of PaImageItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? image = null,Object? label = null,}) {
  return _then(PaImageItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,image: null == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as ImageProvider<Object>,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [PaImageItem].
extension PaImageItemPatterns on PaImageItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PaImageItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PaImageItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PaImageItem value)  $default,){
final _that = this;
switch (_that) {
case _PaImageItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PaImageItem value)?  $default,){
final _that = this;
switch (_that) {
case _PaImageItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  ImageProvider<Object> image,  String label)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PaImageItem() when $default != null:
return $default(_that.id,_that.image,_that.label);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  ImageProvider<Object> image,  String label)  $default,) {final _that = this;
switch (_that) {
case _PaImageItem():
return $default(_that.id,_that.image,_that.label);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  ImageProvider<Object> image,  String label)?  $default,) {final _that = this;
switch (_that) {
case _PaImageItem() when $default != null:
return $default(_that.id,_that.image,_that.label);case _:
  return null;

}
}

}

/// @nodoc


class _PaImageItem implements PaImageItem {
  const _PaImageItem({required this.id, required this.image, required this.label});
  

@override final  String id;
@override final  ImageProvider<Object> image;
/// Nome para identificar a foto em dicas e leitura de tela.
@override final  String label;

/// Create a copy of PaImageItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PaImageItemCopyWith<_PaImageItem> get copyWith => __$PaImageItemCopyWithImpl<_PaImageItem>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PaImageItem&&(identical(other.id, id) || other.id == id)&&(identical(other.image, image) || other.image == image)&&(identical(other.label, label) || other.label == label));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,image,label);
}

@override
String toString() {
    return 'PaImageItem(id: $id, image: $image, label: $label)';
}


}

/// @nodoc
abstract mixin class _$PaImageItemCopyWith<$Res> implements $PaImageItemCopyWith<$Res> {
  factory _$PaImageItemCopyWith(_PaImageItem value, $Res Function(_PaImageItem) _then) = __$PaImageItemCopyWithImpl;
@override @useResult
$Res call({
 String id, ImageProvider<Object> image, String label
});




}
/// @nodoc
class __$PaImageItemCopyWithImpl<$Res>
    implements _$PaImageItemCopyWith<$Res> {
  __$PaImageItemCopyWithImpl(this._self, this._then);

  final _PaImageItem _self;
  final $Res Function(_PaImageItem) _then;

/// Create a copy of PaImageItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? image = null,Object? label = null,}) {
  return _then(_PaImageItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,image: null == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as ImageProvider<Object>,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
