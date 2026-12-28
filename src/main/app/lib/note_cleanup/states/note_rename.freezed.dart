// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'note_rename.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$NoteRenameState {

 String get query; List<NoteSearchResult> get results; Map<int, Category> get categories; String? get openNote; bool get busy; bool get searching; bool get loading; dynamic get error; StackTrace? get stackTrace;
/// Create a copy of NoteRenameState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NoteRenameStateCopyWith<NoteRenameState> get copyWith => _$NoteRenameStateCopyWithImpl<NoteRenameState>(this as NoteRenameState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as NoteRenameState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NoteRenameState&&(identical(other.query, _this.query) || other.query == _this.query)&&const DeepCollectionEquality().equals(other.results, _this.results)&&const DeepCollectionEquality().equals(other.categories, _this.categories)&&(identical(other.openNote, _this.openNote) || other.openNote == _this.openNote)&&(identical(other.busy, _this.busy) || other.busy == _this.busy)&&(identical(other.searching, _this.searching) || other.searching == _this.searching)&&(identical(other.loading, _this.loading) || other.loading == _this.loading)&&const DeepCollectionEquality().equals(other.error, _this.error)&&(identical(other.stackTrace, _this.stackTrace) || other.stackTrace == _this.stackTrace));
}


@override
int get hashCode {
  final _this = this as NoteRenameState;
  return Object.hash(runtimeType,_this.query,const DeepCollectionEquality().hash(_this.results),const DeepCollectionEquality().hash(_this.categories),_this.openNote,_this.busy,_this.searching,_this.loading,const DeepCollectionEquality().hash(_this.error),_this.stackTrace);
}

@override
String toString() {
  final _this = this as NoteRenameState;
  return 'NoteRenameState(query: ${_this.query}, results: ${_this.results}, categories: ${_this.categories}, openNote: ${_this.openNote}, busy: ${_this.busy}, searching: ${_this.searching}, loading: ${_this.loading}, error: ${_this.error}, stackTrace: ${_this.stackTrace})';
}


}

/// @nodoc
abstract mixin class $NoteRenameStateCopyWith<$Res>  {
  factory $NoteRenameStateCopyWith(NoteRenameState value, $Res Function(NoteRenameState) _then) = _$NoteRenameStateCopyWithImpl;
@useResult
$Res call({
 String query, List<NoteSearchResult> results, Map<int, Category> categories, String? openNote, bool busy, bool searching, bool loading, dynamic error, StackTrace? stackTrace
});




}
/// @nodoc
class _$NoteRenameStateCopyWithImpl<$Res>
    implements $NoteRenameStateCopyWith<$Res> {
  _$NoteRenameStateCopyWithImpl(this._self, this._then);

  final NoteRenameState _self;
  final $Res Function(NoteRenameState) _then;

/// Create a copy of NoteRenameState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? query = null,Object? results = null,Object? categories = null,Object? openNote = freezed,Object? busy = null,Object? searching = null,Object? loading = null,Object? error = freezed,Object? stackTrace = freezed,}) {
  return _then(NoteRenameState(
query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,results: null == results ? _self.results : results // ignore: cast_nullable_to_non_nullable
as List<NoteSearchResult>,categories: null == categories ? _self.categories : categories // ignore: cast_nullable_to_non_nullable
as Map<int, Category>,openNote: freezed == openNote ? _self.openNote : openNote // ignore: cast_nullable_to_non_nullable
as String?,busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as bool,searching: null == searching ? _self.searching : searching // ignore: cast_nullable_to_non_nullable
as bool,loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as dynamic,stackTrace: freezed == stackTrace ? _self.stackTrace : stackTrace // ignore: cast_nullable_to_non_nullable
as StackTrace?,
  ));
}

}


/// Adds pattern-matching-related methods to [NoteRenameState].
extension NoteRenameStatePatterns on NoteRenameState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NoteRenameState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NoteRenameState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NoteRenameState value)  $default,){
final _that = this;
switch (_that) {
case _NoteRenameState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NoteRenameState value)?  $default,){
final _that = this;
switch (_that) {
case _NoteRenameState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String query,  List<NoteSearchResult> results,  Map<int, Category> categories,  String? openNote,  bool busy,  bool searching,  bool loading,  dynamic error,  StackTrace? stackTrace)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NoteRenameState() when $default != null:
return $default(_that.query,_that.results,_that.categories,_that.openNote,_that.busy,_that.searching,_that.loading,_that.error,_that.stackTrace);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String query,  List<NoteSearchResult> results,  Map<int, Category> categories,  String? openNote,  bool busy,  bool searching,  bool loading,  dynamic error,  StackTrace? stackTrace)  $default,) {final _that = this;
switch (_that) {
case _NoteRenameState():
return $default(_that.query,_that.results,_that.categories,_that.openNote,_that.busy,_that.searching,_that.loading,_that.error,_that.stackTrace);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String query,  List<NoteSearchResult> results,  Map<int, Category> categories,  String? openNote,  bool busy,  bool searching,  bool loading,  dynamic error,  StackTrace? stackTrace)?  $default,) {final _that = this;
switch (_that) {
case _NoteRenameState() when $default != null:
return $default(_that.query,_that.results,_that.categories,_that.openNote,_that.busy,_that.searching,_that.loading,_that.error,_that.stackTrace);case _:
  return null;

}
}

}

