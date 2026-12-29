import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spend_spent_spent/globals.dart';
import 'package:spend_spent_spent/recurring_expenses/state/add_recurring_expense.dart';
import 'package:spend_spent_spent/utils/l10n.dart';

Map<int, String> recurringTypes(AppLocalizations l10n) => {
  0: l10n.recurringDaily,
  1: l10n.recurringWeekly,
  2: l10n.recurringMonthly,
  3: l10n.recurringYearly,
};

Map<int, String> weeklyParams(AppLocalizations l10n) => {
  2: l10n.recurringMonday,
  3: l10n.recurringTuesday,
  4: l10n.recurringWednesday,
  5: l10n.recurringThursday,
  6: l10n.recurringFriday,
  7: l10n.recurringSaturday,
  1: l10n.recurringSunday,
};
const Map<int, String> MONTHLY_PARAMS = {
  1: '1',
  2: '2',
  3: '3',
  4: '4',
  5: '5',
  6: '6',
  7: '7',
  8: '8',
  9: '9',
  10: '10',
  11: '11',
  12: '12',
  13: '13',
  14: '14',
  15: '15',
  16: '16',
  17: '17',
  18: '18',
  19: '19',
  20: '20',
  21: '21',
  22: '22',
  23: '23',
  24: '24',
  25: '25',
  26: '26',
  27: '27',
  28: '28',
};
Map<int, String> yearlyParams(AppLocalizations l10n) => {
  0: l10n.commonMonthJanuary,
  1: l10n.commonMonthFebruary,
  2: l10n.commonMonthMarch,
  3: l10n.commonMonthApril,
  4: l10n.commonMonthMay,
  5: l10n.commonMonthJune,
  6: l10n.commonMonthJuly,
  7: l10n.commonMonthAugust,
  8: l10n.commonMonthSeptember,
  9: l10n.commonMonthOctober,
  10: l10n.commonMonthNovember,
  11: l10n.commonMonthDecember,
};

class Step2 extends StatelessWidget {
  final int? type, typeParam;
  final DateTime? firstOccurrence;

  /// When editing, the next occurrence must be after the last one.
  final DateTime? lastOccurrence;
  final Function setType, setTypeParam;
  final void Function(DateTime) setFirstOccurrence;
  final bool editing, scheduleEditable;

  const Step2({
    super.key,
    required this.setType,
    required this.setTypeParam,
    required this.setFirstOccurrence,
    this.type,
    this.typeParam,
    this.firstOccurrence,
    this.lastOccurrence,
    this.editing = false,
    this.scheduleEditable = true,
  });

  Future<void> selectFirstOccurrence(BuildContext context) async {
    final range = firstOccurrenceRange(firstOccurrence, DateTime.now(), after: lastOccurrence);
    final date = await showDatePicker(
      context: context,
      // the next yearly occurrence can be today, the 29th or later, which can't be chosen
      initialDate: isOnSchedule(type!, typeParam ?? 0, firstOccurrence!) ? firstOccurrence : null,
      firstDate: range.first,
      lastDate: range.last,
      selectableDayPredicate: (date) => isOnSchedule(type!, typeParam ?? 0, date),
    );
    if (date != null) {
      setFirstOccurrence(date);
    }
  }

  Map<int, String> typeParams(AppLocalizations l10n) => switch (type) {
    1 => weeklyParams(l10n),
    2 => MONTHLY_PARAMS,
    3 => yearlyParams(l10n),
    _ => {},
  };

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      alignment: Alignment.topCenter,
      child: Column(
        children: [
          if (!scheduleEditable)
            Text(
              context.l10n.recurringScheduleNeedsNewerServer,
              textAlign: TextAlign.center,
              style: TextStyle(color: colors.secondary, fontSize: 12),
            ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Wrap(
              spacing: 8.0,
              runSpacing: 4,
              children: recurringTypes(context.l10n)
                  .map(
                    (index, e) => MapEntry(
                      index,
                      GestureDetector(
                        key: ValueKey('recurringType_$index'),
                        onTap: () => setType(index),
                        child: AnimatedContainer(
                          decoration: BoxDecoration(
                            borderRadius: defaultBorder,
                            color: (type ?? -1) != index ? Colors.transparent : colors.primaryContainer,
                          ),
                          duration: panelTransition,
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              e,
                              style: TextStyle(
                                fontSize: 15,
                                color: (type ?? -1) == index ? colors.onPrimaryContainer : colors.primary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  )
                  .values
                  .toList(),
            ),
          ),
          Visibility(
            visible: (type ?? -1) > 0,
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Wrap(
                spacing: 8.0,
                runSpacing: 4,
                children: typeParams(context.l10n)
                    .map(
                      (index, e) => MapEntry(
                        index,
                        GestureDetector(
                          key: ValueKey('recurringParam_$index'),
                          onTap: () => setTypeParam(index),
                          child: AnimatedContainer(
                            decoration: BoxDecoration(
                              borderRadius: defaultBorder,
                              color: (typeParam ?? -1) != index ? Colors.transparent : colors.primaryContainer,
                            ),
                            duration: panelTransition,
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Text(
                                e,
                                style: TextStyle(
                                  fontSize: 15,
                                  color: (typeParam ?? -1) == index ? colors.onPrimaryContainer : colors.primary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    )
                    .values
                    .toList(),
              ),
            ),
          ),
          if (firstOccurrence != null) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  editing ? context.l10n.recurringNextPayment : context.l10n.recurringFirstPayment,
                  style: TextStyle(color: colors.secondary),
                ),
                // an older server keeps it, so it can't be chosen
                if (scheduleEditable)
                  TextButton(
                    onPressed: () => selectFirstOccurrence(context),
                    child: Text(DateFormat('yyyy-MM-dd').format(firstOccurrence!)),
                  )
                else
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(DateFormat('yyyy-MM-dd').format(firstOccurrence!)),
                  ),
              ],
            ),
            if (firstOccurrence!.isBefore(DateUtils.dateOnly(DateTime.now())))
              Text(
                // the background job runs every 100 minutes
                context.l10n.recurringFirstPaymentPast,
                textAlign: TextAlign.center,
                style: TextStyle(color: colors.secondary, fontSize: 12),
              ),
          ],
        ],
      ),
    );
  }
}
