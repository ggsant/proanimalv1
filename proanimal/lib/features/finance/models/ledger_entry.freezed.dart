// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ledger_entry.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$LedgerEntry {

 String get id; LedgerType get type;/// O que a página pública mostra. Em receita de doação é "Doação · nome"
/// (nome autorizado) ou "Doação anônima".
 String get description; int get amountCents; LedgerCategory get category; DateTime get date; bool get isPublic; LedgerSource get source; String get receiptName; String get receiptType; DateTime get createdAt; DateTime get updatedAt;/// Nome real do doador (só equipe).
 String? get donorName;/// O nome do doador aparece na página pública agora.
 bool? get donorShowName;/// O doador autorizou divulgar o nome (a equipe só pode divulgar, de novo,
/// quem autorizou).
 bool? get donorAuthorized;
/// Create a copy of LedgerEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LedgerEntryCopyWith<LedgerEntry> get copyWith => _$LedgerEntryCopyWithImpl<LedgerEntry>(this as LedgerEntry, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as LedgerEntry;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LedgerEntry&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.amountCents, _this.amountCents) || other.amountCents == _this.amountCents)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.isPublic, _this.isPublic) || other.isPublic == _this.isPublic)&&(identical(other.source, _this.source) || other.source == _this.source)&&(identical(other.receiptName, _this.receiptName) || other.receiptName == _this.receiptName)&&(identical(other.receiptType, _this.receiptType) || other.receiptType == _this.receiptType)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.donorName, _this.donorName) || other.donorName == _this.donorName)&&(identical(other.donorShowName, _this.donorShowName) || other.donorShowName == _this.donorShowName)&&(identical(other.donorAuthorized, _this.donorAuthorized) || other.donorAuthorized == _this.donorAuthorized));
}


@override
int get hashCode {
  final _this = this as LedgerEntry;
  return Object.hash(runtimeType,_this.id,_this.type,_this.description,_this.amountCents,_this.category,_this.date,_this.isPublic,_this.source,_this.receiptName,_this.receiptType,_this.createdAt,_this.updatedAt,_this.donorName,_this.donorShowName,_this.donorAuthorized);
}

@override
String toString() {
  final _this = this as LedgerEntry;
  return 'LedgerEntry(id: ${_this.id}, type: ${_this.type}, description: ${_this.description}, amountCents: ${_this.amountCents}, category: ${_this.category}, date: ${_this.date}, isPublic: ${_this.isPublic}, source: ${_this.source}, receiptName: ${_this.receiptName}, receiptType: ${_this.receiptType}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, donorName: ${_this.donorName}, donorShowName: ${_this.donorShowName}, donorAuthorized: ${_this.donorAuthorized})';
}


}