/// @nodoc


class _NoteRenameState extends NoteRenameState implements WithError {
  const _NoteRenameState({this.query = '',  List<NoteSearchResult> results = const [],  Map<int, Category> categories = const {}, this.openNote, this.busy = false, this.searching = false, this.loading = true, this.error, this.stackTrace}): _results = results,_categories = categories,super._();
  

@override@JsonKey() final  String query;
 final  List<NoteSearchResult> _results;
@override@JsonKey() List<NoteSearchResult> get results {
  if (_results is EqualUnmodifiableListView) return _results;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_results);
}

 final  Map<int, Category> _categories;
@override@JsonKey() Map<int, Category> get categories {
  if (_categories is EqualUnmodifiableMapView) return _categories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_categories);
}

@override final  String? openNote;
@override@JsonKey() final  bool busy;
@override@JsonKey() final  bool searching;
@override@JsonKey() final  bool loading;
@override final  dynamic error;
@override final  StackTrace? stackTrace;

/// Create a copy of NoteRenameState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NoteRenameStateCopyWith<_NoteRenameState> get copyWith => __$NoteRenameStateCopyWithImpl<_NoteRenameState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NoteRenameState&&(identical(other.query, query) || other.query == query)&&const DeepCollectionEquality().equals(other.results, _results)&&const DeepCollectionEquality().equals(other.categories, _categories)&&(identical(other.openNote, openNote) || other.openNote == openNote)&&(identical(other.busy, busy) || other.busy == busy)&&(identical(other.searching, searching) || other.searching == searching)&&(identical(other.loading, loading) || other.loading == loading)&&const DeepCollectionEquality().equals(other.error, error)&&(identical(other.stackTrace, stackTrace) || other.stackTrace == stackTrace));
}


@override
int get hashCode {
    return Object.hash(runtimeType,query,const DeepCollectionEquality().hash(_results),const DeepCollectionEquality().hash(_categories),openNote,busy,searching,loading,const DeepCollectionEquality().hash(error),stackTrace);
}

@override
String toString() {
    return 'NoteRenameState(query: $query, results: $results, categories: $categories, openNote: $openNote, busy: $busy, searching: $searching, loading: $loading, error: $error, stackTrace: $stackTrace)';
}


}

/// @nodoc
abstract mixin class _$NoteRenameStateCopyWith<$Res> implements $NoteRenameStateCopyWith<$Res> {
  factory _$NoteRenameStateCopyWith(_NoteRenameState value, $Res Function(_NoteRenameState) _then) = __$NoteRenameStateCopyWithImpl;
@override @useResult
$Res call({
 String query, List<NoteSearchResult> results, Map<int, Category> categories, String? openNote, bool busy, bool searching, bool loading, dynamic error, StackTrace? stackTrace
});




}
/// @nodoc
class __$NoteRenameStateCopyWithImpl<$Res>
    implements _$NoteRenameStateCopyWith<$Res> {
  __$NoteRenameStateCopyWithImpl(this._self, this._then);

  final _NoteRenameState _self;
  final $Res Function(_NoteRenameState) _then;

/// Create a copy of NoteRenameState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? query = null,Object? results = null,Object? categories = null,Object? openNote = freezed,Object? busy = null,Object? searching = null,Object? loading = null,Object? error = freezed,Object? stackTrace = freezed,}) {
  return _then(_NoteRenameState(
query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,results: null == results ? _self._results : results // ignore: cast_nullable_to_non_nullable
as List<NoteSearchResult>,categories: null == categories ? _self._categories : categories // ignore: cast_nullable_to_non_nullable
as Map<int, Category>,openNote: freezed == openNote ? _self.openNote : openNote // ignore: cast_nullable_to_non_nullable
as String?,busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as bool,searching: null == searching ? _self.searching : searching // ignore: cast_nullable_to_non_nullable
as bool,loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as dynamic,stackTrace: freezed == stackTrace ? _self.stackTrace : stackTrace // ignore: cast_nullable_to_non_nullable
as StackTrace?,
  ));
}


}

// dart format on
