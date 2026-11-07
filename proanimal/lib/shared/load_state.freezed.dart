// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'load_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$LoadState<T> {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is LoadState<T>);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'LoadState<$T>()';
}


}

/// @nodoc
class $LoadStateCopyWith<T,$Res>  {
$LoadStateCopyWith(LoadState<T> _, $Res Function(LoadState<T>) __);
}


/// Adds pattern-matching-related methods to [LoadState].
extension LoadStatePatterns<T> on LoadState<T> {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( LoadStateLoading<T> value)?  loading,TResult Function( LoadStateData<T> value)?  data,TResult Function( LoadStateError<T> value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case LoadStateLoading() when loading != null:
return loading(_that);case LoadStateData() when data != null:
return data(_that);case LoadStateError() when error != null:
return error(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( LoadStateLoading<T> value)  loading,required TResult Function( LoadStateData<T> value)  data,required TResult Function( LoadStateError<T> value)  error,}){
final _that = this;
switch (_that) {
case LoadStateLoading():
return loading(_that);case LoadStateData():
return data(_that);case LoadStateError():
return error(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( LoadStateLoading<T> value)?  loading,TResult? Function( LoadStateData<T> value)?  data,TResult? Function( LoadStateError<T> value)?  error,}){
final _that = this;
switch (_that) {
case LoadStateLoading() when loading != null:
return loading(_that);case LoadStateData() when data != null:
return data(_that);case LoadStateError() when error != null:
return error(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( T value)?  data,TResult Function( Object error)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case LoadStateLoading() when loading != null:
return loading();case LoadStateData() when data != null:
return data(_that.value);case LoadStateError() when error != null:
return error(_that.error);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( T value)  data,required TResult Function( Object error)  error,}) {final _that = this;
switch (_that) {
case LoadStateLoading():
return loading();case LoadStateData():
return data(_that.value);case LoadStateError():
return error(_that.error);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( T value)?  data,TResult? Function( Object error)?  error,}) {final _that = this;
switch (_that) {
case LoadStateLoading() when loading != null:
return loading();case LoadStateData() when data != null:
return data(_that.value);case LoadStateError() when error != null:
return error(_that.error);case _:
  return null;

}
}

}

/// @nodoc


class LoadStateLoading<T> implements LoadState<T> {
  const LoadStateLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is LoadStateLoading<T>);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'LoadState<$T>.loading()';
}


}




/// @nodoc


class LoadStateData<T> implements LoadState<T> {
  const LoadStateData(this.value);
  

 final  T value;

/// Create a copy of LoadState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LoadStateDataCopyWith<T, LoadStateData<T>> get copyWith => _$LoadStateDataCopyWithImpl<T, LoadStateData<T>>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is LoadStateData<T>&&const DeepCollectionEquality().equals(other.value, value));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(value));
}

@override
String toString() {
    return 'LoadState<$T>.data(value: $value)';
}


}

/// @nodoc
abstract mixin class $LoadStateDataCopyWith<T,$Res> implements $LoadStateCopyWith<T, $Res> {
  factory $LoadStateDataCopyWith(LoadStateData<T> value, $Res Function(LoadStateData<T>) _then) = _$LoadStateDataCopyWithImpl;
@useResult
$Res call({
 T value
});




}
/// @nodoc
class _$LoadStateDataCopyWithImpl<T,$Res>
    implements $LoadStateDataCopyWith<T, $Res> {
  _$LoadStateDataCopyWithImpl(this._self, this._then);

  final LoadStateData<T> _self;
  final $Res Function(LoadStateData<T>) _then;

/// Create a copy of LoadState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? value = freezed,}) {
  return _then(LoadStateData<T>(
freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as T,
  ));
}


}

/// @nodoc


class LoadStateError<T> implements LoadState<T> {
  const LoadStateError(this.error);
  

 final  Object error;

/// Create a copy of LoadState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LoadStateErrorCopyWith<T, LoadStateError<T>> get copyWith => _$LoadStateErrorCopyWithImpl<T, LoadStateError<T>>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is LoadStateError<T>&&const DeepCollectionEquality().equals(other.error, error));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(error));
}

@override
String toString() {
    return 'LoadState<$T>.error(error: $error)';
}


}

/// @nodoc
abstract mixin class $LoadStateErrorCopyWith<T,$Res> implements $LoadStateCopyWith<T, $Res> {
  factory $LoadStateErrorCopyWith(LoadStateError<T> value, $Res Function(LoadStateError<T>) _then) = _$LoadStateErrorCopyWithImpl;
@useResult
$Res call({
 Object error
});




}
/// @nodoc
class _$LoadStateErrorCopyWithImpl<T,$Res>
    implements $LoadStateErrorCopyWith<T, $Res> {
  _$LoadStateErrorCopyWithImpl(this._self, this._then);

  final LoadStateError<T> _self;
  final $Res Function(LoadStateError<T>) _then;

/// Create a copy of LoadState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? error = null,}) {
  return _then(LoadStateError<T>(
null == error ? _self.error : error ,
  ));
}


}

// dart format on
