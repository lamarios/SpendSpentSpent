import 'package:material_ui/material_ui.dart';
import 'package:gap/gap.dart';
import 'package:spend_spent_spent/expenses/views/components/stylized_amount.dart';
import 'package:spend_spent_spent/recurring_expenses/models/recurring_expense.dart';
import 'package:spend_spent_spent/utils/colorUtils.dart';
import 'package:spend_spent_spent/utils/l10n.dart';

class RecurringExpenseAverages extends StatelessWidget {
  final List<RecurringExpense> expenses;

  const RecurringExpenseAverages({super.key, required this.expenses});

  int _daysInYear() {
    int year = DateTime.now().year;
    final start = DateTime(year, 1, 1);
    final end = DateTime(year + 1, 1, 1);
    return end.difference(start).inDays;
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    final openedBackgroundColor = getLightBackground(context);

    int daysInsYear = _daysInYear();

    double yearly = expenses.fold(0, (total, exp) {
      switch (exp.type) {
        case 0:
          // daily
          total += exp.amount * daysInsYear;
          break;
        case 1:
          // weekly
          total += exp.amount * 52;
          break;
        case 2:
          // monthly
          total += exp.amount * 12;
          break;
        case 3:
          // yearly
          total += exp.amount;
          break;
      }
      return total;
    });

    double monthly = yearly / 12;
    double weekly = yearly / 52;
    double daily = yearly / daysInsYear;

    return Padding(
      padding: const EdgeInsets.only(top: 8.0),
      child: Card(
        elevation: 0,
        color: openedBackgroundColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Icon(Icons.bar_chart_rounded, size: 16),
                  Gap(8),
                  Text(context.l10n.addExpenseRecurringCostBreakdown, style: textTheme.titleMedium),
                ],
              ),
              Gap(16),
              // same height for both tiles, even when one amount is scaled down
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _InfoTile(
                        label: context.l10n.addExpensePerDay,
                        amount: daily,
                        amountKey: 'recurringPerDay',
                      ),
                    ),
                    Gap(16),
                    Expanded(
                      child: _InfoTile(
                        label: context.l10n.addExpensePerMonth,
                        amount: monthly,
                        amountKey: 'recurringPerMonth',
                      ),
                    ),
                  ],
                ),
              ),
              Gap(16),
              // same height for both tiles, even when one amount is scaled down
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _InfoTile(
                        label: context.l10n.addExpensePerWeek,
                        amount: weekly,
                        amountKey: 'recurringPerWeek',
                      ),
                    ),
                    Gap(16),
                    Expanded(
                      child: _InfoTile(
                        label: context.l10n.addExpensePerYear,
                        amount: yearly,
                        amountKey: 'recurringPerYear',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final String label;
  final double amount;

  /// Key of the amount, for the automated UI flows.
  final String amountKey;

  const _InfoTile({required this.label, required this.amount, required this.amountKey});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      decoration: BoxDecoration(color: colors.primaryContainer, borderRadius: BorderRadius.circular(8)),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: textTheme.labelSmall),
          Gap(4),
          // large amounts (e.g. in currencies with small units) shrink instead of overflowing the tile
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: StylizedAmount(key: ValueKey(amountKey), amount: amount, size: 32),
          ),
        ],
      ),
    );
  }
}
