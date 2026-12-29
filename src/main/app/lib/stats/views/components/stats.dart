import 'package:material_ui/material_ui.dart';
import 'package:spend_spent_spent/utils/l10n.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:spend_spent_spent/globals.dart';
import 'package:spend_spent_spent/home/views/components/menu.dart';
import 'package:spend_spent_spent/identity/states/username_password.dart';
import 'package:spend_spent_spent/stats/state/stats_list.dart';
import 'package:spend_spent_spent/stats/views/components/single_stat.dart';
import 'package:spend_spent_spent/utils/views/components/data_change_monitor.dart';
import 'package:spend_spent_spent/utils/views/components/error_listener.dart';

class StatsView extends StatelessWidget {
  final bool monthly;

  const StatsView({super.key, required this.monthly});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return BlocProvider(
      create: (context) => StatsListCubit(const StatsListState(), monthly: monthly),
      child: DataChangeMonitor(
        onChange: (context) {
          if (context.read<UsernamePasswordCubit>().currentUser != null) {
            return context.read<StatsListCubit>().getStats(false);
          }
        },
        child: ErrorHandler<StatsListCubit, StatsListState>(
          child: BlocBuilder<StatsListCubit, StatsListState>(
            builder: (context, state) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: AnimatedSwitcher(
                  duration: panelTransition,
                  child: state.loading
                      ? Center(child: LoadingIndicator())
                      : state.stats.length == 1
                      ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Icon(Icons.arrow_forward, size: 100),
                            Gap(24),
                            Text(
                              context.l10n.statsNoCategories,
                              textAlign: TextAlign.center,
                              style: textTheme.titleLarge,
                            ),
                          ],
                        )
                      // keyed inside, not as the switcher's child: a quick reload would put two of the same key side by side
                      : KeyedSubtree(
                          child: ListView.builder(
                            key: ValueKey('stats_${monthly ? 'monthly' : 'yearly'}_list'),
                            scrollDirection: Axis.vertical,
                            itemCount: state.stats.length,
                            itemBuilder: (context, index) {
                              return Padding(
                                padding: EdgeInsets.only(bottom: index == state.stats.length - 1 ? bottomPadding : 0),
                                child: SingleStats(
                                  key: Key(state.stats[index].category.id.toString()),
                                  stats: state.stats[index],
                                  monthly: monthly,
                                ),
                              );
                            },
                          ),
                        ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
