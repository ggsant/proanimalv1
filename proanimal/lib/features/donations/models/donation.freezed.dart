// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'donation.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Donation {

 String get id; DonationType get type; String get donorName;/// Só dígitos; pode ficar vazio no registro manual.
 String get phone;/// O doador autorizou divulgar o nome (a gestão sempre mostra o nome).
 bool get showName; DonationStatus get status;/// Meio de pagamento (financeira) ou forma de entrega (materiais).
 String get method; DonationOrigin get origin; DateTime get donatedAt; DateTime get createdAt;/// Valor em centavos (só financeira).
 int? get amountCents;/// Item e quantidade (só materiais).
 String? get itemName; String? get quantity; String? get message;/// Quando foi confirmada (só confirmadas).
 DateTime? get confirmedAt;/// Nome do arquivo do comprovante (só financeira; os bytes ficam em
/// documento à parte, ADR 0012).
 String? get receiptName;
/// Create a copy of Donation
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DonationCopyWith<Donation> get copyWith => _$DonationCopyWithImpl<Donation>(this as Donation, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Donation;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Donation&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.donorName, _this.donorName) || other.donorName == _this.donorName)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.showName, _this.showName) || other.showName == _this.showName)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.method, _this.method) || other.method == _this.method)&&(identical(other.origin, _this.origin) || other.origin == _this.origin)&&(identical(other.donatedAt, _this.donatedAt) || other.donatedAt == _this.donatedAt)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.amountCents, _this.amountCents) || other.amountCents == _this.amountCents)&&(identical(other.itemName, _this.itemName) || other.itemName == _this.itemName)&&(identical(other.quantity, _this.quantity) || other.quantity == _this.quantity)&&(identical(other.message, _this.message) || other.message == _this.message)&&(identical(other.confirmedAt, _this.confirmedAt) || other.confirmedAt == _this.confirmedAt)&&(identical(other.receiptName, _this.receiptName) || other.receiptName == _this.receiptName));
}


@override
int get hashCode {
  final _this = this as Donation;
  return Object.hash(runtimeType,_this.id,_this.type,_this.donorName,_this.phone,_this.showName,_this.status,_this.method,_this.origin,_this.donatedAt,_this.createdAt,_this.amountCents,_this.itemName,_this.quantity,_this.message,_this.confirmedAt,_this.receiptName);
}

@override
String toString() {
  final _this = this as Donation;
  return 'Donation(id: ${_this.id}, type: ${_this.type}, donorName: ${_this.donorName}, phone: ${_this.phone}, showName: ${_this.showName}, status: ${_this.status}, method: ${_this.method}, origin: ${_this.origin}, donatedAt: ${_this.donatedAt}, createdAt: ${_this.createdAt}, amountCents: ${_this.amountCents}, itemName: ${_this.itemName}, quantity: ${_this.quantity}, message: ${_this.message}, confirmedAt: ${_this.confirmedAt}, receiptName: ${_this.receiptName})';
}


}

