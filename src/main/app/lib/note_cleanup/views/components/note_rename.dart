import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:spend_spent_spent/utils/l10n.dart';
import 'package:spend_spent_spent/note_cleanup/states/note_rename.dart';
import 'package:spend_spent_spent/note_cleanup/views/components/note_rename_card.dart';
import 'package:spend_spent_spent/utils/views/components/error_listener.dart';
import 'package:spend_spent_spent/utils/views/components/hide_snack_bar_on_exit.dart';

/// Finds a note and edits it on every expense using it.
class NoteRename extends StatelessWidget {
  const NoteRename({super.key});

  void _confirm(BuildContext context, NoteRenameCubit cubit, NoteRenameOutcome? outcome) {
    if (outcome == null) {
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(context.l10n.noteEditUpdatedTo(outcome.result.renamed, outcome.to)),
        action: SnackBarAction(label: context.l10n.noteCleanupUndo, onPressed: () => cubit.undo(outcome)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return HideSnackBarOnExit(
      child: BlocProvider(
        create: (context) => NoteRenameCubit(const NoteRenameState()),
        child: BlocBuilder<NoteRenameCubit, NoteRenameState>(
          builder: (context, state) {
            final cubit = context.read<NoteRenameCubit>();
            final colors = Theme.of(context).colorScheme;
            final textTheme = Theme.of(context).textTheme;

            if (state.loading) {
              return Center(child: LoadingIndicator());
            }

            return ErrorHandler<NoteRenameCubit, NoteRenameState>(
              child: ListView(
                key: const ValueKey('noteRenameList'),
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                children: [
                  Text(
                    context.l10n.noteEditDescription,
                    style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                  ),
                  const Gap(12),
                  TextField(
                    key: const ValueKey('noteRenameSearchField'),
                    onChanged: cubit.search,
                    decoration: InputDecoration(
                      hintText: context.l10n.noteEditSearchHint,
                      prefixIcon: const Icon(Icons.search),
                      border: const OutlineInputBorder(),
                      suffixIcon: state.searching
                          ? const Padding(
                              padding: EdgeInsets.all(14),
                              child: SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                            )
                          : null,
                    ),
                  ),
                  const Gap(12),
                  for (final result in state.results) ...[
                    NoteRenameCard(
                      key: ValueKey(result.note),
                      result: result,
                      categories: state.categories,
                      open: state.openNote == result.note,
                      busy: state.busy,
                      onToggle: () => cubit.toggleOpen(result),
                      onRename: (to, categoryId) async =>
                          _confirm(context, cubit, await cubit.rename(result.note, to, categoryId)),
                    ),
                    const Gap(8),
                  ],
                  if (state.results.isEmpty) ...[
                    const Gap(32),
                    Icon(Icons.search_off, size: 48, color: colors.onSurfaceVariant),
                    const Gap(16),
                    Text(
                      state.query.trim().isEmpty
                          ? context.l10n.noteEditNoNotes
                          : context.l10n.noteEditNoMatch(state.query.trim()),
                      textAlign: TextAlign.center,
                      style: textTheme.titleMedium,
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
