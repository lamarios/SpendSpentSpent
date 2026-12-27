import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:logging/logging.dart';
import 'package:spend_spent_spent/categories/models/category.dart';
import 'package:spend_spent_spent/globals.dart';
import 'package:spend_spent_spent/note_cleanup/models/similar_note_group.dart';
import 'package:spend_spent_spent/note_cleanup/services/note_cleanup_service.dart';
import 'package:spend_spent_spent/utils/models/with_error.dart';

part 'note_cleanup.freezed.dart';

final _log = Logger('NoteCleanupCubit');

/// A row of the list: a group to review, or one the user merged or kept separate, shown until they
/// leave the screen so they can undo it.
sealed class NoteCleanupEntry {
  SimilarNoteGroup get group;

  String get key => group.key;
}

class PendingGroup extends NoteCleanupEntry {
  @override
  final SimilarNoteGroup group;

  PendingGroup(this.group);
}

class MergedGroup extends NoteCleanupEntry {
  @override
  final SimilarNoteGroup group;
  final String to;
  final NoteMergeResult result;

  MergedGroup(this.group, this.to, this.result);

  @override
  String get key => 'merged:${group.key}';
}

class DismissedGroup extends NoteCleanupEntry {
  @override
  final SimilarNoteGroup group;
  final int dismissalId;

  DismissedGroup(this.group, this.dismissalId);

  @override
  String get key => 'dismissed:${group.key}';
}

/// What happened, for the screen to confirm it with a way to undo it.
sealed class NoteCleanupOutcome {}

class MergeOutcome extends NoteCleanupOutcome {
  final List<MergedGroup> merged;

  MergeOutcome(this.merged);

  int get renamed => merged.fold(0, (sum, m) => sum + m.result.renamed);
}

class DismissOutcome extends NoteCleanupOutcome {
  final DismissedGroup dismissed;

  DismissOutcome(this.dismissed);
}

class NoteCleanupCubit extends Cubit<NoteCleanupState> {
  NoteCleanupCubit(super.initialState) {
    load();
  }

  Future<void> load() async {
    try {
      final results = await Future.wait([service.getSimilarNotes(), service.getCategories()]);
      final groups = results[0] as List<SimilarNoteGroup>;
      final categories = results[1] as List<Category>;
      final entries = [for (final g in groups) PendingGroup(g)];
      emit(
        state.copyWith(
          entries: entries,
          categories: {
            for (final c in categories)
              if (c.id != null) c.id!: c,
          },
          openKey: entries.firstOrNull?.key,
          loading: false,
        ),
      );
    } catch (e, s) {
      emit(state.copyWith(error: e, stackTrace: s, loading: false));
      _log.severe("Couldn't get similar notes", e, s);
    }
  }

  void filter(int? categoryId) {
    emit(state.copyWith(categoryFilter: categoryId));
    if (!state.visible.any((e) => e.key == state.openKey)) {
      emit(state.copyWith(openKey: state.visible.whereType<PendingGroup>().firstOrNull?.key));
    }
  }

  void toggleOpen(SimilarNoteGroup group) {
    emit(state.copyWith(openKey: state.openKey == group.key ? null : group.key));
  }

  /// Renames the [from] spellings of the group to [to].
  Future<NoteCleanupOutcome?> merge(SimilarNoteGroup group, List<String> from, String to) async {
    try {
      emit(state.copyWith(busy: {...state.busy, group.key}));
      final result = await service.mergeNotes(categoryId: group.categoryId, from: from, to: to);
      final merged = MergedGroup(group, to, result);
      await _refresh({group.key: merged});
      _openNextAfter(merged.key);
      return MergeOutcome([merged]);
    } catch (e, s) {
      emit(state.copyWith(error: e, stackTrace: s));
      _log.severe("Couldn't merge notes", e, s);
      return null;
    } finally {
      emit(state.copyWith(busy: {...state.busy}..remove(group.key)));
    }
  }

  /// Merges every group shown with its suggestion: the sure spellings into the first one.
  Future<NoteCleanupOutcome?> mergeAllSuggestions() async {
    final groups = state.visible.whereType<PendingGroup>().map((e) => e.group).toList();
    final merged = <String, NoteCleanupEntry>{};
    try {
      emit(state.copyWith(busy: {...state.busy, ...groups.map((g) => g.key)}));
      for (final group in groups) {
        final from = group.variants.where((v) => v.confidence == NoteConfidence.sure).map((v) => v.note).toList();
        final to = group.variants.first.note;
        final result = await service.mergeNotes(categoryId: group.categoryId, from: from, to: to);
        merged[group.key] = MergedGroup(group, to, result);
      }
    } catch (e, s) {
      emit(state.copyWith(error: e, stackTrace: s));
      _log.severe("Couldn't merge every note", e, s);
    } finally {
      // the groups merged before a failure are merged all the same
      if (merged.isNotEmpty) {
        await _refresh(merged);
      }
      emit(state.copyWith(busy: {}, openKey: state.visible.whereType<PendingGroup>().firstOrNull?.key));
    }
    return merged.isEmpty ? null : MergeOutcome(merged.values.cast<MergedGroup>().toList());
  }