/// @nodoc
abstract mixin class $DonationCopyWith<$Res>  {
  factory $DonationCopyWith(Donation value, $Res Function(Donation) _then) = _$DonationCopyWithImpl;
@useResult
$Res call({
 String id, DonationType type, String donorName, String phone, bool showName, DonationStatus status, String method, DonationOrigin origin, DateTime donatedAt, DateTime createdAt, int? amountCents, String? itemName, String? quantity, String? message, DateTime? confirmedAt, String? receiptName
});




}
/// @nodoc
class _$DonationCopyWithImpl<$Res>
    implements $DonationCopyWith<$Res> {
  _$DonationCopyWithImpl(this._self, this._then);

  final Donation _self;
  final $Res Function(Donation) _then;

/// Create a copy of Donation
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? type = null,Object? donorName = null,Object? phone = null,Object? showName = null,Object? status = null,Object? method = null,Object? origin = null,Object? donatedAt = null,Object? createdAt = null,Object? amountCents = freezed,Object? itemName = freezed,Object? quantity = freezed,Object? message = freezed,Object? confirmedAt = freezed,Object? receiptName = freezed,}) {
  return _then(Donation(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as DonationType,donorName: null == donorName ? _self.donorName : donorName // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,showName: null == showName ? _self.showName : showName // ignore: cast_nullable_to_non_nullable
as bool,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as DonationStatus,method: null == method ? _self.method : method // ignore: cast_nullable_to_non_nullable
as String,origin: null == origin ? _self.origin : origin // ignore: cast_nullable_to_non_nullable
as DonationOrigin,donatedAt: null == donatedAt ? _self.donatedAt : donatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,amountCents: freezed == amountCents ? _self.amountCents : amountCents // ignore: cast_nullable_to_non_nullable
as int?,itemName: freezed == itemName ? _self.itemName : itemName // ignore: cast_nullable_to_non_nullable
as String?,quantity: freezed == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as String?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,confirmedAt: freezed == confirmedAt ? _self.confirmedAt : confirmedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,receiptName: freezed == receiptName ? _self.receiptName : receiptName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Donation].
extension DonationPatterns on Donation {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Donation value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Donation() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Donation value)  $default,){
final _that = this;
switch (_that) {
case _Donation():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Donation value)?  $default,){
final _that = this;
switch (_that) {
case _Donation() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  DonationType type,  String donorName,  String phone,  bool showName,  DonationStatus status,  String method,  DonationOrigin origin,  DateTime donatedAt,  DateTime createdAt,  int? amountCents,  String? itemName,  String? quantity,  String? message,  DateTime? confirmedAt,  String? receiptName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Donation() when $default != null:
return $default(_that.id,_that.type,_that.donorName,_that.phone,_that.showName,_that.status,_that.method,_that.origin,_that.donatedAt,_that.createdAt,_that.amountCents,_that.itemName,_that.quantity,_that.message,_that.confirmedAt,_that.receiptName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  DonationType type,  String donorName,  String phone,  bool showName,  DonationStatus status,  String method,  DonationOrigin origin,  DateTime donatedAt,  DateTime createdAt,  int? amountCents,  String? itemName,  String? quantity,  String? message,  DateTime? confirmedAt,  String? receiptName)  $default,) {final _that = this;
switch (_that) {
case _Donation():
return $default(_that.id,_that.type,_that.donorName,_that.phone,_that.showName,_that.status,_that.method,_that.origin,_that.donatedAt,_that.createdAt,_that.amountCents,_that.itemName,_that.quantity,_that.message,_that.confirmedAt,_that.receiptName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  DonationType type,  String donorName,  String phone,  bool showName,  DonationStatus status,  String method,  DonationOrigin origin,  DateTime donatedAt,  DateTime createdAt,  int? amountCents,  String? itemName,  String? quantity,  String? message,  DateTime? confirmedAt,  String? receiptName)?  $default,) {final _that = this;
switch (_that) {
case _Donation() when $default != null:
return $default(_that.id,_that.type,_that.donorName,_that.phone,_that.showName,_that.status,_that.method,_that.origin,_that.donatedAt,_that.createdAt,_that.amountCents,_that.itemName,_that.quantity,_that.message,_that.confirmedAt,_that.receiptName);case _:
  return null;

}
}

}

/// @nodoc


class _Donation extends Donation {
  const _Donation({required this.id, required this.type, required this.donorName, required this.phone, required this.showName, required this.status, required this.method, required this.origin, required this.donatedAt, required this.createdAt, this.amountCents, this.itemName, this.quantity, this.message, this.confirmedAt, this.receiptName}): super._();
  

@override final  String id;
@override final  DonationType type;
@override final  String donorName;
/// Só dígitos; pode ficar vazio no registro manual.
@override final  String phone;
/// O doador autorizou divulgar o nome (a gestão sempre mostra o nome).
@override final  bool showName;
@override final  DonationStatus status;
/// Meio de pagamento (financeira) ou forma de entrega (materiais).
@override final  String method;
@override final  DonationOrigin origin;
@override final  DateTime donatedAt;
@override final  DateTime createdAt;
/// Valor em centavos (só financeira).
@override final  int? amountCents;
/// Item e quantidade (só materiais).
@override final  String? itemName;
@override final  String? quantity;
@override final  String? message;
/// Quando foi confirmada (só confirmadas).
@override final  DateTime? confirmedAt;
/// Nome do arquivo do comprovante (só financeira; os bytes ficam em
/// documento à parte, ADR 0012).
@override final  String? receiptName;

/// Create a copy of Donation
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DonationCopyWith<_Donation> get copyWith => __$DonationCopyWithImpl<_Donation>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Donation&&(identical(other.id, id) || other.id == id)&&(identical(other.type, type) || other.type == type)&&(identical(other.donorName, donorName) || other.donorName == donorName)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.showName, showName) || other.showName == showName)&&(identical(other.status, status) || other.status == status)&&(identical(other.method, method) || other.method == method)&&(identical(other.origin, origin) || other.origin == origin)&&(identical(other.donatedAt, donatedAt) || other.donatedAt == donatedAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.amountCents, amountCents) || other.amountCents == amountCents)&&(identical(other.itemName, itemName) || other.itemName == itemName)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.message, message) || other.message == message)&&(identical(other.confirmedAt, confirmedAt) || other.confirmedAt == confirmedAt)&&(identical(other.receiptName, receiptName) || other.receiptName == receiptName));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,type,donorName,phone,showName,status,method,origin,donatedAt,createdAt,amountCents,itemName,quantity,message,confirmedAt,receiptName);
}

