import 'package:animations/animations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:gap/gap.dart';
import 'package:spend_spent_spent/categories/models/category.dart';
import 'package:spend_spent_spent/categories/views/components/add_category.dart';
import 'package:spend_spent_spent/icons.dart';
import 'package:spend_spent_spent/utils/dialogs.dart';
import 'package:spend_spent_spent/utils/l10n.dart';

class CategoryEntry extends StatelessWidget {
  final Category category;
  final int count;
  final int index;
  final Function(Category category, String newIcon) setIcon;
  final Function(Category category) delete;

  const CategoryEntry({
    super.key,
    required this.index,
    required this.setIcon,
    required this.category,
    required this.delete,
    required this.count,
  });

  editIcon(BuildContext context) {
    showModal(
      context: context,
      builder: (context) => Card(
        margin: getInsetsForMaxSize(MediaQuery.of(context), maxWidth: 350, maxHeight: 600),
        child: AddCategory(
          onSelected: (newIcon) => setIcon(category, newIcon),
          buttonLabel: context.l10n.categoriesChooseNewIcon,
        ),
      ),
    );
  }

  deleteIcon(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(context.l10n.categoriesDeleteTitle),
        content: Text(context.l10n.categoriesDeleteContent),
        actions: <Widget>[
          TextButton(
            child: Text(context.l10n.cancel, style: TextStyle(color: colors.secondary)),
            onPressed: () => Navigator.of(context).pop(),
          ),
          TextButton(
            key: const ValueKey('categoryDeleteConfirm'),
            child: Text(context.l10n.delete, style: const TextStyle(color: Colors.red)),
            onPressed: () {
              delete(category);
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Container(
        color: colors.surfaceContainer,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              ReorderableDragStartListener(
                key: ValueKey('categoryDrag_${category.icon}'),
                index: index,
                child: const Icon(Icons.drag_handle),
              ),
              const Gap(20),
              getIcon(category.icon!, color: colors.primary, size: 20),
              const Gap(20),
              const Spacer(),
              switch (count) {
                -1 => Icon(Icons.warning),
                _ => Text(context.l10n.categoriesExpenseCount(count), style: textTheme.bodySmall),
              },
              GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: () => editIcon(context),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10.0),
                  child: Icon(Icons.edit, size: 15),
                ),
              ),
              GestureDetector(
                key: ValueKey('categoryDelete_${category.icon}'),
                behavior: HitTestBehavior.translucent,
                onTap: () => deleteIcon(context),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10.0),
                  child: Icon(Icons.delete, size: 15, color: Colors.red),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
