/// How surely a spelling means the same as the rest of its group.
enum NoteConfidence {
  sure,
  lessSure;

  static NoteConfidence fromJson(String? value) => value == 'LESS_SURE' ? lessSure : sure;
}

/// A spelling of a note (without its tags) and how many of the user's expenses use it.
class NoteVariant {
  final String note;
  final int count;
  final NoteConfidence confidence;

  const NoteVariant({required this.note, required this.count, required this.confidence});

  factory NoteVariant.fromJson(Map<String, dynamic> json) => NoteVariant(
    note: json['note'] as String,
    count: (json['count'] as num).toInt(),
    confidence: NoteConfidence.fromJson(json['confidence'] as String?),
  );
}

/// Notes of a category written differently that likely mean the same thing. The first variant is
/// the suggested spelling to keep.
class SimilarNoteGroup {
  final int categoryId;
  final int total;
  final List<NoteVariant> variants;

  const SimilarNoteGroup({required this.categoryId, required this.total, required this.variants});

  factory SimilarNoteGroup.fromJson(Map<String, dynamic> json) => SimilarNoteGroup(
    categoryId: (json['categoryId'] as num).toInt(),
    total: (json['total'] as num).toInt(),
    variants: (json['variants'] as List).map((e) => NoteVariant.fromJson(e as Map<String, dynamic>)).toList(),
  );

  /// Identifies the group in the list, as long as it isn't merged or dismissed.
  String get key => '$categoryId:${variants.map((v) => v.note).join('|')}';
}

/// The note an expense had before a merge, to undo it.
class NoteChange {
  final int id;
  final String note;

  const NoteChange({required this.id, required this.note});

  factory NoteChange.fromJson(Map<String, dynamic> json) =>
      NoteChange(id: (json['id'] as num).toInt(), note: json['note'] as String);

  Map<String, dynamic> toJson() => {'id': id, 'note': note};
}

/// How many expenses a merge renamed, and their previous notes to undo it.
class NoteMergeResult {
  final int renamed;
  final List<NoteChange> changes;

  const NoteMergeResult({required this.renamed, required this.changes});

  factory NoteMergeResult.fromJson(Map<String, dynamic> json) => NoteMergeResult(
    renamed: (json['renamed'] as num).toInt(),
    changes: (json['changes'] as List).map((e) => NoteChange.fromJson(e as Map<String, dynamic>)).toList(),
  );
}
