import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nock/nock.dart';
import 'package:snaptest/snaptest.dart';
import 'package:spend_spent_spent/categories/models/category.dart';
import 'package:spend_spent_spent/note_cleanup/views/components/note_rename.dart';
import 'package:spend_spent_spent/note_cleanup/views/components/note_rename_card.dart';

import '../helper_widget/test_app_setup_widget.dart';
import '../utils/test_utils.dart';

void main() {
  final food = Category(categoryOrder: 0, icon: 'food', id: 1, user: testUser);
  final house = Category(categoryOrder: 1, icon: 'house', id: 2, user: testUser);

  Map<String, dynamic> note(String note, Map<int, int> uses) => {
    'note': note,
    'total': uses.values.fold<int>(0, (s, c) => s + c),
    'categories': [
      for (final e in uses.entries) {'categoryId': e.key, 'count': e.value},
    ],
  };

  final lunch = note('Lunch', {1: 12, 2: 3});
  final lunchBob = note('Lunch with Bob', {1: 2});
  final rent = note('Rent', {2: 10});

  void search(String query, List<Map<String, dynamic>> results) {
    nock(
      validServerUrl,
    ).get('/API/Expense/notes/search?query=${Uri.encodeQueryComponent(query)}').reply(200, jsonEncode(results));
  }

  Map<String, dynamic> renameResult(int renamed) => {
    'renamed': renamed,
    'changes': [
      for (var i = 0; i < renamed; i++) {'id': i + 1, 'note': 'Lunch'},
    ],
  };

  setUpAll(() {
    nock.init();
  });

  setUp(() async {
    await setupTests(loggedIn: true, categories: [food, house]);
  });

  tearDown(() {
    nock.cleanAll();
  });

  Future<void> open(WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(420, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    search('', [lunch, rent, lunchBob]);
    await tester.pumpWidget(const TestSetup(child: Scaffold(body: NoteRename())));
    await tester.pumpAndSettle();
  }

  Future<void> type(WidgetTester tester, Finder field, String text) async {
    await tester.enterText(field, text);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
  }

  final searchField = find.widgetWithText(TextField, l10n.noteEditSearchHint);
  final nameField = find.widgetWithText(TextField, l10n.noteEditNewNote);

  testWidgets('Searches notes and shows how many expenses use them', (tester) async {
    await open(tester);
    expect(find.byType(NoteRenameCard), findsNWidgets(3));

    search('lun', [lunch, lunchBob]);
    await type(tester, searchField, 'lun');

    expect(find.byType(NoteRenameCard), findsNWidgets(2));
    expect(find.text(l10n.noteCleanupExpenseCount(15)), findsOneWidget);
    expect(find.text(l10n.noteCleanupExpenseCount(2)), findsOneWidget);
    await snap(name: 'note_rename_search', matchToGolden: true);

    search('zzz', []);
    await type(tester, searchField, 'zzz');
    expect(find.text(l10n.noteEditNoMatch('zzz')), findsOneWidget);
  });

  testWidgets('Edits a note in every category, showing how many expenses change, and undoes it', (tester) async {
    await open(tester);
    await tester.tap(find.text('Lunch'));
    await tester.pumpAndSettle();

    expect(find.text(l10n.noteEditUsedBy(15, 'Lunch')), findsOneWidget);
    expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, l10n.noteEditUpdate(15))).onPressed, isNull);

    await type(tester, nameField, 'Team #lunch');
    expect(find.text(l10n.noteCleanupNoTags), findsOneWidget);
    expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, l10n.noteEditUpdate(15))).onPressed, isNull);

    await type(tester, nameField, 'Team lunch');
    expect(find.text(l10n.noteEditPreview(15, 'Lunch', 'Team lunch')), findsOneWidget);
    await snap(name: 'note_rename_open', matchToGolden: true, from: find.byType(NoteRenameCard).first);

    final rename = nock(validServerUrl).post('/API/Expense/notes/rename', {
      'from': 'Lunch',
      'to': 'Team lunch',
      'categoryId': null,
    })..reply(200, jsonEncode(renameResult(15)));
    search('', [
      note('Team lunch', {1: 12, 2: 3}),
      rent,
      lunchBob,
    ]);
    await tester.tap(find.widgetWithText(FilledButton, l10n.noteEditUpdate(15)));
    await tester.pumpAndSettle();

    expect(rename.isDone, true);
    expect(find.text(l10n.noteEditUpdatedTo(15, 'Team lunch')), findsOneWidget);
    expect(find.text('Team lunch'), findsOneWidget);

    final undo = nock(validServerUrl).post('/API/Expense/notes/merge/undo', [
      for (var i = 0; i < 15; i++) {'id': i + 1, 'note': 'Lunch'},
    ])..reply(200, '15');
    search('', [lunch, rent, lunchBob]);
    await tester.tap(find.text(l10n.noteCleanupUndo));
    await tester.pumpAndSettle();

    expect(undo.isDone, true);
    expect(find.text('Lunch'), findsOneWidget);
  });

  testWidgets('Edits a note in one category only', (tester) async {
    await open(tester);
    await tester.tap(find.text('Lunch'));
    await tester.pumpAndSettle();
    await type(tester, nameField, 'Meal');

    expect(find.text(l10n.noteEditAllCategories(15)), findsOneWidget);
    await tester.tap(find.widgetWithText(ChoiceChip, '3'));
    await tester.pumpAndSettle();
    expect(find.text(l10n.noteEditPreview(3, 'Lunch', 'Meal')), findsOneWidget);

    final rename = nock(validServerUrl).post('/API/Expense/notes/rename', {
      'from': 'Lunch',
      'to': 'Meal',
      'categoryId': 2,
    })..reply(200, jsonEncode(renameResult(3)));
    search('', [
      note('Lunch', {1: 12}),
      rent,
      lunchBob,
      note('Meal', {2: 3}),
    ]);
    await tester.tap(find.widgetWithText(FilledButton, l10n.noteEditUpdate(3)));
    await tester.pumpAndSettle();

    expect(rename.isDone, true);
    expect(find.text(l10n.noteEditUpdatedTo(3, 'Meal')), findsOneWidget);
  });
}
