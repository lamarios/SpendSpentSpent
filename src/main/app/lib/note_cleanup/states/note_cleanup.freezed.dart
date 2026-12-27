// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'note_cleanup.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$NoteCleanupState {

 List<NoteCleanupEntry> get entries; Map<int, Category> get categories; int? get categoryFilter; String? get openKey; Set<String> get busy; bool get loading; dynamic get error; StackTrace? get stackTrace;
/// Create a copy of NoteCleanupState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NoteCleanupStateCopyWith<NoteCleanupState> get copyWith => _$NoteCleanupStateCopyWithImpl<NoteCleanupState>(this as NoteCleanupState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as NoteCleanupState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NoteCleanupState&&const DeepCollectionEquality().equals(other.entries, _this.entries)&&const DeepCollectionEquality().equals(other.categories, _this.categories)&&(identical(other.categoryFilter, _this.categoryFilter) || other.categoryFilter == _this.categoryFilter)&&(identical(other.openKey, _this.openKey) || other.openKey == _this.openKey)&&const DeepCollectionEquality().equals(other.busy, _this.busy)&&(identical(other.loading, _this.loading) || other.loading == _this.loading)&&const DeepCollectionEquality().equals(other.error, _this.error)&&(identical(other.stackTrace, _this.stackTrace) || other.stackTrace == _this.stackTrace));
}


@override
int get hashCode {
  final _this = this as NoteCleanupState;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.entries),const DeepCollectionEquality().hash(_this.categories),_this.categoryFilter,_this.openKey,const DeepCollectionEquality().hash(_this.busy),_this.loading,const DeepCollectionEquality().hash(_this.error),_this.stackTrace);
}

@override
String toString() {
  final _this = this as NoteCleanupState;
  return 'NoteCleanupState(entries: ${_this.entries}, categories: ${_this.categories}, categoryFilter: ${_this.categoryFilter}, openKey: ${_this.openKey}, busy: ${_this.busy}, loading: ${_this.loading}, error: ${_this.error}, stackTrace: ${_this.stackTrace})';
}


}

/// @nodoc
abstract mixin class $NoteCleanupStateCopyWith<$Res>  {
  factory $NoteCleanupStateCopyWith(NoteCleanupState value, $Res Function(NoteCleanupState) _then) = _$NoteCleanupStateCopyWithImpl;
@useResult
$Res call({
 List<NoteCleanupEntry> entries, Map<int, Category> categories, int? categoryFilter, String? openKey, Set<String> busy, bool loading, dynamic error, StackTrace? stackTrace
});




}
/// @nodoc
class _$NoteCleanupStateCopyWithImpl<$Res>
    implements $NoteCleanupStateCopyWith<$Res> {
  _$NoteCleanupStateCopyWithImpl(this._self, this._then);

  final NoteCleanupState _self;
  final $Res Function(NoteCleanupState) _then;

/// Create a copy of NoteCleanupState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? entries = null,Object? categories = null,Object? categoryFilter = freezed,Object? openKey = freezed,Object? busy = null,Object? loading = null,Object? error = freezed,Object? stackTrace = freezed,}) {
  return _then(NoteCleanupState(
entries: null == entries ? _self.entries : entries // ignore: cast_nullable_to_non_nullable
as List<NoteCleanupEntry>,categories: null == categories ? _self.categories : categories // ignore: cast_nullable_to_non_nullable
as Map<int, Category>,categoryFilter: freezed == categoryFilter ? _self.categoryFilter : categoryFilter // ignore: cast_nullable_to_non_nullable
as int?,openKey: freezed == openKey ? _self.openKey : openKey // ignore: cast_nullable_to_non_nullable
as String?,busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as Set<String>,loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as dynamic,stackTrace: freezed == stackTrace ? _self.stackTrace : stackTrace // ignore: cast_nullable_to_non_nullable
as StackTrace?,
  ));
}

}


/// Adds pattern-matching-related methods to [NoteCleanupState].
extension NoteCleanupStatePatterns on NoteCleanupState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NoteCleanupState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NoteCleanupState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NoteCleanupState value)  $default,){
final _that = this;
switch (_that) {
case _NoteCleanupState():
return $default(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NoteCleanupState value)?  $default,){
final _that = this;
switch (_that) {
case _NoteCleanupState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<NoteCleanupEntry> entries,  Map<int, Category> categories,  int? categoryFilter,  String? openKey,  Set<String> busy,  bool loading,  dynamic error,  StackTrace? stackTrace)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NoteCleanupState() when $default != null:
return $default(_that.entries,_that.categories,_that.categoryFilter,_that.openKey,_that.busy,_that.loading,_that.error,_that.stackTrace);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<NoteCleanupEntry> entries,  Map<int, Category> categories,  int? categoryFilter,  String? openKey,  Set<String> busy,  bool loading,  dynamic error,  StackTrace? stackTrace)  $default,) {final _that = this;
switch (_that) {
case _NoteCleanupState():
return $default(_that.entries,_that.categories,_that.categoryFilter,_that.openKey,_that.busy,_that.loading,_that.error,_that.stackTrace);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<NoteCleanupEntry> entries,  Map<int, Category> categories,  int? categoryFilter,  String? openKey,  Set<String> busy,  bool loading,  dynamic error,  StackTrace? stackTrace)?  $default,) {final _that = this;
switch (_that) {
case _NoteCleanupState() when $default != null:
return $default(_that.entries,_that.categories,_that.categoryFilter,_that.openKey,_that.busy,_that.loading,_that.error,_that.stackTrace);case _:
  return null;

}
}

}