/// @nodoc
abstract mixin class $LedgerEntryCopyWith<$Res>  {
  factory $LedgerEntryCopyWith(LedgerEntry value, $Res Function(LedgerEntry) _then) = _$LedgerEntryCopyWithImpl;
@useResult
$Res call({
 String id, LedgerType type, String description, int amountCents, LedgerCategory category, DateTime date, bool isPublic, LedgerSource source, String receiptName, String receiptType, DateTime createdAt, DateTime updatedAt, String? donorName, bool? donorShowName, bool? donorAuthorized
});




}
/// @nodoc
class _$LedgerEntryCopyWithImpl<$Res>
    implements $LedgerEntryCopyWith<$Res> {
  _$LedgerEntryCopyWithImpl(this._self, this._then);

  final LedgerEntry _self;
  final $Res Function(LedgerEntry) _then;

/// Create a copy of LedgerEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? type = null,Object? description = null,Object? amountCents = null,Object? category = null,Object? date = null,Object? isPublic = null,Object? source = null,Object? receiptName = null,Object? receiptType = null,Object? createdAt = null,Object? updatedAt = null,Object? donorName = freezed,Object? donorShowName = freezed,Object? donorAuthorized = freezed,}) {
  return _then(LedgerEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as LedgerType,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,amountCents: null == amountCents ? _self.amountCents : amountCents // ignore: cast_nullable_to_non_nullable
as int,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as LedgerCategory,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,isPublic: null == isPublic ? _self.isPublic : isPublic // ignore: cast_nullable_to_non_nullable
as bool,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as LedgerSource,receiptName: null == receiptName ? _self.receiptName : receiptName // ignore: cast_nullable_to_non_nullable
as String,receiptType: null == receiptType ? _self.receiptType : receiptType // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,donorName: freezed == donorName ? _self.donorName : donorName // ignore: cast_nullable_to_non_nullable
as String?,donorShowName: freezed == donorShowName ? _self.donorShowName : donorShowName // ignore: cast_nullable_to_non_nullable
as bool?,donorAuthorized: freezed == donorAuthorized ? _self.donorAuthorized : donorAuthorized // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}

}


/// Adds pattern-matching-related methods to [LedgerEntry].
extension LedgerEntryPatterns on LedgerEntry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LedgerEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LedgerEntry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LedgerEntry value)  $default,){
final _that = this;
switch (_that) {
case _LedgerEntry():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LedgerEntry value)?  $default,){
final _that = this;
switch (_that) {
case _LedgerEntry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  LedgerType type,  String description,  int amountCents,  LedgerCategory category,  DateTime date,  bool isPublic,  LedgerSource source,  String receiptName,  String receiptType,  DateTime createdAt,  DateTime updatedAt,  String? donorName,  bool? donorShowName,  bool? donorAuthorized)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LedgerEntry() when $default != null:
return $default(_that.id,_that.type,_that.description,_that.amountCents,_that.category,_that.date,_that.isPublic,_that.source,_that.receiptName,_that.receiptType,_that.createdAt,_that.updatedAt,_that.donorName,_that.donorShowName,_that.donorAuthorized);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  LedgerType type,  String description,  int amountCents,  LedgerCategory category,  DateTime date,  bool isPublic,  LedgerSource source,  String receiptName,  String receiptType,  DateTime createdAt,  DateTime updatedAt,  String? donorName,  bool? donorShowName,  bool? donorAuthorized)  $default,) {final _that = this;
switch (_that) {
case _LedgerEntry():
return $default(_that.id,_that.type,_that.description,_that.amountCents,_that.category,_that.date,_that.isPublic,_that.source,_that.receiptName,_that.receiptType,_that.createdAt,_that.updatedAt,_that.donorName,_that.donorShowName,_that.donorAuthorized);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  LedgerType type,  String description,  int amountCents,  LedgerCategory category,  DateTime date,  bool isPublic,  LedgerSource source,  String receiptName,  String receiptType,  DateTime createdAt,  DateTime updatedAt,  String? donorName,  bool? donorShowName,  bool? donorAuthorized)?  $default,) {final _that = this;
switch (_that) {
case _LedgerEntry() when $default != null:
return $default(_that.id,_that.type,_that.description,_that.amountCents,_that.category,_that.date,_that.isPublic,_that.source,_that.receiptName,_that.receiptType,_that.createdAt,_that.updatedAt,_that.donorName,_that.donorShowName,_that.donorAuthorized);case _:
  return null;

}
}

}

/// @nodoc