@override
String toString() {
    return 'Donation(id: $id, type: $type, donorName: $donorName, phone: $phone, showName: $showName, status: $status, method: $method, origin: $origin, donatedAt: $donatedAt, createdAt: $createdAt, amountCents: $amountCents, itemName: $itemName, quantity: $quantity, message: $message, confirmedAt: $confirmedAt, receiptName: $receiptName)';
}


}

/// @nodoc
abstract mixin class _$DonationCopyWith<$Res> implements $DonationCopyWith<$Res> {
  factory _$DonationCopyWith(_Donation value, $Res Function(_Donation) _then) = __$DonationCopyWithImpl;
@override @useResult
$Res call({
 String id, DonationType type, String donorName, String phone, bool showName, DonationStatus status, String method, DonationOrigin origin, DateTime donatedAt, DateTime createdAt, int? amountCents, String? itemName, String? quantity, String? message, DateTime? confirmedAt, String? receiptName
});




}
/// @nodoc
class __$DonationCopyWithImpl<$Res>
    implements _$DonationCopyWith<$Res> {
  __$DonationCopyWithImpl(this._self, this._then);

  final _Donation _self;
  final $Res Function(_Donation) _then;

/// Create a copy of Donation
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? type = null,Object? donorName = null,Object? phone = null,Object? showName = null,Object? status = null,Object? method = null,Object? origin = null,Object? donatedAt = null,Object? createdAt = null,Object? amountCents = freezed,Object? itemName = freezed,Object? quantity = freezed,Object? message = freezed,Object? confirmedAt = freezed,Object? receiptName = freezed,}) {
  return _then(_Donation(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as DonationType,donorName: null == donorName ? _self.donorName : donorName // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,showName: null == showName ? _self.showName : showName // ignore: cast_nullable_to_non_nullable
as bool,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as DonationStatus,method: null == method ? _self.method : method // ignore: cast_nullable_to_non_nullable
as String,origin: null == origin ? _self.origin : origin // ignore: cast_nullable_to_non_nullable
as DonationOrigin,donatedAt: null == donatedAt ? _self.donatedAt : donatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,amountCents: freezed == amountCents ? _self.amountCents : amountCents // ignore: cast_nullable_to_non_nullable
as int?,itemName: freezed == itemName ? _self.itemName : itemName // ignore: cast_nullable_to_non_nullable
as String?,quantity: freezed == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as String?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,confirmedAt: freezed == confirmedAt ? _self.confirmedAt : confirmedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,receiptName: freezed == receiptName ? _self.receiptName : receiptName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$NewDonation {

 DonationType get type; String get donorName; String get phone; bool get showName; String get method; DonationOrigin get origin; DonationStatus get status;/// Data da doação (registro manual); no aviso público é a do servidor.
 DateTime? get donatedAt; int? get amountCents; String? get itemName; String? get quantity; String? get message;/// Comprovante (obrigatório na doação financeira, ADR 0012).
 Receipt? get receipt;
/// Create a copy of NewDonation
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NewDonationCopyWith<NewDonation> get copyWith => _$NewDonationCopyWithImpl<NewDonation>(this as NewDonation, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as NewDonation;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NewDonation&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.donorName, _this.donorName) || other.donorName == _this.donorName)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.showName, _this.showName) || other.showName == _this.showName)&&(identical(other.method, _this.method) || other.method == _this.method)&&(identical(other.origin, _this.origin) || other.origin == _this.origin)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.donatedAt, _this.donatedAt) || other.donatedAt == _this.donatedAt)&&(identical(other.amountCents, _this.amountCents) || other.amountCents == _this.amountCents)&&(identical(other.itemName, _this.itemName) || other.itemName == _this.itemName)&&(identical(other.quantity, _this.quantity) || other.quantity == _this.quantity)&&(identical(other.message, _this.message) || other.message == _this.message)&&(identical(other.receipt, _this.receipt) || other.receipt == _this.receipt));
}


