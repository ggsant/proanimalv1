// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pa_confirm_dialog.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PaDialogAction<T> {

 T get value; String get label; PaButtonVariant get variant;
/// Create a copy of PaDialogAction
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PaDialogActionCopyWith<T, PaDialogAction<T>> get copyWith => _$PaDialogActionCopyWithImpl<T, PaDialogAction<T>>(this as PaDialogAction<T>, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PaDialogAction<T>;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PaDialogAction<T>&&const DeepCollectionEquality().equals(other.value, _this.value)&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.variant, _this.variant) || other.variant == _this.variant));
}


@override
int get hashCode {
  final _this = this as PaDialogAction<T>;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.value),_this.label,_this.variant);
}

@override
String toString() {
  final _this = this as PaDialogAction<T>;
  return 'PaDialogAction<$T>(value: ${_this.value}, label: ${_this.label}, variant: ${_this.variant})';
}


}

/// @nodoc
abstract mixin class $PaDialogActionCopyWith<T,$Res>  {
  factory $PaDialogActionCopyWith(PaDialogAction<T> value, $Res Function(PaDialogAction<T>) _then) = _$PaDialogActionCopyWithImpl;
@useResult
$Res call({
 T value, String label, PaButtonVariant variant
});




}
/// @nodoc
class _$PaDialogActionCopyWithImpl<T,$Res>
    implements $PaDialogActionCopyWith<T, $Res> {
  _$PaDialogActionCopyWithImpl(this._self, this._then);

  final PaDialogAction<T> _self;
  final $Res Function(PaDialogAction<T>) _then;

/// Create a copy of PaDialogAction
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? value = freezed,Object? label = null,Object? variant = null,}) {
  return _then(PaDialogAction(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as T,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,variant: null == variant ? _self.variant : variant // ignore: cast_nullable_to_non_nullable
as PaButtonVariant,
  ));
}

}


/// Adds pattern-matching-related methods to [PaDialogAction].
extension PaDialogActionPatterns<T> on PaDialogAction<T> {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PaDialogAction<T> value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PaDialogAction() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PaDialogAction<T> value)  $default,){
final _that = this;
switch (_that) {
case _PaDialogAction():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PaDialogAction<T> value)?  $default,){
final _that = this;
switch (_that) {
case _PaDialogAction() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( T value,  String label,  PaButtonVariant variant)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PaDialogAction() when $default != null:
return $default(_that.value,_that.label,_that.variant);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( T value,  String label,  PaButtonVariant variant)  $default,) {final _that = this;
switch (_that) {
case _PaDialogAction():
return $default(_that.value,_that.label,_that.variant);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( T value,  String label,  PaButtonVariant variant)?  $default,) {final _that = this;
switch (_that) {
case _PaDialogAction() when $default != null:
return $default(_that.value,_that.label,_that.variant);case _:
  return null;

}
}

}

/// @nodoc


class _PaDialogAction<T> implements PaDialogAction<T> {
  const _PaDialogAction({required this.value, required this.label, this.variant = PaButtonVariant.secondary});
  

@override final  T value;
@override final  String label;
@override@JsonKey() final  PaButtonVariant variant;

/// Create a copy of PaDialogAction
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PaDialogActionCopyWith<T, _PaDialogAction<T>> get copyWith => __$PaDialogActionCopyWithImpl<T, _PaDialogAction<T>>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PaDialogAction<T>&&const DeepCollectionEquality().equals(other.value, value)&&(identical(other.label, label) || other.label == label)&&(identical(other.variant, variant) || other.variant == variant));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(value),label,variant);
}

@override
String toString() {
    return 'PaDialogAction<$T>(value: $value, label: $label, variant: $variant)';
}


}

/// @nodoc
abstract mixin class _$PaDialogActionCopyWith<T,$Res> implements $PaDialogActionCopyWith<T, $Res> {
  factory _$PaDialogActionCopyWith(_PaDialogAction<T> value, $Res Function(_PaDialogAction<T>) _then) = __$PaDialogActionCopyWithImpl;
@override @useResult
$Res call({
 T value, String label, PaButtonVariant variant
});




}
/// @nodoc
class __$PaDialogActionCopyWithImpl<T,$Res>
    implements _$PaDialogActionCopyWith<T, $Res> {
  __$PaDialogActionCopyWithImpl(this._self, this._then);

  final _PaDialogAction<T> _self;
  final $Res Function(_PaDialogAction<T>) _then;

/// Create a copy of PaDialogAction
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? value = freezed,Object? label = null,Object? variant = null,}) {
  return _then(_PaDialogAction<T>(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as T,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,variant: null == variant ? _self.variant : variant // ignore: cast_nullable_to_non_nullable
as PaButtonVariant,
  ));
}


}

// dart format on