class _LedgerEntry extends LedgerEntry {
  const _LedgerEntry({required this.id, required this.type, required this.description, required this.amountCents, required this.category, required this.date, required this.isPublic, required this.source, required this.receiptName, required this.receiptType, required this.createdAt, required this.updatedAt, this.donorName, this.donorShowName, this.donorAuthorized}): super._();
  

@override final  String id;
@override final  LedgerType type;
/// O que a página pública mostra. Em receita de doação é "Doação · nome"
/// (nome autorizado) ou "Doação anônima".
@override final  String description;
@override final  int amountCents;
@override final  LedgerCategory category;
@override final  DateTime date;
@override final  bool isPublic;
@override final  LedgerSource source;
@override final  String receiptName;
@override final  String receiptType;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
/// Nome real do doador (só equipe).
@override final  String? donorName;
/// O nome do doador aparece na página pública agora.
@override final  bool? donorShowName;
/// O doador autorizou divulgar o nome (a equipe só pode divulgar, de novo,
/// quem autorizou).
@override final  bool? donorAuthorized;

/// Create a copy of LedgerEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LedgerEntryCopyWith<_LedgerEntry> get copyWith => __$LedgerEntryCopyWithImpl<_LedgerEntry>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LedgerEntry&&(identical(other.id, id) || other.id == id)&&(identical(other.type, type) || other.type == type)&&(identical(other.description, description) || other.description == description)&&(identical(other.amountCents, amountCents) || other.amountCents == amountCents)&&(identical(other.category, category) || other.category == category)&&(identical(other.date, date) || other.date == date)&&(identical(other.isPublic, isPublic) || other.isPublic == isPublic)&&(identical(other.source, source) || other.source == source)&&(identical(other.receiptName, receiptName) || other.receiptName == receiptName)&&(identical(other.receiptType, receiptType) || other.receiptType == receiptType)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.donorName, donorName) || other.donorName == donorName)&&(identical(other.donorShowName, donorShowName) || other.donorShowName == donorShowName)&&(identical(other.donorAuthorized, donorAuthorized) || other.donorAuthorized == donorAuthorized));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,type,description,amountCents,category,date,isPublic,source,receiptName,receiptType,createdAt,updatedAt,donorName,donorShowName,donorAuthorized);
}

@override
String toString() {
    return 'LedgerEntry(id: $id, type: $type, description: $description, amountCents: $amountCents, category: $category, date: $date, isPublic: $isPublic, source: $source, receiptName: $receiptName, receiptType: $receiptType, createdAt: $createdAt, updatedAt: $updatedAt, donorName: $donorName, donorShowName: $donorShowName, donorAuthorized: $donorAuthorized)';
}


}

/// @nodoc
abstract mixin class _$LedgerEntryCopyWith<$Res> implements $LedgerEntryCopyWith<$Res> {
  factory _$LedgerEntryCopyWith(_LedgerEntry value, $Res Function(_LedgerEntry) _then) = __$LedgerEntryCopyWithImpl;
@override @useResult
$Res call({
 String id, LedgerType type, String description, int amountCents, LedgerCategory category, DateTime date, bool isPublic, LedgerSource source, String receiptName, String receiptType, DateTime createdAt, DateTime updatedAt, String? donorName, bool? donorShowName, bool? donorAuthorized
});




}
/// @nodoc
class __$LedgerEntryCopyWithImpl<$Res>
    implements _$LedgerEntryCopyWith<$Res> {
  __$LedgerEntryCopyWithImpl(this._self, this._then);

  final _LedgerEntry _self;
  final $Res Function(_LedgerEntry) _then;

/// Create a copy of LedgerEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? type = null,Object? description = null,Object? amountCents = null,Object? category = null,Object? date = null,Object? isPublic = null,Object? source = null,Object? receiptName = null,Object? receiptType = null,Object? createdAt = null,Object? updatedAt = null,Object? donorName = freezed,Object? donorShowName = freezed,Object? donorAuthorized = freezed,}) {
  return _then(_LedgerEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as LedgerType,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,amountCents: null == amountCents ? _self.amountCents : amountCents // ignore: cast_nullable_to_non_nullable
as int,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as LedgerCategory,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,isPublic: null == isPublic ? _self.isPublic : isPublic // ignore: cast_nullable_to_non_nullable
as bool,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as LedgerSource,receiptName: null == receiptName ? _self.receiptName : receiptName // ignore: cast_nullable_to_non_nullable
as String,receiptType: null == receiptType ? _self.receiptType : receiptType // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,donorName: freezed == donorName ? _self.donorName : donorName // ignore: cast_nullable_to_non_nullable
as String?,donorShowName: freezed == donorShowName ? _self.donorShowName : donorShowName // ignore: cast_nullable_to_non_nullable
as bool?,donorAuthorized: freezed == donorAuthorized ? _self.donorAuthorized : donorAuthorized // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}


}

/// @nodoc
mixin _$NewLedgerEntry {

 LedgerType get type; String get description; int get amountCents; LedgerCategory get category; DateTime get date; bool get isPublic;/// Obrigatório ao criar; na edição, `null` mantém o comprovante atual.
 Receipt? get receipt;
/// Create a copy of NewLedgerEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NewLedgerEntryCopyWith<NewLedgerEntry> get copyWith => _$NewLedgerEntryCopyWithImpl<NewLedgerEntry>(this as NewLedgerEntry, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as NewLedgerEntry;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NewLedgerEntry&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.amountCents, _this.amountCents) || other.amountCents == _this.amountCents)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.isPublic, _this.isPublic) || other.isPublic == _this.isPublic)&&(identical(other.receipt, _this.receipt) || other.receipt == _this.receipt));
}


@override
int get hashCode {
  final _this = this as NewLedgerEntry;
  return Object.hash(runtimeType,_this.type,_this.description,_this.amountCents,_this.category,_this.date,_this.isPublic,_this.receipt);
}

@override
String toString() {
  final _this = this as NewLedgerEntry;
  return 'NewLedgerEntry(type: ${_this.type}, description: ${_this.description}, amountCents: ${_this.amountCents}, category: ${_this.category}, date: ${_this.date}, isPublic: ${_this.isPublic}, receipt: ${_this.receipt})';
}


}

