import 'package:material_ui/material_ui.dart';
import 'package:gap/gap.dart';
import 'package:spend_spent_spent/categories/models/category.dart';
import 'package:spend_spent_spent/icons.dart';
import 'package:spend_spent_spent/note_cleanup/models/similar_note_group.dart';
import 'package:spend_spent_spent/utils/l10n.dart';

/// The icon of a category, in a small circle.
class CategoryBadge extends StatelessWidget {
  final Category? category;
  final double radius;

  const CategoryBadge({super.key, required this.category, this.radius = 16});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return CircleAvatar(
      radius: radius,
      backgroundColor: colors.primaryContainer,
      child: category?.icon != null
          ? getIcon(category!.icon!, size: radius, color: colors.onPrimaryContainer)
          : Icon(Icons.category, size: radius, color: colors.onPrimaryContainer),
    );
  }
}

/// A group of similar notes to review. Collapsed it shows the spelling that will be kept; opened, the
/// user picks the spellings to merge and the one to keep, or types a new note.
class NoteGroupCard extends StatefulWidget {
  final SimilarNoteGroup group;
  final Category? category;
  final bool open;
  final bool busy;
  final VoidCallback onToggle;
  final void Function(List<String> from, String to) onMerge;
  final VoidCallback onDismiss;

  const NoteGroupCard({
    super.key,
    required this.group,
    required this.category,
    required this.open,
    required this.busy,
    required this.onToggle,
    required this.onMerge,
    required this.onDismiss,
  });

  @override
  State<NoteGroupCard> createState() => _NoteGroupCardState();
}

class _NoteGroupCardState extends State<NoteGroupCard> {
  final TextEditingController custom = TextEditingController();
  late String keep;
  late final Set<String> selected;

  List<NoteVariant> get variants => widget.group.variants;

  @override
  void initState() {
    super.initState();
    keep = variants.first.note;
    // the less sure spellings are only merged when the user says so
    selected = variants.where((v) => v.confidence == NoteConfidence.sure).map((v) => v.note).toSet();
    custom.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    custom.dispose();
    super.dispose();
  }

  bool get typed => custom.text.trim().isNotEmpty;

  String get target => typed ? custom.text.trim() : keep;

  bool get hasTag => custom.text.contains('#');

  /// The spelling kept is always merged, unless a new note replaces it.
  bool isIncluded(NoteVariant v) => selected.contains(v.note) || (v.note == keep && !typed);

  int get renamedCount => variants.where((v) => isIncluded(v) && v.note != target).fold(0, (sum, v) => sum + v.count);

  bool get canMerge => !hasTag && renamedCount > 0;

  void toggle(NoteVariant v) {
    if (v.note == keep && !typed) {
      return;
    }
    setState(() => selected.contains(v.note) ? selected.remove(v.note) : selected.add(v.note));
  }

