import 'package:material_ui/material_ui.dart';
import 'package:gap/gap.dart';
import 'package:spend_spent_spent/utils/l10n.dart';
import 'package:spend_spent_spent/categories/models/category.dart';
import 'package:spend_spent_spent/note_cleanup/models/note_search_result.dart';
import 'package:spend_spent_spent/note_cleanup/views/components/note_group_card.dart';

/// A note found by a search. Opened, the user types the new note and picks where to edit it.
class NoteRenameCard extends StatefulWidget {
  final NoteSearchResult result;
  final Map<int, Category> categories;
  final bool open;
  final bool busy;
  final VoidCallback onToggle;
  final void Function(String to, int? categoryId) onRename;

  const NoteRenameCard({
    super.key,
    required this.result,
    required this.categories,
    required this.open,
    required this.busy,
    required this.onToggle,
    required this.onRename,
  });

  @override
  State<NoteRenameCard> createState() => _NoteRenameCardState();
}

class _NoteRenameCardState extends State<NoteRenameCard> {
  late final TextEditingController name = TextEditingController(text: widget.result.note);

  /// Only this category is edited, every category when null.
  int? categoryId;

  NoteSearchResult get result => widget.result;

  @override
  void initState() {
    super.initState();
    name.addListener(() => setState(() {}));
  }

  @override
  void didUpdateWidget(covariant NoteRenameCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (categoryId != null && !result.categories.any((c) => c.categoryId == categoryId)) {
      categoryId = null;
    }
  }

  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  String get target => name.text.trim().replaceAll(RegExp(r'\s+'), ' ');

  bool get hasTag => name.text.contains('#');

  bool get unchanged => target == result.note;

  int get affected => result.countIn(categoryId);

  bool get canRename => !hasTag && target.isNotEmpty && !unchanged && affected > 0;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: colors.surfaceContainerHigh,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: widget.open ? colors.primary : Colors.transparent),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: widget.busy ? null : widget.onToggle,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(result.note, style: textTheme.titleMedium),
                        const Gap(4),
                        Row(
                          children: [
                            for (final c in result.categories.take(6)) ...[
                              CategoryBadge(category: widget.categories[c.categoryId], radius: 9),
                              const Gap(4),
                            ],
                            if (result.categories.length > 6)
                              Text(
                                '+${result.categories.length - 6}',
                                style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                              ),
                            const Gap(4),
                            Expanded(
                              child: Text(
                                context.l10n.noteCleanupExpenseCount(result.total),
                                style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Icon(widget.open ? Icons.expand_less : Icons.edit_outlined, color: colors.onSurfaceVariant),
                ],
              ),
            ),
          ),
          if (widget.open) _body(colors, textTheme),
        ],
      ),
    );
  }

  Widget _body(ColorScheme colors, TextTheme textTheme) {
    final label = textTheme.labelMedium?.copyWith(color: colors.onSurfaceVariant, letterSpacing: 0.4);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            key: const ValueKey('noteRenameNewNoteField'),
            controller: name,
            autofocus: true,
            enabled: !widget.busy,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: context.l10n.noteEditNewNote,
              border: const OutlineInputBorder(),
              errorText: hasTag ? context.l10n.noteCleanupNoTags : null,
            ),
            onSubmitted: (_) => canRename && !widget.busy ? widget.onRename(target, categoryId) : null,
          ),
          if (result.categories.length > 1) ...[
            const Gap(16),
            Text(context.l10n.noteEditIn, style: label),
            const Gap(8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  label: Text(context.l10n.noteEditAllCategories(result.total)),
                  selected: categoryId == null,
                  showCheckmark: false,
                  onSelected: widget.busy ? null : (_) => setState(() => categoryId = null),
                ),
                for (final c in result.categories)
                  ChoiceChip(
                    tooltip: context.l10n.noteEditOnlyCategoryTooltip,
                    avatar: CategoryBadge(category: widget.categories[c.categoryId], radius: 10),
                    label: Text('${c.count}'),
                    selected: categoryId == c.categoryId,
                    showCheckmark: false,
                    onSelected: widget.busy ? null : (_) => setState(() => categoryId = c.categoryId),
                  ),
              ],
            ),
          ],
          const Gap(12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: colors.primaryContainer, borderRadius: BorderRadius.circular(12)),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.edit_note, size: 20, color: colors.onPrimaryContainer),
                const Gap(10),
                Expanded(
                  child: Text(
                    target.isEmpty || unchanged
                        ? context.l10n.noteEditUsedBy(affected, result.note)
                        : context.l10n.noteEditPreview(affected, result.note, target),
                    style: textTheme.bodyMedium?.copyWith(color: colors.onPrimaryContainer),
                  ),
                ),
              ],
            ),
          ),
          const Gap(8),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(onPressed: widget.busy ? null : widget.onToggle, child: Text(context.l10n.noteEditCancel)),
              const Gap(8),
              FilledButton(
                key: const ValueKey('noteRenameUpdateButton'),
                onPressed: widget.busy || !canRename ? null : () => widget.onRename(target, categoryId),
                child: widget.busy
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                    : Text(context.l10n.noteEditUpdate(affected)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
