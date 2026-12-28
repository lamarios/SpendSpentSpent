/// How many of the user's expenses of a category use a note.
class NoteCategoryUse {
  final int categoryId;
  final int count;

  const NoteCategoryUse({required this.categoryId, required this.count});

  factory NoteCategoryUse.fromJson(Map<String, dynamic> json) =>
      NoteCategoryUse(categoryId: (json['categoryId'] as num).toInt(), count: (json['count'] as num).toInt());
}

/// A note (without its tags or currency conversions) used by the user's expenses, how many use it and
/// in which categories, the most used category first.
class NoteSearchResult {
  final String note;
  final int total;
  final List<NoteCategoryUse> categories;

  const NoteSearchResult({required this.note, required this.total, required this.categories});

  factory NoteSearchResult.fromJson(Map<String, dynamic> json) => NoteSearchResult(
    note: json['note'] as String,
    total: (json['total'] as num).toInt(),
    categories: (json['categories'] as List).map((e) => NoteCategoryUse.fromJson(e as Map<String, dynamic>)).toList(),
  );

  /// How many expenses a rename would change, in one category or in all of them when null.
  int countIn(int? categoryId) =>
      categoryId == null ? total : categories.where((c) => c.categoryId == categoryId).fold(0, (s, c) => s + c.count);
}
