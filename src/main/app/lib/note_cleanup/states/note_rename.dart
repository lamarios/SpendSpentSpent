import 'package:easy_debounce/easy_debounce.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:logging/logging.dart';
import 'package:spend_spent_spent/categories/models/category.dart';
import 'package:spend_spent_spent/globals.dart';
import 'package:spend_spent_spent/note_cleanup/models/note_search_result.dart';
import 'package:spend_spent_spent/note_cleanup/models/similar_note_group.dart';
import 'package:spend_spent_spent/note_cleanup/services/note_cleanup_service.dart';
import 'package:spend_spent_spent/utils/models/with_error.dart';

part 'note_rename.freezed.dart';

final _log = Logger('NoteRenameCubit');

const _debounceTag = 'note-rename-search';

/// A rename the user did, to confirm it with a way to undo it.
class NoteRenameOutcome {
  final String from;
  final String to;
  final NoteMergeResult result;

  const NoteRenameOutcome(this.from, this.to, this.result);
}

/// Finds a note among the user's expenses and renames it on every expense using it.
class NoteRenameCubit extends Cubit<NoteRenameState> {
  NoteRenameCubit(super.initialState) {
    load();
  }

  Future<void> load() async {
    try {
      final results = await Future.wait([service.searchNotes(state.query), service.getCategories()]);
      final categories = results[1] as List<Category>;
      emit(
        state.copyWith(
          results: results[0] as List<NoteSearchResult>,
          categories: {
            for (final c in categories)
              if (c.id != null) c.id!: c,
          },
          loading: false,
        ),
      );
    } catch (e, s) {
      emit(state.copyWith(error: e, stackTrace: s, loading: false));
      _log.severe("Couldn't get notes", e, s);
    }
  }

  /// Looks for the notes containing [query], once the user stops typing.
  void search(String query) {
    emit(state.copyWith(query: query));
    EasyDebounce.debounce(_debounceTag, const Duration(milliseconds: 300), _search);
  }

  Future<void> _search() async {
    final query = state.query;
    try {
      emit(state.copyWith(searching: true));
      final results = await service.searchNotes(query);
      if (isClosed || query != state.query) {
        return;
      }
      emit(
        state.copyWith(
          results: results,
          // keep the note being renamed open while it's still found
          openNote: results.any((r) => r.note == state.openNote) ? state.openNote : null,
        ),
      );
    } catch (e, s) {
      if (!isClosed) emit(state.copyWith(error: e, stackTrace: s));
      _log.severe("Couldn't search notes", e, s);
    } finally {
      if (!isClosed) emit(state.copyWith(searching: false));
    }
  }

  void toggleOpen(NoteSearchResult result) {
    emit(state.copyWith(openNote: state.openNote == result.note ? null : result.note));
  }

  /// Renames [from] to [to] on the expenses of the category, or of every category when null.
  Future<NoteRenameOutcome?> rename(String from, String to, int? categoryId) async {
    try {
      emit(state.copyWith(busy: true));
      final result = await service.renameNote(from: from, to: to, categoryId: categoryId);
      emit(state.copyWith(openNote: null));
      await _refresh();
      return NoteRenameOutcome(from, to, result);
    } catch (e, s) {
      emit(state.copyWith(error: e, stackTrace: s));
      _log.severe("Couldn't rename note", e, s);
      return null;
    } finally {
      emit(state.copyWith(busy: false));
    }
  }

  Future<void> undo(NoteRenameOutcome outcome) async {
    try {
      emit(state.copyWith(busy: true));
      await service.undoMergeNotes(outcome.result.changes);
      await _refresh();
    } catch (e, s) {
      emit(state.copyWith(error: e, stackTrace: s));
      _log.severe("Couldn't undo rename", e, s);
    } finally {
      emit(state.copyWith(busy: false));
    }
  }

  Future<void> _refresh() async {
    final results = await service.searchNotes(state.query);
    emit(state.copyWith(results: results));
  }

  @override
  Future<void> close() {
    EasyDebounce.cancel(_debounceTag);
    return super.close();
  }
}

@freezed
sealed class NoteRenameState with _$NoteRenameState implements WithError {
  const NoteRenameState._();

  @Implements<WithError>()
  const factory NoteRenameState({
    @Default('') String query,
    @Default([]) List<NoteSearchResult> results,
    @Default({}) Map<int, Category> categories,
    String? openNote,
    @Default(false) bool busy,
    @Default(false) bool searching,
    @Default(true) bool loading,
    dynamic error,
    StackTrace? stackTrace,
  }) = _NoteRenameState;
}
