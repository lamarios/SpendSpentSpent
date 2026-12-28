import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:spend_spent_spent/note_cleanup/models/note_search_result.dart';
import 'package:spend_spent_spent/note_cleanup/models/similar_note_group.dart';
import 'package:spend_spent_spent/service.dart';

extension NoteCleanupService on Service {
  /// Groups of the user's notes that likely mean the same thing, within each category.
  Future<List<SimilarNoteGroup>> getSimilarNotes({int? categoryId}) async {
    final query = categoryId == null ? '' : '?category=$categoryId';
    final response = await http.get(await formatUrl('$API_URL/Expense/notes/similar$query'), headers: await headers);
    processResponse(response);

    Iterable i = jsonDecode(response.body);
    return i.map((e) => SimilarNoteGroup.fromJson(e)).toList();
  }

  /// Renames the expenses of the category whose note is one of [from] to [to], keeping their tags.
  Future<NoteMergeResult> mergeNotes({required int categoryId, required List<String> from, required String to}) async {
    final response = await http.post(
      await formatUrl('$API_URL/Expense/notes/merge'),
      headers: await headers,
      body: jsonEncode({'categoryId': categoryId, 'from': from, 'to': to}),
    );
    processResponse(response);
    return NoteMergeResult.fromJson(jsonDecode(response.body));
  }

  /// The notes of the user's expenses containing [query], ignoring case and accents.
  Future<List<NoteSearchResult>> searchNotes(String query) async {
    final response = await http.get(
      await formatUrl('$API_URL/Expense/notes/search?query=${Uri.encodeQueryComponent(query)}'),
      headers: await headers,
    );
    processResponse(response);

    Iterable i = jsonDecode(response.body);
    return i.map((e) => NoteSearchResult.fromJson(e)).toList();
  }

  /// Renames the expenses whose note is exactly [from] to [to], in one category or in all of them,
  /// keeping their tags and currency conversions. Undo it with [undoMergeNotes].
  Future<NoteMergeResult> renameNote({required String from, required String to, int? categoryId}) async {
    final response = await http.post(
      await formatUrl('$API_URL/Expense/notes/rename'),
      headers: await headers,
      body: jsonEncode({'from': from, 'to': to, 'categoryId': categoryId}),
    );
    processResponse(response);
    return NoteMergeResult.fromJson(jsonDecode(response.body));
  }

  /// Puts back the notes a merge changed.
  Future<int> undoMergeNotes(List<NoteChange> changes) async {
    final response = await http.post(
      await formatUrl('$API_URL/Expense/notes/merge/undo'),
      headers: await headers,
      body: jsonEncode(changes.map((c) => c.toJson()).toList()),
    );
    processResponse(response);
    return int.parse(response.body);
  }

  /// Remembers that the notes of a group are not the same, so it isn't suggested again. Returns the
  /// id of the dismissal, to undo it.
  Future<int> dismissNotes({required int categoryId, required List<String> notes}) async {
    final response = await http.post(
      await formatUrl('$API_URL/Expense/notes/dismiss'),
      headers: await headers,
      body: jsonEncode({'categoryId': categoryId, 'notes': notes}),
    );
    processResponse(response);
    return int.parse(response.body);
  }

  /// Suggests a dismissed group again.
  Future<void> undoDismissNotes(int id) async {
    final response = await http.delete(await formatUrl('$API_URL/Expense/notes/dismiss/$id'), headers: await headers);
    processResponse(response);
  }
}
