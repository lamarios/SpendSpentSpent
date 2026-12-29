import 'dart:math';

import 'package:auto_route/annotations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:spend_spent_spent/categories/state/categories.dart';
import 'package:spend_spent_spent/categories/state/category_settings.dart';
import 'package:spend_spent_spent/categories/views/components/category_entry.dart';
import 'package:spend_spent_spent/globals.dart';
import 'package:spend_spent_spent/utils/views/components/error_listener.dart';
import 'package:spend_spent_spent/utils/l10n.dart';

@RoutePage()
class CategorySettingsScreen extends StatelessWidget {
  const CategorySettingsScreen({super.key});

  onListReorder(int oldListIndex, int newListIndex) {}

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(title: Text(context.l10n.categoriesSettingsTitle)),
      body: BlocProvider(
        create: (BuildContext context) =>
            CategorySettingsCubit(const CategorySettingsState(), context.read<CategoriesCubit>()),
        child: ErrorHandler<CategorySettingsCubit, CategorySettingsState>(
          child: BlocBuilder<CategorySettingsCubit, CategorySettingsState>(
            builder: (context, state) {
              final cubit = context.read<CategorySettingsCubit>();

              return Container(
                alignment: Alignment.center,
                child: AnimatedContainer(
                  duration: panelTransition,
                  curve: Curves.easeInOutQuart,
                  width: min(MediaQuery.of(context).size.width, TABLET),
                  child: Column(
                    children: [
                      if (state.categories.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.all(10),
                          child: Text(context.l10n.categoriesSettingsHelp, style: const TextStyle(fontSize: 10)),
                        )
                      else
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Icon(Icons.sentiment_neutral, size: 100),
                              Gap(24),
                              Text(
                                context.l10n.categoriesSettingsEmpty,
                                textAlign: TextAlign.center,
                                style: textTheme.titleLarge,
                              ),
                            ],
                          ),
                        ),
                      if (state.categories.isNotEmpty)
                        Expanded(
                          child: ReorderableListView.builder(
                            key: const ValueKey('categorySettingsList'),
                            buildDefaultDragHandles: false,
                            onReorder: cubit.onItemReorder,
                            itemCount: state.categories.length,
                            itemBuilder: (context, index) {
                              final e = state.categories[index];
                              return CategoryEntry(
                                key: ValueKey(e.id),
                                setIcon: cubit.updateCategoryIcon,
                                delete: cubit.addToDelete,
                                count: state.expenseCount[e.id] ?? -0,
                                category: e,
                                index: index,
                              );
                            },
                          ),
                        ),
                      Row(
                        children: [
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: FilledButton.tonal(
                                key: const ValueKey('categorySettingsSave'),
                                onPressed: () async {
                                  final messenger = ScaffoldMessenger.of(context);
                                  final l10n = context.l10n;
                                  final refused = await cubit.saveCategories();
                                  Navigator.of(context).pop();
                                  if (refused > 0) {
                                    messenger.showSnackBar(SnackBar(content: Text(l10n.categoriesNotDeleted(refused))));
                                  }
                                },
                                child: Text(context.l10n.save),
                              ),
                            ),
                          ),
                        ],
                      ),
                      Visibility(
                        visible: state.toDelete.isNotEmpty,
                        child: Padding(
                          padding: const EdgeInsets.only(left: 8.0, right: 8, bottom: 8),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Padding(
                                padding: EdgeInsets.all(8.0),
                                child: Icon(Icons.warning_amber, color: Colors.red, size: 15),
                              ),
                              Column(
                                children: [
                                  Text(context.l10n.categoriesToDelete(state.toDelete.length)),
                                  Text(context.l10n.categoriesExpensesToDelete(state.expensesToDelete)),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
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
