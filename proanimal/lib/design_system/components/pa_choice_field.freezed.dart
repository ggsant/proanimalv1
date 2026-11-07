// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pa_choice_field.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PaChoiceOption<T> {

 T get value; String get label;
/// Create a copy of PaChoiceOption
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PaChoiceOptionCopyWith<T, PaChoiceOption<T>> get copyWith => _$PaChoiceOptionCopyWithImpl<T, PaChoiceOption<T>>(this as PaChoiceOption<T>, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PaChoiceOption<T>;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PaChoiceOption<T>&&const DeepCollectionEquality().equals(other.value, _this.value)&&(identical(other.label, _this.label) || other.label == _this.label));
}


@override
int get hashCode {
  final _this = this as PaChoiceOption<T>;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.value),_this.label);
}

@override
String toString() {
  final _this = this as PaChoiceOption<T>;
  return 'PaChoiceOption<$T>(value: ${_this.value}, label: ${_this.label})';
}


}

/// @nodoc
abstract mixin class $PaChoiceOptionCopyWith<T,$Res>  {
  factory $PaChoiceOptionCopyWith(PaChoiceOption<T> value, $Res Function(PaChoiceOption<T>) _then) = _$PaChoiceOptionCopyWithImpl;
@useResult
$Res call({
 T value, String label
});




}
/// @nodoc
class _$PaChoiceOptionCopyWithImpl<T,$Res>
    implements $PaChoiceOptionCopyWith<T, $Res> {
  _$PaChoiceOptionCopyWithImpl(this._self, this._then);

  final PaChoiceOption<T> _self;
  final $Res Function(PaChoiceOption<T>) _then;

/// Create a copy of PaChoiceOption
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? value = freezed,Object? label = null,}) {
  return _then(PaChoiceOption(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as T,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [PaChoiceOption].
extension PaChoiceOptionPatterns<T> on PaChoiceOption<T> {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PaChoiceOption<T> value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PaChoiceOption() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PaChoiceOption<T> value)  $default,){
final _that = this;
switch (_that) {
case _PaChoiceOption():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PaChoiceOption<T> value)?  $default,){
final _that = this;
switch (_that) {
case _PaChoiceOption() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( T value,  String label)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PaChoiceOption() when $default != null:
return $default(_that.value,_that.label);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( T value,  String label)  $default,) {final _that = this;
switch (_that) {
case _PaChoiceOption():
return $default(_that.value,_that.label);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( T value,  String label)?  $default,) {final _that = this;
switch (_that) {
case _PaChoiceOption() when $default != null:
return $default(_that.value,_that.label);case _:
  return null;

}
}

}

/// @nodoc


class _PaChoiceOption<T> implements PaChoiceOption<T> {
  const _PaChoiceOption({required this.value, required this.label});
  

@override final  T value;
@override final  String label;

/// Create a copy of PaChoiceOption
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PaChoiceOptionCopyWith<T, _PaChoiceOption<T>> get copyWith => __$PaChoiceOptionCopyWithImpl<T, _PaChoiceOption<T>>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PaChoiceOption<T>&&const DeepCollectionEquality().equals(other.value, value)&&(identical(other.label, label) || other.label == label));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(value),label);
}

@override
String toString() {
    return 'PaChoiceOption<$T>(value: $value, label: $label)';
}


}

/// @nodoc
abstract mixin class _$PaChoiceOptionCopyWith<T,$Res> implements $PaChoiceOptionCopyWith<T, $Res> {
  factory _$PaChoiceOptionCopyWith(_PaChoiceOption<T> value, $Res Function(_PaChoiceOption<T>) _then) = __$PaChoiceOptionCopyWithImpl;
@override @useResult
$Res call({
 T value, String label
});




}
/// @nodoc
class __$PaChoiceOptionCopyWithImpl<T,$Res>
    implements _$PaChoiceOptionCopyWith<T, $Res> {
  __$PaChoiceOptionCopyWithImpl(this._self, this._then);

  final _PaChoiceOption<T> _self;
  final $Res Function(_PaChoiceOption<T>) _then;

/// Create a copy of PaChoiceOption
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? value = freezed,Object? label = null,}) {
  return _then(_PaChoiceOption<T>(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as T,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