  void useSpelling(NoteVariant v) {
    setState(() {
      keep = v.note;
      selected.add(v.note);
      custom.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final total = widget.group.total;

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
              padding: const EdgeInsets.fromLTRB(16, 16, 12, 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CategoryBadge(category: widget.category),
                  const Gap(12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(target, style: textTheme.titleMedium),
                        const Gap(2),
                        Text(
                          context.l10n.noteCleanupGroupSummary(variants.length, total),
                          style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                        ),
                        if (!widget.open) ...[
                          const Gap(8),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: variants
                                .map(
                                  (v) => Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: colors.surfaceContainerHighest,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      v.note,
                                      style: textTheme.labelMedium?.copyWith(color: colors.onSurfaceVariant),
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                        ],
                      ],
                    ),
                  ),
                  AnimatedRotation(
                    turns: widget.open ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(Icons.expand_more, color: colors.onSurfaceVariant),
                  ),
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
    final unticked = variants.any((v) => !isIncluded(v));
    final label = textTheme.labelMedium?.copyWith(color: colors.onSurfaceVariant, letterSpacing: 0.4);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(context.l10n.noteCleanupSpellingsFound, style: label),
          const Gap(8),
          Container(
            decoration: BoxDecoration(
              color: colors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: colors.outlineVariant),
            ),
            child: Column(
              children: [
                for (final (i, v) in variants.indexed) ...[
                  if (i > 0) Divider(height: 1, color: colors.outlineVariant),
                  _variantRow(v, colors, textTheme),
                ],
              ],
            ),
          ),
          const Gap(16),
          TextField(
            controller: custom,
            enabled: !widget.busy,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: context.l10n.noteCleanupTypeNewNote,
              hintText: keep,
              border: const OutlineInputBorder(),
              errorText: hasTag ? context.l10n.noteCleanupNoTags : null,
              suffixIcon: typed
                  ? IconButton(
                      tooltip: context.l10n.noteCleanupClear,
                      icon: const Icon(Icons.close),
                      onPressed: custom.clear,
                    )
                  : null,
            ),
          ),
          const Gap(12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: colors.primaryContainer, borderRadius: BorderRadius.circular(12)),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.sync_alt, size: 20, color: colors.onPrimaryContainer),
                const Gap(10),
                Expanded(
                  child: Text(
                    renamedCount == 0
                        ? context.l10n.noteCleanupNothingToChange
                        : unticked
                        ? context.l10n.noteCleanupUpdatePreviewUnticked(renamedCount, target)
                        : context.l10n.noteCleanupUpdatePreview(renamedCount, target),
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
              TextButton(
                onPressed: widget.busy ? null : widget.onDismiss,
                child: Text(context.l10n.noteCleanupNotTheSame),
              ),
              const Gap(8),
              FilledButton(
                key: const ValueKey('noteCleanupMerge'),
                onPressed: widget.busy || !canMerge
                    ? null
                    : () => widget.onMerge(variants.where(isIncluded).map((v) => v.note).toList(), target),
                child: widget.busy
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                    : Text(context.l10n.noteCleanupMerge),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _variantRow(NoteVariant v, ColorScheme colors, TextTheme textTheme) {
    final included = isIncluded(v);
    final kept = v.note == keep && !typed;
    final lessSure = v.confidence == NoteConfidence.lessSure;

    return InkWell(
      onTap: widget.busy || kept ? null : () => toggle(v),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 4, 12, 4),
        child: Row(
          children: [
            Checkbox(value: included, onChanged: widget.busy || kept ? null : (_) => toggle(v)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    v.note,
                    style: textTheme.bodyLarge?.copyWith(
                      color: included ? null : colors.onSurfaceVariant,
                      decoration: included ? null : TextDecoration.lineThrough,
                    ),
                  ),
                  Text(
                    lessSure
                        ? context.l10n.noteCleanupVariantCountLessSure(v.count)
                        : context.l10n.noteCleanupExpenseCount(v.count),
                    style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            const Gap(8),
            kept
                ? FilledButton.icon(
                    onPressed: null,
                    style: FilledButton.styleFrom(
                      disabledBackgroundColor: colors.primary,
                      disabledForegroundColor: colors.onPrimary,
                      visualDensity: VisualDensity.compact,
                    ),
                    icon: const Icon(Icons.check, size: 16),
                    label: Text(context.l10n.noteCleanupKeep),
                  )
                : OutlinedButton(
                    onPressed: widget.busy ? null : () => useSpelling(v),
                    style: OutlinedButton.styleFrom(visualDensity: VisualDensity.compact),
                    child: Text(context.l10n.noteCleanupUseThis),
                  ),
          ],
        ),
      ),
    );
  }
}

/// A group the user merged or kept separate, with a way to undo it.
class DoneGroupRow extends StatelessWidget {
  final Category? category;
  final String title;
  final String subtitle;
  final bool busy;
  final VoidCallback onUndo;

  const DoneGroupRow({
    super.key,
    required this.category,
    required this.title,
    required this.subtitle,
    required this.busy,
    required this.onUndo,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Row(
        children: [
          Icon(Icons.check, size: 20, color: colors.onSurfaceVariant),
          const Gap(12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: textTheme.titleSmall),
                Row(
                  children: [
                    CategoryBadge(category: category, radius: 8),
                    const Gap(6),
                    Expanded(
                      child: Text(subtitle, style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant)),
                    ),
                  ],
                ),
              ],
            ),
          ),
          busy
              ? const Padding(
                  padding: EdgeInsets.all(12),
                  child: SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                )
              : TextButton(onPressed: onUndo, child: Text(context.l10n.noteCleanupUndo)),
        ],
      ),
    );
  }
}
