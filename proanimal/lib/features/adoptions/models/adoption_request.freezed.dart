// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'adoption_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AdoptionRequest {

 String get id; String get animalId; String get name; String get phone; String get email; String get message; AdoptionRequestStatus get status; DateTime get createdAt;
/// Create a copy of AdoptionRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AdoptionRequestCopyWith<AdoptionRequest> get copyWith => _$AdoptionRequestCopyWithImpl<AdoptionRequest>(this as AdoptionRequest, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AdoptionRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AdoptionRequest&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.animalId, _this.animalId) || other.animalId == _this.animalId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.email, _this.email) || other.email == _this.email)&&(identical(other.message, _this.message) || other.message == _this.message)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}


@override
int get hashCode {
  final _this = this as AdoptionRequest;
  return Object.hash(runtimeType,_this.id,_this.animalId,_this.name,_this.phone,_this.email,_this.message,_this.status,_this.createdAt);
}

@override
String toString() {
  final _this = this as AdoptionRequest;
  return 'AdoptionRequest(id: ${_this.id}, animalId: ${_this.animalId}, name: ${_this.name}, phone: ${_this.phone}, email: ${_this.email}, message: ${_this.message}, status: ${_this.status}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $AdoptionRequestCopyWith<$Res>  {
  factory $AdoptionRequestCopyWith(AdoptionRequest value, $Res Function(AdoptionRequest) _then) = _$AdoptionRequestCopyWithImpl;
@useResult
$Res call({
 String id, String animalId, String name, String phone, String email, String message, AdoptionRequestStatus status, DateTime createdAt
});




}
/// @nodoc
class _$AdoptionRequestCopyWithImpl<$Res>
    implements $AdoptionRequestCopyWith<$Res> {
  _$AdoptionRequestCopyWithImpl(this._self, this._then);

  final AdoptionRequest _self;
  final $Res Function(AdoptionRequest) _then;

/// Create a copy of AdoptionRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? animalId = null,Object? name = null,Object? phone = null,Object? email = null,Object? message = null,Object? status = null,Object? createdAt = null,}) {
  return _then(AdoptionRequest(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,animalId: null == animalId ? _self.animalId : animalId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AdoptionRequestStatus,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [AdoptionRequest].
extension AdoptionRequestPatterns on AdoptionRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AdoptionRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AdoptionRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AdoptionRequest value)  $default,){
final _that = this;
switch (_that) {
case _AdoptionRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AdoptionRequest value)?  $default,){
final _that = this;
switch (_that) {
case _AdoptionRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String animalId,  String name,  String phone,  String email,  String message,  AdoptionRequestStatus status,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AdoptionRequest() when $default != null:
return $default(_that.id,_that.animalId,_that.name,_that.phone,_that.email,_that.message,_that.status,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String animalId,  String name,  String phone,  String email,  String message,  AdoptionRequestStatus status,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _AdoptionRequest():
return $default(_that.id,_that.animalId,_that.name,_that.phone,_that.email,_that.message,_that.status,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String animalId,  String name,  String phone,  String email,  String message,  AdoptionRequestStatus status,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _AdoptionRequest() when $default != null:
return $default(_that.id,_that.animalId,_that.name,_that.phone,_that.email,_that.message,_that.status,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc


class _AdoptionRequest implements AdoptionRequest {
  const _AdoptionRequest({required this.id, required this.animalId, required this.name, required this.phone, required this.email, required this.message, required this.status, required this.createdAt});
  

@override final  String id;
@override final  String animalId;
@override final  String name;
@override final  String phone;
@override final  String email;
@override final  String message;
@override final  AdoptionRequestStatus status;
@override final  DateTime createdAt;

/// Create a copy of AdoptionRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AdoptionRequestCopyWith<_AdoptionRequest> get copyWith => __$AdoptionRequestCopyWithImpl<_AdoptionRequest>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AdoptionRequest&&(identical(other.id, id) || other.id == id)&&(identical(other.animalId, animalId) || other.animalId == animalId)&&(identical(other.name, name) || other.name == name)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.email, email) || other.email == email)&&(identical(other.message, message) || other.message == message)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,animalId,name,phone,email,message,status,createdAt);
}

@override
String toString() {
    return 'AdoptionRequest(id: $id, animalId: $animalId, name: $name, phone: $phone, email: $email, message: $message, status: $status, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$AdoptionRequestCopyWith<$Res> implements $AdoptionRequestCopyWith<$Res> {
  factory _$AdoptionRequestCopyWith(_AdoptionRequest value, $Res Function(_AdoptionRequest) _then) = __$AdoptionRequestCopyWithImpl;
@override @useResult
$Res call({
 String id, String animalId, String name, String phone, String email, String message, AdoptionRequestStatus status, DateTime createdAt
});




}
/// @nodoc
class __$AdoptionRequestCopyWithImpl<$Res>
    implements _$AdoptionRequestCopyWith<$Res> {
  __$AdoptionRequestCopyWithImpl(this._self, this._then);

  final _AdoptionRequest _self;
  final $Res Function(_AdoptionRequest) _then;

/// Create a copy of AdoptionRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? animalId = null,Object? name = null,Object? phone = null,Object? email = null,Object? message = null,Object? status = null,Object? createdAt = null,}) {
  return _then(_AdoptionRequest(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,animalId: null == animalId ? _self.animalId : animalId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AdoptionRequestStatus,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
