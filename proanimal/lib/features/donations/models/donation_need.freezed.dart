// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'donation_need.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DonationNeed {

 String get id; String get name; NeedStatus get status; bool get featured; DateTime? get createdAt;
/// Create a copy of DonationNeed
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DonationNeedCopyWith<DonationNeed> get copyWith => _$DonationNeedCopyWithImpl<DonationNeed>(this as DonationNeed, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DonationNeed;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DonationNeed&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.featured, _this.featured) || other.featured == _this.featured)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}


@override
int get hashCode {
  final _this = this as DonationNeed;
  return Object.hash(runtimeType,_this.id,_this.name,_this.status,_this.featured,_this.createdAt);
}

@override
String toString() {
  final _this = this as DonationNeed;
  return 'DonationNeed(id: ${_this.id}, name: ${_this.name}, status: ${_this.status}, featured: ${_this.featured}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $DonationNeedCopyWith<$Res>  {
  factory $DonationNeedCopyWith(DonationNeed value, $Res Function(DonationNeed) _then) = _$DonationNeedCopyWithImpl;
@useResult
$Res call({
 String id, String name, NeedStatus status, bool featured, DateTime? createdAt
});




}
/// @nodoc
class _$DonationNeedCopyWithImpl<$Res>
    implements $DonationNeedCopyWith<$Res> {
  _$DonationNeedCopyWithImpl(this._self, this._then);

  final DonationNeed _self;
  final $Res Function(DonationNeed) _then;

/// Create a copy of DonationNeed
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? status = null,Object? featured = null,Object? createdAt = freezed,}) {
  return _then(DonationNeed(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as NeedStatus,featured: null == featured ? _self.featured : featured // ignore: cast_nullable_to_non_nullable
as bool,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [DonationNeed].
extension DonationNeedPatterns on DonationNeed {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DonationNeed value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DonationNeed() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DonationNeed value)  $default,){
final _that = this;
switch (_that) {
case _DonationNeed():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DonationNeed value)?  $default,){
final _that = this;
switch (_that) {
case _DonationNeed() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  NeedStatus status,  bool featured,  DateTime? createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DonationNeed() when $default != null:
return $default(_that.id,_that.name,_that.status,_that.featured,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  NeedStatus status,  bool featured,  DateTime? createdAt)  $default,) {final _that = this;
switch (_that) {
case _DonationNeed():
return $default(_that.id,_that.name,_that.status,_that.featured,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  NeedStatus status,  bool featured,  DateTime? createdAt)?  $default,) {final _that = this;
switch (_that) {
case _DonationNeed() when $default != null:
return $default(_that.id,_that.name,_that.status,_that.featured,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc


class _DonationNeed implements DonationNeed {
  const _DonationNeed({required this.id, required this.name, required this.status, required this.featured, this.createdAt});
  

@override final  String id;
@override final  String name;
@override final  NeedStatus status;
@override final  bool featured;
@override final  DateTime? createdAt;

/// Create a copy of DonationNeed
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DonationNeedCopyWith<_DonationNeed> get copyWith => __$DonationNeedCopyWithImpl<_DonationNeed>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DonationNeed&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.status, status) || other.status == status)&&(identical(other.featured, featured) || other.featured == featured)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,name,status,featured,createdAt);
}

@override
String toString() {
    return 'DonationNeed(id: $id, name: $name, status: $status, featured: $featured, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$DonationNeedCopyWith<$Res> implements $DonationNeedCopyWith<$Res> {
  factory _$DonationNeedCopyWith(_DonationNeed value, $Res Function(_DonationNeed) _then) = __$DonationNeedCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, NeedStatus status, bool featured, DateTime? createdAt
});




}
/// @nodoc
class __$DonationNeedCopyWithImpl<$Res>
    implements _$DonationNeedCopyWith<$Res> {
  __$DonationNeedCopyWithImpl(this._self, this._then);

  final _DonationNeed _self;
  final $Res Function(_DonationNeed) _then;

/// Create a copy of DonationNeed
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? status = null,Object? featured = null,Object? createdAt = freezed,}) {
  return _then(_DonationNeed(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as NeedStatus,featured: null == featured ? _self.featured : featured // ignore: cast_nullable_to_non_nullable
as bool,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
mixin _$NewDonationNeed {

 String get name; NeedStatus get status; bool get featured;
/// Create a copy of NewDonationNeed
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NewDonationNeedCopyWith<NewDonationNeed> get copyWith => _$NewDonationNeedCopyWithImpl<NewDonationNeed>(this as NewDonationNeed, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as NewDonationNeed;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NewDonationNeed&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.featured, _this.featured) || other.featured == _this.featured));
}


@override
int get hashCode {
  final _this = this as NewDonationNeed;
  return Object.hash(runtimeType,_this.name,_this.status,_this.featured);
}

@override
String toString() {
  final _this = this as NewDonationNeed;
  return 'NewDonationNeed(name: ${_this.name}, status: ${_this.status}, featured: ${_this.featured})';
}


}

/// @nodoc
abstract mixin class $NewDonationNeedCopyWith<$Res>  {
  factory $NewDonationNeedCopyWith(NewDonationNeed value, $Res Function(NewDonationNeed) _then) = _$NewDonationNeedCopyWithImpl;
@useResult
$Res call({
 String name, NeedStatus status, bool featured
});




}
/// @nodoc
class _$NewDonationNeedCopyWithImpl<$Res>
    implements $NewDonationNeedCopyWith<$Res> {
  _$NewDonationNeedCopyWithImpl(this._self, this._then);

  final NewDonationNeed _self;
  final $Res Function(NewDonationNeed) _then;

/// Create a copy of NewDonationNeed
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? status = null,Object? featured = null,}) {
  return _then(NewDonationNeed(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as NeedStatus,featured: null == featured ? _self.featured : featured // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [NewDonationNeed].
extension NewDonationNeedPatterns on NewDonationNeed {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NewDonationNeed value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NewDonationNeed() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NewDonationNeed value)  $default,){
final _that = this;
switch (_that) {
case _NewDonationNeed():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NewDonationNeed value)?  $default,){
final _that = this;
switch (_that) {
case _NewDonationNeed() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  NeedStatus status,  bool featured)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NewDonationNeed() when $default != null:
return $default(_that.name,_that.status,_that.featured);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  NeedStatus status,  bool featured)  $default,) {final _that = this;
switch (_that) {
case _NewDonationNeed():
return $default(_that.name,_that.status,_that.featured);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  NeedStatus status,  bool featured)?  $default,) {final _that = this;
switch (_that) {
case _NewDonationNeed() when $default != null:
return $default(_that.name,_that.status,_that.featured);case _:
  return null;

}
}

}

