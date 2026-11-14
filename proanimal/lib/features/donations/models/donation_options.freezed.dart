// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'donation_options.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DonationOptions {

 List<String> get paymentMethods; List<String> get deliveryOptions;
/// Create a copy of DonationOptions
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DonationOptionsCopyWith<DonationOptions> get copyWith => _$DonationOptionsCopyWithImpl<DonationOptions>(this as DonationOptions, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DonationOptions;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DonationOptions&&const DeepCollectionEquality().equals(other.paymentMethods, _this.paymentMethods)&&const DeepCollectionEquality().equals(other.deliveryOptions, _this.deliveryOptions));
}


@override
int get hashCode {
  final _this = this as DonationOptions;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.paymentMethods),const DeepCollectionEquality().hash(_this.deliveryOptions));
}

@override
String toString() {
  final _this = this as DonationOptions;
  return 'DonationOptions(paymentMethods: ${_this.paymentMethods}, deliveryOptions: ${_this.deliveryOptions})';
}


}

/// @nodoc
abstract mixin class $DonationOptionsCopyWith<$Res>  {
  factory $DonationOptionsCopyWith(DonationOptions value, $Res Function(DonationOptions) _then) = _$DonationOptionsCopyWithImpl;
@useResult
$Res call({
 List<String> paymentMethods, List<String> deliveryOptions
});




}
/// @nodoc
class _$DonationOptionsCopyWithImpl<$Res>
    implements $DonationOptionsCopyWith<$Res> {
  _$DonationOptionsCopyWithImpl(this._self, this._then);

  final DonationOptions _self;
  final $Res Function(DonationOptions) _then;

/// Create a copy of DonationOptions
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? paymentMethods = null,Object? deliveryOptions = null,}) {
  return _then(DonationOptions(
paymentMethods: null == paymentMethods ? _self.paymentMethods : paymentMethods // ignore: cast_nullable_to_non_nullable
as List<String>,deliveryOptions: null == deliveryOptions ? _self.deliveryOptions : deliveryOptions // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [DonationOptions].
extension DonationOptionsPatterns on DonationOptions {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DonationOptions value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DonationOptions() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DonationOptions value)  $default,){
final _that = this;
switch (_that) {
case _DonationOptions():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DonationOptions value)?  $default,){
final _that = this;
switch (_that) {
case _DonationOptions() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<String> paymentMethods,  List<String> deliveryOptions)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DonationOptions() when $default != null:
return $default(_that.paymentMethods,_that.deliveryOptions);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<String> paymentMethods,  List<String> deliveryOptions)  $default,) {final _that = this;
switch (_that) {
case _DonationOptions():
return $default(_that.paymentMethods,_that.deliveryOptions);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<String> paymentMethods,  List<String> deliveryOptions)?  $default,) {final _that = this;
switch (_that) {
case _DonationOptions() when $default != null:
return $default(_that.paymentMethods,_that.deliveryOptions);case _:
  return null;

}
}

}

/// @nodoc


class _DonationOptions implements DonationOptions {
  const _DonationOptions({required  List<String> paymentMethods, required  List<String> deliveryOptions}): _paymentMethods = paymentMethods,_deliveryOptions = deliveryOptions;
  

 final  List<String> _paymentMethods;
@override List<String> get paymentMethods {
  if (_paymentMethods is EqualUnmodifiableListView) return _paymentMethods;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_paymentMethods);
}

 final  List<String> _deliveryOptions;
@override List<String> get deliveryOptions {
  if (_deliveryOptions is EqualUnmodifiableListView) return _deliveryOptions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_deliveryOptions);
}


/// Create a copy of DonationOptions
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DonationOptionsCopyWith<_DonationOptions> get copyWith => __$DonationOptionsCopyWithImpl<_DonationOptions>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DonationOptions&&const DeepCollectionEquality().equals(other.paymentMethods, _paymentMethods)&&const DeepCollectionEquality().equals(other.deliveryOptions, _deliveryOptions));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_paymentMethods),const DeepCollectionEquality().hash(_deliveryOptions));
}

@override
String toString() {
    return 'DonationOptions(paymentMethods: $paymentMethods, deliveryOptions: $deliveryOptions)';
}


}

/// @nodoc
abstract mixin class _$DonationOptionsCopyWith<$Res> implements $DonationOptionsCopyWith<$Res> {
  factory _$DonationOptionsCopyWith(_DonationOptions value, $Res Function(_DonationOptions) _then) = __$DonationOptionsCopyWithImpl;
@override @useResult
$Res call({
 List<String> paymentMethods, List<String> deliveryOptions
});




}
/// @nodoc
class __$DonationOptionsCopyWithImpl<$Res>
    implements _$DonationOptionsCopyWith<$Res> {
  __$DonationOptionsCopyWithImpl(this._self, this._then);

  final _DonationOptions _self;
  final $Res Function(_DonationOptions) _then;

/// Create a copy of DonationOptions
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? paymentMethods = null,Object? deliveryOptions = null,}) {
  return _then(_DonationOptions(
paymentMethods: null == paymentMethods ? _self._paymentMethods : paymentMethods // ignore: cast_nullable_to_non_nullable
as List<String>,deliveryOptions: null == deliveryOptions ? _self._deliveryOptions : deliveryOptions // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

// dart format on
