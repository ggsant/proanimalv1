// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'adoption_application.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AdoptionApplication {

 String get animalId; String get name; String get phone; String get email; String get message;
/// Create a copy of AdoptionApplication
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AdoptionApplicationCopyWith<AdoptionApplication> get copyWith => _$AdoptionApplicationCopyWithImpl<AdoptionApplication>(this as AdoptionApplication, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AdoptionApplication;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AdoptionApplication&&(identical(other.animalId, _this.animalId) || other.animalId == _this.animalId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.email, _this.email) || other.email == _this.email)&&(identical(other.message, _this.message) || other.message == _this.message));
}


@override
int get hashCode {
  final _this = this as AdoptionApplication;
  return Object.hash(runtimeType,_this.animalId,_this.name,_this.phone,_this.email,_this.message);
}

@override
String toString() {
  final _this = this as AdoptionApplication;
  return 'AdoptionApplication(animalId: ${_this.animalId}, name: ${_this.name}, phone: ${_this.phone}, email: ${_this.email}, message: ${_this.message})';
}


}

/// @nodoc
abstract mixin class $AdoptionApplicationCopyWith<$Res>  {
  factory $AdoptionApplicationCopyWith(AdoptionApplication value, $Res Function(AdoptionApplication) _then) = _$AdoptionApplicationCopyWithImpl;
@useResult
$Res call({
 String animalId, String name, String phone, String email, String message
});




}
/// @nodoc
class _$AdoptionApplicationCopyWithImpl<$Res>
    implements $AdoptionApplicationCopyWith<$Res> {
  _$AdoptionApplicationCopyWithImpl(this._self, this._then);

  final AdoptionApplication _self;
  final $Res Function(AdoptionApplication) _then;

/// Create a copy of AdoptionApplication
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? animalId = null,Object? name = null,Object? phone = null,Object? email = null,Object? message = null,}) {
  return _then(AdoptionApplication(
animalId: null == animalId ? _self.animalId : animalId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [AdoptionApplication].
extension AdoptionApplicationPatterns on AdoptionApplication {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AdoptionApplication value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AdoptionApplication() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AdoptionApplication value)  $default,){
final _that = this;
switch (_that) {
case _AdoptionApplication():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AdoptionApplication value)?  $default,){
final _that = this;
switch (_that) {
case _AdoptionApplication() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String animalId,  String name,  String phone,  String email,  String message)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AdoptionApplication() when $default != null:
return $default(_that.animalId,_that.name,_that.phone,_that.email,_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String animalId,  String name,  String phone,  String email,  String message)  $default,) {final _that = this;
switch (_that) {
case _AdoptionApplication():
return $default(_that.animalId,_that.name,_that.phone,_that.email,_that.message);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String animalId,  String name,  String phone,  String email,  String message)?  $default,) {final _that = this;
switch (_that) {
case _AdoptionApplication() when $default != null:
return $default(_that.animalId,_that.name,_that.phone,_that.email,_that.message);case _:
  return null;

}
}

}

/// @nodoc


class _AdoptionApplication extends AdoptionApplication {
  const _AdoptionApplication({required this.animalId, required this.name, required this.phone, required this.email, required this.message}): super._();
  

@override final  String animalId;
@override final  String name;
@override final  String phone;
@override final  String email;
@override final  String message;

/// Create a copy of AdoptionApplication
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AdoptionApplicationCopyWith<_AdoptionApplication> get copyWith => __$AdoptionApplicationCopyWithImpl<_AdoptionApplication>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AdoptionApplication&&(identical(other.animalId, animalId) || other.animalId == animalId)&&(identical(other.name, name) || other.name == name)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.email, email) || other.email == email)&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode {
    return Object.hash(runtimeType,animalId,name,phone,email,message);
}

@override
String toString() {
    return 'AdoptionApplication(animalId: $animalId, name: $name, phone: $phone, email: $email, message: $message)';
}


}

/// @nodoc
abstract mixin class _$AdoptionApplicationCopyWith<$Res> implements $AdoptionApplicationCopyWith<$Res> {
  factory _$AdoptionApplicationCopyWith(_AdoptionApplication value, $Res Function(_AdoptionApplication) _then) = __$AdoptionApplicationCopyWithImpl;
@override @useResult
$Res call({
 String animalId, String name, String phone, String email, String message
});




}
/// @nodoc
class __$AdoptionApplicationCopyWithImpl<$Res>
    implements _$AdoptionApplicationCopyWith<$Res> {
  __$AdoptionApplicationCopyWithImpl(this._self, this._then);

  final _AdoptionApplication _self;
  final $Res Function(_AdoptionApplication) _then;

/// Create a copy of AdoptionApplication
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? animalId = null,Object? name = null,Object? phone = null,Object? email = null,Object? message = null,}) {
  return _then(_AdoptionApplication(
animalId: null == animalId ? _self.animalId : animalId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