@override
int get hashCode {
  final _this = this as NewDonation;
  return Object.hash(runtimeType,_this.type,_this.donorName,_this.phone,_this.showName,_this.method,_this.origin,_this.status,_this.donatedAt,_this.amountCents,_this.itemName,_this.quantity,_this.message,_this.receipt);
}

@override
String toString() {
  final _this = this as NewDonation;
  return 'NewDonation(type: ${_this.type}, donorName: ${_this.donorName}, phone: ${_this.phone}, showName: ${_this.showName}, method: ${_this.method}, origin: ${_this.origin}, status: ${_this.status}, donatedAt: ${_this.donatedAt}, amountCents: ${_this.amountCents}, itemName: ${_this.itemName}, quantity: ${_this.quantity}, message: ${_this.message}, receipt: ${_this.receipt})';
}


}

/// @nodoc
abstract mixin class $NewDonationCopyWith<$Res>  {
  factory $NewDonationCopyWith(NewDonation value, $Res Function(NewDonation) _then) = _$NewDonationCopyWithImpl;
@useResult
$Res call({
 DonationType type, String donorName, String phone, bool showName, String method, DonationOrigin origin, DonationStatus status, DateTime? donatedAt, int? amountCents, String? itemName, String? quantity, String? message, Receipt? receipt
});


$ReceiptCopyWith<$Res>? get receipt;

}
/// @nodoc
class _$NewDonationCopyWithImpl<$Res>
    implements $NewDonationCopyWith<$Res> {
  _$NewDonationCopyWithImpl(this._self, this._then);

  final NewDonation _self;
  final $Res Function(NewDonation) _then;

/// Create a copy of NewDonation
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? type = null,Object? donorName = null,Object? phone = null,Object? showName = null,Object? method = null,Object? origin = null,Object? status = null,Object? donatedAt = freezed,Object? amountCents = freezed,Object? itemName = freezed,Object? quantity = freezed,Object? message = freezed,Object? receipt = freezed,}) {
  return _then(NewDonation(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as DonationType,donorName: null == donorName ? _self.donorName : donorName // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,showName: null == showName ? _self.showName : showName // ignore: cast_nullable_to_non_nullable
as bool,method: null == method ? _self.method : method // ignore: cast_nullable_to_non_nullable
as String,origin: null == origin ? _self.origin : origin // ignore: cast_nullable_to_non_nullable
as DonationOrigin,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as DonationStatus,donatedAt: freezed == donatedAt ? _self.donatedAt : donatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,amountCents: freezed == amountCents ? _self.amountCents : amountCents // ignore: cast_nullable_to_non_nullable
as int?,itemName: freezed == itemName ? _self.itemName : itemName // ignore: cast_nullable_to_non_nullable
as String?,quantity: freezed == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as String?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,receipt: freezed == receipt ? _self.receipt : receipt // ignore: cast_nullable_to_non_nullable
as Receipt?,
  ));
}
/// Create a copy of NewDonation
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReceiptCopyWith<$Res>? get receipt {
    if (_self.receipt == null) {
    return null;
  }

  return $ReceiptCopyWith<$Res>(_self.receipt!, (value) {
    return _then(_self.copyWith(receipt: value));
  });
}
}