/// @nodoc


class _NoteCleanupState extends NoteCleanupState implements WithError {
  const _NoteCleanupState({ List<NoteCleanupEntry> entries = const [],  Map<int, Category> categories = const {}, this.categoryFilter, this.openKey,  Set<String> busy = const {}, this.loading = true, this.error, this.stackTrace}): _entries = entries,_categories = categories,_busy = busy,super._();
  

 final  List<NoteCleanupEntry> _entries;
@override@JsonKey() List<NoteCleanupEntry> get entries {
  if (_entries is EqualUnmodifiableListView) return _entries;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_entries);
}

 final  Map<int, Category> _categories;
@override@JsonKey() Map<int, Category> get categories {
  if (_categories is EqualUnmodifiableMapView) return _categories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_categories);
}

@override final  int? categoryFilter;
@override final  String? openKey;
 final  Set<String> _busy;
@override@JsonKey() Set<String> get busy {
  if (_busy is EqualUnmodifiableSetView) return _busy;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_busy);
}

@override@JsonKey() final  bool loading;
@override final  dynamic error;
@override final  StackTrace? stackTrace;

/// Create a copy of NoteCleanupState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NoteCleanupStateCopyWith<_NoteCleanupState> get copyWith => __$NoteCleanupStateCopyWithImpl<_NoteCleanupState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NoteCleanupState&&const DeepCollectionEquality().equals(other.entries, _entries)&&const DeepCollectionEquality().equals(other.categories, _categories)&&(identical(other.categoryFilter, categoryFilter) || other.categoryFilter == categoryFilter)&&(identical(other.openKey, openKey) || other.openKey == openKey)&&const DeepCollectionEquality().equals(other.busy, _busy)&&(identical(other.loading, loading) || other.loading == loading)&&const DeepCollectionEquality().equals(other.error, error)&&(identical(other.stackTrace, stackTrace) || other.stackTrace == stackTrace));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_entries),const DeepCollectionEquality().hash(_categories),categoryFilter,openKey,const DeepCollectionEquality().hash(_busy),loading,const DeepCollectionEquality().hash(error),stackTrace);
}

@override
String toString() {
    return 'NoteCleanupState(entries: $entries, categories: $categories, categoryFilter: $categoryFilter, openKey: $openKey, busy: $busy, loading: $loading, error: $error, stackTrace: $stackTrace)';
}


}

/// @nodoc
abstract mixin class _$NoteCleanupStateCopyWith<$Res> implements $NoteCleanupStateCopyWith<$Res> {
  factory _$NoteCleanupStateCopyWith(_NoteCleanupState value, $Res Function(_NoteCleanupState) _then) = __$NoteCleanupStateCopyWithImpl;
@override @useResult
$Res call({
 List<NoteCleanupEntry> entries, Map<int, Category> categories, int? categoryFilter, String? openKey, Set<String> busy, bool loading, dynamic error, StackTrace? stackTrace
});




}
/// @nodoc
class __$NoteCleanupStateCopyWithImpl<$Res>
    implements _$NoteCleanupStateCopyWith<$Res> {
  __$NoteCleanupStateCopyWithImpl(this._self, this._then);

  final _NoteCleanupState _self;
  final $Res Function(_NoteCleanupState) _then;

/// Create a copy of NoteCleanupState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? entries = null,Object? categories = null,Object? categoryFilter = freezed,Object? openKey = freezed,Object? busy = null,Object? loading = null,Object? error = freezed,Object? stackTrace = freezed,}) {
  return _then(_NoteCleanupState(
entries: null == entries ? _self._entries : entries // ignore: cast_nullable_to_non_nullable
as List<NoteCleanupEntry>,categories: null == categories ? _self._categories : categories // ignore: cast_nullable_to_non_nullable
as Map<int, Category>,categoryFilter: freezed == categoryFilter ? _self.categoryFilter : categoryFilter // ignore: cast_nullable_to_non_nullable
as int?,openKey: freezed == openKey ? _self.openKey : openKey // ignore: cast_nullable_to_non_nullable
as String?,busy: null == busy ? _self._busy : busy // ignore: cast_nullable_to_non_nullable
as Set<String>,loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as dynamic,stackTrace: freezed == stackTrace ? _self.stackTrace : stackTrace // ignore: cast_nullable_to_non_nullable
as StackTrace?,
  ));
}


}

// dart format on