/// @nodoc


class _NewDonationNeed implements NewDonationNeed {
  const _NewDonationNeed({required this.name, required this.status, required this.featured});
  

@override final  String name;
@override final  NeedStatus status;
@override final  bool featured;

/// Create a copy of NewDonationNeed
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NewDonationNeedCopyWith<_NewDonationNeed> get copyWith => __$NewDonationNeedCopyWithImpl<_NewDonationNeed>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NewDonationNeed&&(identical(other.name, name) || other.name == name)&&(identical(other.status, status) || other.status == status)&&(identical(other.featured, featured) || other.featured == featured));
}


@override
int get hashCode {
    return Object.hash(runtimeType,name,status,featured);
}

@override
String toString() {
    return 'NewDonationNeed(name: $name, status: $status, featured: $featured)';
}


}

/// @nodoc
abstract mixin class _$NewDonationNeedCopyWith<$Res> implements $NewDonationNeedCopyWith<$Res> {
  factory _$NewDonationNeedCopyWith(_NewDonationNeed value, $Res Function(_NewDonationNeed) _then) = __$NewDonationNeedCopyWithImpl;
@override @useResult
$Res call({
 String name, NeedStatus status, bool featured
});




}
/// @nodoc
class __$NewDonationNeedCopyWithImpl<$Res>
    implements _$NewDonationNeedCopyWith<$Res> {
  __$NewDonationNeedCopyWithImpl(this._self, this._then);

  final _NewDonationNeed _self;
  final $Res Function(_NewDonationNeed) _then;

/// Create a copy of NewDonationNeed
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? status = null,Object? featured = null,}) {
  return _then(_NewDonationNeed(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as NeedStatus,featured: null == featured ? _self.featured : featured // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