  /// The notes of the group aren't the same, stop suggesting it.
  Future<NoteCleanupOutcome?> dismiss(SimilarNoteGroup group) async {
    try {
      emit(state.copyWith(busy: {...state.busy, group.key}));
      final notes = group.variants.map((v) => v.note).toList();
      final id = await service.dismissNotes(categoryId: group.categoryId, notes: notes);
      final dismissed = DismissedGroup(group, id);
      emit(state.copyWith(entries: [for (final e in state.entries) e.key == group.key ? dismissed : e]));
      _openNextAfter(dismissed.key);
      return DismissOutcome(dismissed);
    } catch (e, s) {
      emit(state.copyWith(error: e, stackTrace: s));
      _log.severe("Couldn't dismiss notes", e, s);
      return null;
    } finally {
      emit(state.copyWith(busy: {...state.busy}..remove(group.key)));
    }
  }

  /// Undoes merges or a dismissal, their groups coming back where they were.
  Future<void> undo(NoteCleanupOutcome outcome) async {
    final done = switch (outcome) {
      MergeOutcome(:final merged) => merged,
      DismissOutcome(:final dismissed) => [dismissed],
    };
    await undoEntries(done);
  }

  Future<void> undoEntries(List<NoteCleanupEntry> done) async {
    try {
      emit(state.copyWith(busy: {...state.busy, ...done.map((e) => e.key)}));
      for (final entry in done) {
        switch (entry) {
          case MergedGroup(:final result):
            await service.undoMergeNotes(result.changes);
          case DismissedGroup(:final dismissalId):
            await service.undoDismissNotes(dismissalId);
          case PendingGroup():
            break;
        }
      }
      await _refresh({for (final e in done) e.key: null});
    } catch (e, s) {
      emit(state.copyWith(error: e, stackTrace: s));
      _log.severe("Couldn't undo", e, s);
    } finally {
      emit(state.copyWith(busy: {...state.busy}..removeAll(done.map((e) => e.key))));
    }
  }

  /// Gets the groups again, as a merge or its undo changes them, keeping the rows in place: the
  /// rows of [replace] become their value (gone when null), followed by the groups that weren't
  /// there before, like the spellings left out of a merge.
  Future<void> _refresh(Map<String, NoteCleanupEntry?> replace) async {
    final groups = await service.getSimilarNotes();
    final byKey = {for (final g in groups) g.key: g};
    final known = state.entries.whereType<PendingGroup>().map((e) => e.key).toSet();
    final fresh = groups.where((g) => !known.contains(g.key) || replace.containsKey(g.key)).toList();

    List<PendingGroup> takeFresh(int categoryId) {
      final taken = fresh.where((g) => g.categoryId == categoryId).toList();
      fresh.removeWhere(taken.contains);
      return [for (final g in taken) PendingGroup(g)];
    }

    final entries = <NoteCleanupEntry>[];
    for (final entry in state.entries) {
      if (replace.containsKey(entry.key)) {
        final replacement = replace[entry.key];
        if (replacement != null) {
          entries.add(replacement);
        }
        entries.addAll(takeFresh(entry.group.categoryId));
      } else if (entry is! PendingGroup || byKey.containsKey(entry.key)) {
        entries.add(entry);
      }
    }
    entries.addAll(fresh.map(PendingGroup.new));
    emit(state.copyWith(entries: entries));
  }

  void _openNextAfter(String key) {
    final visible = state.visible;
    final index = visible.indexWhere((e) => e.key == key);
    final next =
        visible.skip(index + 1).whereType<PendingGroup>().firstOrNull ?? visible.whereType<PendingGroup>().firstOrNull;
    emit(state.copyWith(openKey: next?.key));
  }
}

@freezed
sealed class NoteCleanupState with _$NoteCleanupState implements WithError {
  const NoteCleanupState._();

  @Implements<WithError>()
  const factory NoteCleanupState({
    @Default([]) List<NoteCleanupEntry> entries,
    @Default({}) Map<int, Category> categories,
    int? categoryFilter,
    String? openKey,
    @Default({}) Set<String> busy,
    @Default(true) bool loading,
    dynamic error,
    StackTrace? stackTrace,
  }) = _NoteCleanupState;

  /// The rows of the category picked, every row when none is.
  List<NoteCleanupEntry> get visible =>
      categoryFilter == null ? entries : entries.where((e) => e.group.categoryId == categoryFilter).toList();

  int get pendingCount => entries.whereType<PendingGroup>().length;

  int get spellingCount => entries.whereType<PendingGroup>().fold(0, (sum, e) => sum + e.group.variants.length);

  /// The categories with something to review or undo, in the order of the list.
  List<int> get filterCategories => entries.map((e) => e.group.categoryId).toSet().toList();
}