/// @nodoc
abstract mixin class $NewLedgerEntryCopyWith<$Res>  {
  factory $NewLedgerEntryCopyWith(NewLedgerEntry value, $Res Function(NewLedgerEntry) _then) = _$NewLedgerEntryCopyWithImpl;
@useResult
$Res call({
 LedgerType type, String description, int amountCents, LedgerCategory category, DateTime date, bool isPublic, Receipt? receipt
});


$ReceiptCopyWith<$Res>? get receipt;

}
/// @nodoc
class _$NewLedgerEntryCopyWithImpl<$Res>
    implements $NewLedgerEntryCopyWith<$Res> {
  _$NewLedgerEntryCopyWithImpl(this._self, this._then);

  final NewLedgerEntry _self;
  final $Res Function(NewLedgerEntry) _then;

/// Create a copy of NewLedgerEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? type = null,Object? description = null,Object? amountCents = null,Object? category = null,Object? date = null,Object? isPublic = null,Object? receipt = freezed,}) {
  return _then(NewLedgerEntry(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as LedgerType,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,amountCents: null == amountCents ? _self.amountCents : amountCents // ignore: cast_nullable_to_non_nullable
as int,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as LedgerCategory,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,isPublic: null == isPublic ? _self.isPublic : isPublic // ignore: cast_nullable_to_non_nullable
as bool,receipt: freezed == receipt ? _self.receipt : receipt // ignore: cast_nullable_to_non_nullable
as Receipt?,
  ));
}
/// Create a copy of NewLedgerEntry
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


