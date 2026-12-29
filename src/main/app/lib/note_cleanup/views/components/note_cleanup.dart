import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:spend_spent_spent/note_cleanup/states/note_cleanup.dart';
import 'package:spend_spent_spent/note_cleanup/views/components/note_group_card.dart';
import 'package:spend_spent_spent/utils/views/components/error_listener.dart';
import 'package:spend_spent_spent/utils/views/components/hide_snack_bar_on_exit.dart';
import 'package:spend_spent_spent/utils/l10n.dart';

/// Lists the notes written differently that likely mean the same thing, to merge them.
class NoteCleanup extends StatelessWidget {
  const NoteCleanup({super.key});

  /// Confirms what was done, with a way to undo it.
  void _confirm(BuildContext context, NoteCleanupCubit cubit, NoteCleanupOutcome? outcome) {
    if (outcome == null) {
      return;
    }
    final text = switch (outcome) {
      MergeOutcome(merged: [final m]) => context.l10n.noteCleanupUpdatedTo(m.result.renamed, m.to),
      MergeOutcome(:final merged, :final renamed) => context.l10n.noteCleanupUpdatedInGroups(renamed, merged.length),
      DismissOutcome() => context.l10n.noteCleanupKeptSeparateSnack,
    };
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(text),
        action: SnackBarAction(label: context.l10n.noteCleanupUndo, onPressed: () => cubit.undo(outcome)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return HideSnackBarOnExit(
      child: BlocProvider(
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
                  key: const ValueKey('noteCleanupList'),
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                  children: [
                    if (state.pendingCount > 0)
                      Text(
                        context.l10n.noteCleanupSummary(state.pendingCount, state.spellingCount),
                        style: textTheme.titleSmall,
                      ),
                    const Gap(4),
                    Text(
                      context.l10n.noteCleanupDescription,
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
                              label: Text(context.l10n.noteCleanupFilterAll),
                              selected: state.categoryFilter == null,
                              showCheckmark: false,
                              onSelected: (_) => cubit.filter(null),
                            ),
                            for (final id in filters)
                              FilterChip(
                                tooltip: context.l10n.noteCleanupFilterCategoryTooltip,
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
                              context.l10n.noteCleanupSuggestionCount(pendingVisible),
                              style: textTheme.titleSmall?.copyWith(color: colors.onSurfaceVariant),
                            ),
                          ),
                          FilledButton.tonalIcon(
                            onPressed: state.busy.isNotEmpty
                                ? null
                                : () async => _confirm(context, cubit, await cubit.mergeAllSuggestions()),
                            icon: const Icon(Icons.done_all, size: 18),
                            label: Text(context.l10n.noteCleanupAcceptAll),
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
                      Text(
                        context.l10n.noteCleanupTidyTitle,
                        textAlign: TextAlign.center,
                        style: textTheme.titleMedium,
                      ),
                      const Gap(4),
                      Text(
                        context.l10n.noteCleanupTidyDescription,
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
        title: context.l10n.noteCleanupMergedInto(to),
        subtitle: context.l10n.noteCleanupExpensesUpdated(result.renamed),
        busy: busy,
        onUndo: () => _undoRow(context, cubit, entry),
      ),
      DismissedGroup(:final group) => DoneGroupRow(
        key: ValueKey(entry.key),
        category: category,
        title: context.l10n.noteCleanupKeptSeparate(group.variants.map((v) => v.note).join(', ')),
        subtitle: context.l10n.noteCleanupWontBeSuggested,
        busy: busy,
        onUndo: () => _undoRow(context, cubit, entry),
      ),
    };
  }
}
