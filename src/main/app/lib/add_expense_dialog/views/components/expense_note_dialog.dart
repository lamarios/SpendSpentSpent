import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:spend_spent_spent/add_expense_dialog/state/expense_note_dialog.dart';
import 'package:spend_spent_spent/add_expense_dialog/views/components/note_suggestion_pill.dart';
import 'package:spend_spent_spent/utils/l10n.dart';

class ExpenseNoteDialog extends StatelessWidget {
  final Function(String note) onChanged;
  final String initialNote;

  const ExpenseNoteDialog({super.key, required this.onChanged, required this.initialNote});

  static Future<String?> show(BuildContext context, String startingNote) async {
    String note = startingNote;
    return showDialog<String>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(context.l10n.addExpenseNoteTitle),
          content: ExpenseNoteDialog(
            initialNote: note,
            onChanged: (newNote) => setState(() {
              note = newNote;
            }),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(context.l10n.cancel)),
            TextButton(
              key: const ValueKey('expenseNoteOk'),
              onPressed: () => Navigator.of(context).pop(note),
              child: Text(context.l10n.addExpenseNoteOk),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ExpenseNoteDialogCubit(ExpenseNoteDialogState(note: initialNote)),
      child: BlocConsumer<ExpenseNoteDialogCubit, ExpenseNoteDialogState>(
        listenWhen: (previous, current) => previous.note != current.note,
        listener: (context, state) => onChanged(state.note),
        builder: (context, state) {
          final cubit = context.read<ExpenseNoteDialogCubit>();
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(key: const ValueKey('expenseNoteField'), controller: cubit.controller),
                  ),
                  IconButton(
                    onPressed: () => cubit.controller.clear(),
                    icon: Icon(Icons.clear, size: 20),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
              Gap(10),
              SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                scrollDirection: Axis.horizontal,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ...state.suggestions.map(
                      (e) =>
                          NoteSuggestionPill(current: e == state.note, text: e, tapSuggestion: cubit.selectSuggestion),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