/// Adds pattern-matching-related methods to [NewLedgerEntry].
extension NewLedgerEntryPatterns on NewLedgerEntry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NewLedgerEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NewLedgerEntry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NewLedgerEntry value)  $default,){
final _that = this;
switch (_that) {
case _NewLedgerEntry():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NewLedgerEntry value)?  $default,){
final _that = this;
switch (_that) {
case _NewLedgerEntry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( LedgerType type,  String description,  int amountCents,  LedgerCategory category,  DateTime date,  bool isPublic,  Receipt? receipt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NewLedgerEntry() when $default != null:
return $default(_that.type,_that.description,_that.amountCents,_that.category,_that.date,_that.isPublic,_that.receipt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( LedgerType type,  String description,  int amountCents,  LedgerCategory category,  DateTime date,  bool isPublic,  Receipt? receipt)  $default,) {final _that = this;
switch (_that) {
case _NewLedgerEntry():
return $default(_that.type,_that.description,_that.amountCents,_that.category,_that.date,_that.isPublic,_that.receipt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( LedgerType type,  String description,  int amountCents,  LedgerCategory category,  DateTime date,  bool isPublic,  Receipt? receipt)?  $default,) {final _that = this;
switch (_that) {
case _NewLedgerEntry() when $default != null:
return $default(_that.type,_that.description,_that.amountCents,_that.category,_that.date,_that.isPublic,_that.receipt);case _:
  return null;

}
}

}

/// @nodoc


class _NewLedgerEntry implements NewLedgerEntry {
  const _NewLedgerEntry({required this.type, required this.description, required this.amountCents, required this.category, required this.date, required this.isPublic, this.receipt});
  

@override final  LedgerType type;
@override final  String description;
@override final  int amountCents;
@override final  LedgerCategory category;
@override final  DateTime date;
@override final  bool isPublic;
/// Obrigatório ao criar; na edição, `null` mantém o comprovante atual.
@override final  Receipt? receipt;

/// Create a copy of NewLedgerEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NewLedgerEntryCopyWith<_NewLedgerEntry> get copyWith => __$NewLedgerEntryCopyWithImpl<_NewLedgerEntry>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NewLedgerEntry&&(identical(other.type, type) || other.type == type)&&(identical(other.description, description) || other.description == description)&&(identical(other.amountCents, amountCents) || other.amountCents == amountCents)&&(identical(other.category, category) || other.category == category)&&(identical(other.date, date) || other.date == date)&&(identical(other.isPublic, isPublic) || other.isPublic == isPublic)&&(identical(other.receipt, receipt) || other.receipt == receipt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,type,description,amountCents,category,date,isPublic,receipt);
}

@override
String toString() {
    return 'NewLedgerEntry(type: $type, description: $description, amountCents: $amountCents, category: $category, date: $date, isPublic: $isPublic, receipt: $receipt)';
}


}

/// @nodoc
abstract mixin class _$NewLedgerEntryCopyWith<$Res> implements $NewLedgerEntryCopyWith<$Res> {
  factory _$NewLedgerEntryCopyWith(_NewLedgerEntry value, $Res Function(_NewLedgerEntry) _then) = __$NewLedgerEntryCopyWithImpl;
@override @useResult
$Res call({
 LedgerType type, String description, int amountCents, LedgerCategory category, DateTime date, bool isPublic, Receipt? receipt
});


@override $ReceiptCopyWith<$Res>? get receipt;

}
/// @nodoc
class __$NewLedgerEntryCopyWithImpl<$Res>
    implements _$NewLedgerEntryCopyWith<$Res> {
  __$NewLedgerEntryCopyWithImpl(this._self, this._then);

  final _NewLedgerEntry _self;
  final $Res Function(_NewLedgerEntry) _then;

/// Create a copy of NewLedgerEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? type = null,Object? description = null,Object? amountCents = null,Object? category = null,Object? date = null,Object? isPublic = null,Object? receipt = freezed,}) {
  return _then(_NewLedgerEntry(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as LedgerType,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,amountCents: null == amountCents ? _self.amountCents : amountCents // ignore: cast_nullable_to_non_nullable
as int,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as LedgerCategory,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,isPublic: null == isPublic ? _self.isPublic : isPublic // ignore: cast_nullable_to_non_nullable
as bool,receipt: freezed == receipt ? _self.receipt : receipt // ignore: cast_nullable_to_non_nullable
as Receipt?,
  ));
}

/// Create a copy of NewLedgerEntry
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
