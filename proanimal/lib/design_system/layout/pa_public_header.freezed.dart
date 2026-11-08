// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pa_public_header.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PaHeaderTab {

 String get label;/// A aba da página atual (sublinhada e lida como "selecionada").
 bool get selected; VoidCallback? get onPressed;/// Aviso curto ao lado de uma aba sem ação (ex.: "Em breve").
 String? get hint;
/// Create a copy of PaHeaderTab
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PaHeaderTabCopyWith<PaHeaderTab> get copyWith => _$PaHeaderTabCopyWithImpl<PaHeaderTab>(this as PaHeaderTab, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PaHeaderTab;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PaHeaderTab&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.selected, _this.selected) || other.selected == _this.selected)&&(identical(other.onPressed, _this.onPressed) || other.onPressed == _this.onPressed)&&(identical(other.hint, _this.hint) || other.hint == _this.hint));
}


@override
int get hashCode {
  final _this = this as PaHeaderTab;
  return Object.hash(runtimeType,_this.label,_this.selected,_this.onPressed,_this.hint);
}

@override
String toString() {
  final _this = this as PaHeaderTab;
  return 'PaHeaderTab(label: ${_this.label}, selected: ${_this.selected}, onPressed: ${_this.onPressed}, hint: ${_this.hint})';
}


}

/// @nodoc
abstract mixin class $PaHeaderTabCopyWith<$Res>  {
  factory $PaHeaderTabCopyWith(PaHeaderTab value, $Res Function(PaHeaderTab) _then) = _$PaHeaderTabCopyWithImpl;
@useResult
$Res call({
 String label, bool selected, VoidCallback? onPressed, String? hint
});




}
/// @nodoc
class _$PaHeaderTabCopyWithImpl<$Res>
    implements $PaHeaderTabCopyWith<$Res> {
  _$PaHeaderTabCopyWithImpl(this._self, this._then);

  final PaHeaderTab _self;
  final $Res Function(PaHeaderTab) _then;

/// Create a copy of PaHeaderTab
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? label = null,Object? selected = null,Object? onPressed = freezed,Object? hint = freezed,}) {
  return _then(PaHeaderTab(
label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,selected: null == selected ? _self.selected : selected // ignore: cast_nullable_to_non_nullable
as bool,onPressed: freezed == onPressed ? _self.onPressed : onPressed // ignore: cast_nullable_to_non_nullable
as VoidCallback?,hint: freezed == hint ? _self.hint : hint // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PaHeaderTab].
extension PaHeaderTabPatterns on PaHeaderTab {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PaHeaderTab value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PaHeaderTab() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PaHeaderTab value)  $default,){
final _that = this;
switch (_that) {
case _PaHeaderTab():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PaHeaderTab value)?  $default,){
final _that = this;
switch (_that) {
case _PaHeaderTab() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String label,  bool selected,  VoidCallback? onPressed,  String? hint)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PaHeaderTab() when $default != null:
return $default(_that.label,_that.selected,_that.onPressed,_that.hint);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String label,  bool selected,  VoidCallback? onPressed,  String? hint)  $default,) {final _that = this;
switch (_that) {
case _PaHeaderTab():
return $default(_that.label,_that.selected,_that.onPressed,_that.hint);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String label,  bool selected,  VoidCallback? onPressed,  String? hint)?  $default,) {final _that = this;
switch (_that) {
case _PaHeaderTab() when $default != null:
return $default(_that.label,_that.selected,_that.onPressed,_that.hint);case _:
  return null;

}
}

}

/// @nodoc


class _PaHeaderTab implements PaHeaderTab {
  const _PaHeaderTab({required this.label, this.selected = false, this.onPressed, this.hint});
  

@override final  String label;
/// A aba da página atual (sublinhada e lida como "selecionada").
@override@JsonKey() final  bool selected;
@override final  VoidCallback? onPressed;
/// Aviso curto ao lado de uma aba sem ação (ex.: "Em breve").
@override final  String? hint;

/// Create a copy of PaHeaderTab
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PaHeaderTabCopyWith<_PaHeaderTab> get copyWith => __$PaHeaderTabCopyWithImpl<_PaHeaderTab>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PaHeaderTab&&(identical(other.label, label) || other.label == label)&&(identical(other.selected, selected) || other.selected == selected)&&(identical(other.onPressed, onPressed) || other.onPressed == onPressed)&&(identical(other.hint, hint) || other.hint == hint));
}


@override
int get hashCode {
    return Object.hash(runtimeType,label,selected,onPressed,hint);
}

@override
String toString() {
    return 'PaHeaderTab(label: $label, selected: $selected, onPressed: $onPressed, hint: $hint)';
}


}

/// @nodoc
abstract mixin class _$PaHeaderTabCopyWith<$Res> implements $PaHeaderTabCopyWith<$Res> {
  factory _$PaHeaderTabCopyWith(_PaHeaderTab value, $Res Function(_PaHeaderTab) _then) = __$PaHeaderTabCopyWithImpl;
@override @useResult
$Res call({
 String label, bool selected, VoidCallback? onPressed, String? hint
});




}
/// @nodoc
class __$PaHeaderTabCopyWithImpl<$Res>
    implements _$PaHeaderTabCopyWith<$Res> {
  __$PaHeaderTabCopyWithImpl(this._self, this._then);

  final _PaHeaderTab _self;
  final $Res Function(_PaHeaderTab) _then;

/// Create a copy of PaHeaderTab
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? label = null,Object? selected = null,Object? onPressed = freezed,Object? hint = freezed,}) {
  return _then(_PaHeaderTab(
label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,selected: null == selected ? _self.selected : selected // ignore: cast_nullable_to_non_nullable
as bool,onPressed: freezed == onPressed ? _self.onPressed : onPressed // ignore: cast_nullable_to_non_nullable
as VoidCallback?,hint: freezed == hint ? _self.hint : hint // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
