// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pa_public_footer.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PaFooterLink {

 String get label; VoidCallback? get onPressed; String? get hint;
/// Create a copy of PaFooterLink
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PaFooterLinkCopyWith<PaFooterLink> get copyWith => _$PaFooterLinkCopyWithImpl<PaFooterLink>(this as PaFooterLink, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PaFooterLink;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PaFooterLink&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.onPressed, _this.onPressed) || other.onPressed == _this.onPressed)&&(identical(other.hint, _this.hint) || other.hint == _this.hint));
}


@override
int get hashCode {
  final _this = this as PaFooterLink;
  return Object.hash(runtimeType,_this.label,_this.onPressed,_this.hint);
}

@override
String toString() {
  final _this = this as PaFooterLink;
  return 'PaFooterLink(label: ${_this.label}, onPressed: ${_this.onPressed}, hint: ${_this.hint})';
}


}

/// @nodoc
abstract mixin class $PaFooterLinkCopyWith<$Res>  {
  factory $PaFooterLinkCopyWith(PaFooterLink value, $Res Function(PaFooterLink) _then) = _$PaFooterLinkCopyWithImpl;
@useResult
$Res call({
 String label, VoidCallback? onPressed, String? hint
});




}
/// @nodoc
class _$PaFooterLinkCopyWithImpl<$Res>
    implements $PaFooterLinkCopyWith<$Res> {
  _$PaFooterLinkCopyWithImpl(this._self, this._then);

  final PaFooterLink _self;
  final $Res Function(PaFooterLink) _then;

/// Create a copy of PaFooterLink
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? label = null,Object? onPressed = freezed,Object? hint = freezed,}) {
  return _then(PaFooterLink(
label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,onPressed: freezed == onPressed ? _self.onPressed : onPressed // ignore: cast_nullable_to_non_nullable
as VoidCallback?,hint: freezed == hint ? _self.hint : hint // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PaFooterLink].
extension PaFooterLinkPatterns on PaFooterLink {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PaFooterLink value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PaFooterLink() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PaFooterLink value)  $default,){
final _that = this;
switch (_that) {
case _PaFooterLink():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PaFooterLink value)?  $default,){
final _that = this;
switch (_that) {
case _PaFooterLink() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String label,  VoidCallback? onPressed,  String? hint)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PaFooterLink() when $default != null:
return $default(_that.label,_that.onPressed,_that.hint);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String label,  VoidCallback? onPressed,  String? hint)  $default,) {final _that = this;
switch (_that) {
case _PaFooterLink():
return $default(_that.label,_that.onPressed,_that.hint);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String label,  VoidCallback? onPressed,  String? hint)?  $default,) {final _that = this;
switch (_that) {
case _PaFooterLink() when $default != null:
return $default(_that.label,_that.onPressed,_that.hint);case _:
  return null;

}
}

}

/// @nodoc


class _PaFooterLink implements PaFooterLink {
  const _PaFooterLink({required this.label, this.onPressed, this.hint});
  

@override final  String label;
@override final  VoidCallback? onPressed;
@override final  String? hint;

/// Create a copy of PaFooterLink
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PaFooterLinkCopyWith<_PaFooterLink> get copyWith => __$PaFooterLinkCopyWithImpl<_PaFooterLink>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PaFooterLink&&(identical(other.label, label) || other.label == label)&&(identical(other.onPressed, onPressed) || other.onPressed == onPressed)&&(identical(other.hint, hint) || other.hint == hint));
}


@override
int get hashCode {
    return Object.hash(runtimeType,label,onPressed,hint);
}

@override
String toString() {
    return 'PaFooterLink(label: $label, onPressed: $onPressed, hint: $hint)';
}


}

/// @nodoc
abstract mixin class _$PaFooterLinkCopyWith<$Res> implements $PaFooterLinkCopyWith<$Res> {
  factory _$PaFooterLinkCopyWith(_PaFooterLink value, $Res Function(_PaFooterLink) _then) = __$PaFooterLinkCopyWithImpl;
@override @useResult
$Res call({
 String label, VoidCallback? onPressed, String? hint
});




}
/// @nodoc
class __$PaFooterLinkCopyWithImpl<$Res>
    implements _$PaFooterLinkCopyWith<$Res> {
  __$PaFooterLinkCopyWithImpl(this._self, this._then);

  final _PaFooterLink _self;
  final $Res Function(_PaFooterLink) _then;

/// Create a copy of PaFooterLink
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? label = null,Object? onPressed = freezed,Object? hint = freezed,}) {
  return _then(_PaFooterLink(
label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,onPressed: freezed == onPressed ? _self.onPressed : onPressed // ignore: cast_nullable_to_non_nullable
as VoidCallback?,hint: freezed == hint ? _self.hint : hint // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
