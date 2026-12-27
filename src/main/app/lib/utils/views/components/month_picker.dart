import 'package:material_ui/material_ui.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:motor/motor.dart';
import 'package:spend_spent_spent/globals.dart';
import 'package:spend_spent_spent/utils/states/month_picker.dart';
import 'package:spend_spent_spent/utils/views/components/conditional_wrapper.dart';
import 'package:spend_spent_spent/utils/l10n.dart';

const double _borderRadius = 20;
const double _arrowSizes = 44;
String _monthName(AppLocalizations l10n, int month) => switch (month) {
  1 => l10n.commonMonthJanuary,
  2 => l10n.commonMonthFebruary,
  3 => l10n.commonMonthMarch,
  4 => l10n.commonMonthApril,
  5 => l10n.commonMonthMay,
  6 => l10n.commonMonthJune,
  7 => l10n.commonMonthJuly,
  8 => l10n.commonMonthAugust,
  9 => l10n.commonMonthSeptember,
  10 => l10n.commonMonthOctober,
  11 => l10n.commonMonthNovember,
  _ => l10n.commonMonthDecember,
};

class MonthPicker extends StatelessWidget {
  final DateTime firstDate;
  final DateTime lastDate;
  final DateTime initialDate;
  final bool Function(DateTime date) monthPredicate;
  final Widget Function(DateTime date)? belowDateWidget;
  final void Function(BuildContext context, int year)? onYearChange;

  const MonthPicker({
    super.key,
    required this.firstDate,
    required this.lastDate,
    required this.initialDate,
    required this.monthPredicate,
    this.belowDateWidget,
    this.onYearChange,
  });

  static Future<DateTime?> show(
    BuildContext context, {
    required DateTime firstDate,
    required DateTime lastDate,
    required DateTime initialDate,
    required bool Function(DateTime date) monthPredicate,
    void Function(BuildContext context, int year)? onYearChange,
    Widget Function(DateTime date)? belowDateWidget,
    Widget Function(Widget child)? contentWrapper,
  }) async {
    return showDialog<DateTime>(
      context: context,
      builder: (context) => ConditionalWrapper(
        wrapIf: contentWrapper != null,
        wrapper: (child) => contentWrapper?.call(child) ?? child,
        child: MonthPicker(
          firstDate: firstDate,
          lastDate: lastDate,
          initialDate: initialDate,
          monthPredicate: monthPredicate,
          belowDateWidget: belowDateWidget,
          onYearChange: onYearChange,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          BlocProvider(
            create: (context) =>
                MonthPickerCubit(MonthPickerState(selected: initialDate, selectedYear: initialDate.year)),
            child: Container(
              margin: EdgeInsets.all(36),
              constraints: BoxConstraints(maxWidth: BIG_PHONE.toDouble()),
              decoration: BoxDecoration(
                color: colors.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(_borderRadius),
              ),
              child: BlocBuilder<MonthPickerCubit, MonthPickerState>(
                builder: (context, state) {
                  final List<Widget> months = [];

                  for (int i = 1; i <= 12; i++) {
                    months.add(
                      _Month(
                        month: i,
                        selected: state.selected.year == state.selectedYear && state.selected.month == i,
                        enabled: monthPredicate(DateTime(state.selectedYear, i)),
                        belowDateWidget: belowDateWidget != null
                            ? belowDateWidget!(DateTime(state.selectedYear, i))
                            : null,
                      ),
                    );
                  }

                  final cubit = context.read<MonthPickerCubit>();
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: colors.primaryContainer,
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(_borderRadius),
                            topRight: Radius.circular(_borderRadius),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(36.0),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    Text(state.selectedYear.toString(), style: textTheme.displaySmall),
                                    Text(context.l10n.commonMonthPickerSelected(monthFormatter.format(state.selected))),
                                  ],
                                ),
                              ),
                              IconButton(
                                onPressed: state.selectedYear > firstDate.year
                                    ? () {
                                        if (state.selectedYear > firstDate.year) {
                                          var newYear = state.selectedYear - 1;
                                          cubit.setYear(newYear);
                                          onYearChange?.call(context, newYear);
                                        }
                                      }
                                    : null,
                                icon: Icon(Icons.chevron_left, size: _arrowSizes),
                              ),
                              IconButton(
                                onPressed: state.selectedYear < lastDate.year
                                    ? () {
                                        if (state.selectedYear < lastDate.year) {
                                          var newYear = state.selectedYear + 1;
                                          cubit.setYear(newYear);
                                          onYearChange?.call(context, newYear);
                                        }
                                      }
                                    : null,
                                icon: Icon(Icons.chevron_right, size: _arrowSizes),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(4.0),
                        child:
                            GridView.count(
                                  key: ValueKey(state.selectedYear),
                                  crossAxisCount: isTabletFromSize(MediaQuery.sizeOf(context)) ? 4 : 3,
                                  shrinkWrap: true,
                                  physics: NeverScrollableScrollPhysics(),
                                  children: months,
                                )
                                .animate(key: ValueKey(state.selectedYear))
                                .fadeIn(duration: animationDuration, begin: 0)
                                .slideY(curve: animationCurve, duration: animationDuration, begin: 0.05),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(null),
                            child: Text(context.l10n.cancel),
                          ),
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(state.selected),
                            child: Text(context.l10n.commonSelect),
                          ),
                        ],
                      ),
                      Gap(8),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Month extends StatelessWidget {
  final int month;
  final bool selected;
  final bool enabled;
  final Widget? belowDateWidget;

  const _Month({required this.month, required this.selected, required this.enabled, this.belowDateWidget});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: enabled
          ? () {
              var cubit = context.read<MonthPickerCubit>();
              return cubit.setMonth(DateTime(cubit.state.selectedYear, month));
            }
          : null,
      child: SingleMotionBuilder(
        motion: MaterialSpringMotion.expressiveEffectsDefault(),
        value: selected ? 115 : 100,
        builder: (context, value, child) => Transform.scale(scale: value / 100, child: child),
        child: AnimatedContainer(
          duration: animationDuration,
          curve: animationCurve,
          margin: EdgeInsets.all(8),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: selected ? colors.primaryContainer : colors.surfaceContainerHigh,
          ),
          child: Center(
            child: ConditionalWrapper(
              wrapIf: enabled && belowDateWidget != null,
              wrapper: (child) => Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [child, belowDateWidget!],
              ),
              child: Text(
                _monthName(context.l10n, month),
                style: textTheme.bodyMedium?.copyWith(
                  color: selected
                      ? colors.onPrimaryContainer
                      : enabled
                      ? colors.onSurface
                      : colors.onSurface.withValues(alpha: 0.5),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