/// Adds pattern-matching-related methods to [NewDonation].
extension NewDonationPatterns on NewDonation {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NewDonation value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NewDonation() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NewDonation value)  $default,){
final _that = this;
switch (_that) {
case _NewDonation():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NewDonation value)?  $default,){
final _that = this;
switch (_that) {
case _NewDonation() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DonationType type,  String donorName,  String phone,  bool showName,  String method,  DonationOrigin origin,  DonationStatus status,  DateTime? donatedAt,  int? amountCents,  String? itemName,  String? quantity,  String? message,  Receipt? receipt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NewDonation() when $default != null:
return $default(_that.type,_that.donorName,_that.phone,_that.showName,_that.method,_that.origin,_that.status,_that.donatedAt,_that.amountCents,_that.itemName,_that.quantity,_that.message,_that.receipt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DonationType type,  String donorName,  String phone,  bool showName,  String method,  DonationOrigin origin,  DonationStatus status,  DateTime? donatedAt,  int? amountCents,  String? itemName,  String? quantity,  String? message,  Receipt? receipt)  $default,) {final _that = this;
switch (_that) {
case _NewDonation():
return $default(_that.type,_that.donorName,_that.phone,_that.showName,_that.method,_that.origin,_that.status,_that.donatedAt,_that.amountCents,_that.itemName,_that.quantity,_that.message,_that.receipt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DonationType type,  String donorName,  String phone,  bool showName,  String method,  DonationOrigin origin,  DonationStatus status,  DateTime? donatedAt,  int? amountCents,  String? itemName,  String? quantity,  String? message,  Receipt? receipt)?  $default,) {final _that = this;
switch (_that) {
case _NewDonation() when $default != null:
return $default(_that.type,_that.donorName,_that.phone,_that.showName,_that.method,_that.origin,_that.status,_that.donatedAt,_that.amountCents,_that.itemName,_that.quantity,_that.message,_that.receipt);case _:
  return null;

}
}

}

/// @nodoc


class _NewDonation extends NewDonation {
  const _NewDonation({required this.type, required this.donorName, required this.phone, required this.showName, required this.method, required this.origin, this.status = DonationStatus.pending, this.donatedAt, this.amountCents, this.itemName, this.quantity, this.message, this.receipt}): super._();
  

@override final  DonationType type;
@override final  String donorName;
@override final  String phone;
@override final  bool showName;
@override final  String method;
@override final  DonationOrigin origin;
@override@JsonKey() final  DonationStatus status;
/// Data da doação (registro manual); no aviso público é a do servidor.
@override final  DateTime? donatedAt;
@override final  int? amountCents;
@override final  String? itemName;
@override final  String? quantity;
@override final  String? message;
/// Comprovante (obrigatório na doação financeira, ADR 0012).
@override final  Receipt? receipt;

/// Create a copy of NewDonation
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NewDonationCopyWith<_NewDonation> get copyWith => __$NewDonationCopyWithImpl<_NewDonation>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NewDonation&&(identical(other.type, type) || other.type == type)&&(identical(other.donorName, donorName) || other.donorName == donorName)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.showName, showName) || other.showName == showName)&&(identical(other.method, method) || other.method == method)&&(identical(other.origin, origin) || other.origin == origin)&&(identical(other.status, status) || other.status == status)&&(identical(other.donatedAt, donatedAt) || other.donatedAt == donatedAt)&&(identical(other.amountCents, amountCents) || other.amountCents == amountCents)&&(identical(other.itemName, itemName) || other.itemName == itemName)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.message, message) || other.message == message)&&(identical(other.receipt, receipt) || other.receipt == receipt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,type,donorName,phone,showName,method,origin,status,donatedAt,amountCents,itemName,quantity,message,receipt);
}

