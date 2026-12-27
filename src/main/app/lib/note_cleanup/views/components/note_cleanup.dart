import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:material_loading_indicator/loading_indicator.dart';
import 'package:spend_spent_spent/note_cleanup/states/note_cleanup.dart';
import 'package:spend_spent_spent/note_cleanup/views/components/note_group_card.dart';
import 'package:spend_spent_spent/utils/views/components/error_listener.dart';

String _plural(int count, String one, String many) => '$count ${count == 1 ? one : many}';

/// Lists the notes written differently that likely mean the same thing, to merge them.
class NoteCleanup extends StatelessWidget {
  const NoteCleanup({super.key});

  /// Confirms what was done, with a way to undo it.
  void _confirm(BuildContext context, NoteCleanupCubit cubit, NoteCleanupOutcome? outcome) {
    if (outcome == null) {
      return;
    }
    final text = switch (outcome) {
      MergeOutcome(merged: [final m]) => '${_plural(m.result.renamed, 'expense', 'expenses')} renamed to “${m.to}”',
      MergeOutcome(:final merged, :final renamed) =>
        '${_plural(renamed, 'expense', 'expenses')} renamed in ${_plural(merged.length, 'group', 'groups')}',
      DismissOutcome() => "Kept separate. It won't be suggested again.",
    };
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(text),
        action: SnackBarAction(label: 'Undo', onPressed: () => cubit.undo(outcome)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => NoteCleanupCubit(const NoteCleanupState()),
      child: BlocBuilder<NoteCleanupCubit, NoteCleanupState>(
        builder: (context, state) {
          final cubit = context.read<NoteCleanupCubit>();
          final colors = Theme.of(context).colorScheme;
          final textTheme = Theme.of(context).textTheme;

          if (state.loading) {
            return Center(child: LoadingIndicator());
          }

          final visible = state.visible;
          final pendingVisible = visible.whereType<PendingGroup>().length;
          final filters = state.filterCategories;

          return ErrorHandler<NoteCleanupCubit, NoteCleanupState>(
            child: RefreshIndicator(
              onRefresh: cubit.load,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                children: [
                  if (state.pendingCount > 0)
                    Text(
                      '${_plural(state.pendingCount, 'group', 'groups')} of similar notes · '
                      '${_plural(state.spellingCount, 'spelling', 'spellings')}',
                      style: textTheme.titleSmall,
                    ),
                  const Gap(4),
                  Text(
                    "These notes look like the same thing written differently. Pick the spelling to keep and "
                    "we'll rename the rest. Only your own expenses are renamed.",
                    style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                  ),
                  const Gap(12),
                  if (filters.length > 1) ...[
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        spacing: 8,
                        children: [
                          FilterChip(
                            label: const Text('All'),
                            selected: state.categoryFilter == null,
                            showCheckmark: false,
                            onSelected: (_) => cubit.filter(null),
                          ),
                          for (final id in filters)
                            FilterChip(
                              tooltip: 'Only this category',
                              avatar: CategoryBadge(category: state.categories[id], radius: 10),
                              label: Text(
                                '${state.entries.where((e) => e is PendingGroup && e.group.categoryId == id).length}',
                              ),
                              selected: state.categoryFilter == id,
                              showCheckmark: false,
                              onSelected: (_) => cubit.filter(state.categoryFilter == id ? null : id),
                            ),
                        ],
                      ),
                    ),
                    const Gap(12),
                  ],
                  if (pendingVisible > 0) ...[
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            _plural(pendingVisible, 'suggestion', 'suggestions'),
                            style: textTheme.titleSmall?.copyWith(color: colors.onSurfaceVariant),
                          ),
                        ),
                        FilledButton.tonalIcon(
                          onPressed: state.busy.isNotEmpty
                              ? null
                              : () async => _confirm(context, cubit, await cubit.mergeAllSuggestions()),
                          icon: const Icon(Icons.done_all, size: 18),
                          label: const Text('Accept all suggestions'),
                        ),
                      ],
                    ),
                    const Gap(12),
                  ],
                  for (final entry in visible) ...[_entry(context, cubit, state, entry), const Gap(12)],
                  if (pendingVisible == 0) ...[
                    const Gap(32),
                    Icon(Icons.check_circle_outline, size: 48, color: colors.primary),
                    const Gap(16),
                    Text('Your notes are tidy', textAlign: TextAlign.center, style: textTheme.titleMedium),
                    const Gap(4),
                    Text(
                      "Nothing else looks alike. We'll check again as you add expenses.",
                      textAlign: TextAlign.center,
                      style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// Undoes a row; the snackbar offering to undo it would now undo nothing.
  void _undoRow(BuildContext context, NoteCleanupCubit cubit, NoteCleanupEntry entry) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    cubit.undoEntries([entry]);
  }

  Widget _entry(BuildContext context, NoteCleanupCubit cubit, NoteCleanupState state, NoteCleanupEntry entry) {
    final category = state.categories[entry.group.categoryId];
    final busy = state.busy.contains(entry.key);
    return switch (entry) {
      PendingGroup(:final group) => NoteGroupCard(
        key: ValueKey(entry.key),
        group: group,
        category: category,
        open: state.openKey == entry.key,
        busy: busy,
        onToggle: () => cubit.toggleOpen(group),
        onDismiss: () async => _confirm(context, cubit, await cubit.dismiss(group)),
        onMerge: (from, to) async => _confirm(context, cubit, await cubit.merge(group, from, to)),
      ),
      MergedGroup(:final to, :final result) => DoneGroupRow(
        key: ValueKey(entry.key),
        category: category,
        title: 'Merged into “$to”',
        subtitle: '${_plural(result.renamed, 'expense', 'expenses')} renamed',
        busy: busy,
        onUndo: () => _undoRow(context, cubit, entry),
      ),
      DismissedGroup(:final group) => DoneGroupRow(
        key: ValueKey(entry.key),
        category: category,
        title: 'Kept separate: ${group.variants.map((v) => v.note).join(', ')}',
        subtitle: "Won't be suggested again",
        busy: busy,
        onUndo: () => _undoRow(context, cubit, entry),
      ),
    };
  }
}