@override
String toString() {
    return 'NewDonation(type: $type, donorName: $donorName, phone: $phone, showName: $showName, method: $method, origin: $origin, status: $status, donatedAt: $donatedAt, amountCents: $amountCents, itemName: $itemName, quantity: $quantity, message: $message, receipt: $receipt)';
}


}

/// @nodoc
abstract mixin class _$NewDonationCopyWith<$Res> implements $NewDonationCopyWith<$Res> {
  factory _$NewDonationCopyWith(_NewDonation value, $Res Function(_NewDonation) _then) = __$NewDonationCopyWithImpl;
@override @useResult
$Res call({
 DonationType type, String donorName, String phone, bool showName, String method, DonationOrigin origin, DonationStatus status, DateTime? donatedAt, int? amountCents, String? itemName, String? quantity, String? message, Receipt? receipt
});


@override $ReceiptCopyWith<$Res>? get receipt;

}
/// @nodoc
class __$NewDonationCopyWithImpl<$Res>
    implements _$NewDonationCopyWith<$Res> {
  __$NewDonationCopyWithImpl(this._self, this._then);

  final _NewDonation _self;
  final $Res Function(_NewDonation) _then;

/// Create a copy of NewDonation
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? type = null,Object? donorName = null,Object? phone = null,Object? showName = null,Object? method = null,Object? origin = null,Object? status = null,Object? donatedAt = freezed,Object? amountCents = freezed,Object? itemName = freezed,Object? quantity = freezed,Object? message = freezed,Object? receipt = freezed,}) {
  return _then(_NewDonation(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as DonationType,donorName: null == donorName ? _self.donorName : donorName // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,showName: null == showName ? _self.showName : showName // ignore: cast_nullable_to_non_nullable
as bool,method: null == method ? _self.method : method // ignore: cast_nullable_to_non_nullable
as String,origin: null == origin ? _self.origin : origin // ignore: cast_nullable_to_non_nullable
as DonationOrigin,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as DonationStatus,donatedAt: freezed == donatedAt ? _self.donatedAt : donatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,amountCents: freezed == amountCents ? _self.amountCents : amountCents // ignore: cast_nullable_to_non_nullable
as int?,itemName: freezed == itemName ? _self.itemName : itemName // ignore: cast_nullable_to_non_nullable
as String?,quantity: freezed == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as String?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,receipt: freezed == receipt ? _self.receipt : receipt // ignore: cast_nullable_to_non_nullable
as Receipt?,
  ));
}

/// Create a copy of NewDonation
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReceiptCopyWith<$Res>? get receipt {
    if (_self.receipt == null) {
    return null;
  }

  return $ReceiptCopyWith<$Res>(_self.receipt!, (value) {
    return _then(_self.copyWith(receipt: value));
  });
}
}

// dart format on
