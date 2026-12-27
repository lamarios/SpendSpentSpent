import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nock/nock.dart';
import 'package:snaptest/snaptest.dart';
import 'package:spend_spent_spent/categories/models/category.dart';
import 'package:spend_spent_spent/note_cleanup/views/components/note_cleanup.dart';
import 'package:spend_spent_spent/note_cleanup/views/components/note_group_card.dart';

import '../helper_widget/test_app_setup_widget.dart';
import '../utils/test_utils.dart';

void main() {
  final food = Category(categoryOrder: 0, icon: 'food', id: 1, user: testUser);
  final house = Category(categoryOrder: 1, icon: 'house', id: 2, user: testUser);

  Map<String, dynamic> variant(String note, int count, {bool sure = true}) => {
    'note': note,
    'count': count,
    'confidence': sure ? 'SURE' : 'LESS_SURE',
  };

  Map<String, dynamic> group(int categoryId, List<Map<String, dynamic>> variants) => {
    'categoryId': categoryId,
    'total': variants.fold<int>(0, (sum, v) => sum + (v['count'] as int)),
    'variants': variants,
  };

  final groceries = group(1, [variant('Groceries', 41), variant('groceries', 23), variant('Grocceries', 2)]);
  final coffee = group(1, [variant('Coffee', 30), variant('coffee', 4), variant('Coffee beans', 3, sure: false)]);
  final rent = group(2, [variant('Rent', 12), variant('rent', 2)]);

  void similarNotes(List<Map<String, dynamic>> groups) {
    nock(validServerUrl).get('/API/Expense/notes/similar').reply(200, jsonEncode(groups));
  }

  Map<String, dynamic> mergeResult(int renamed) => {
    'renamed': renamed,
    'changes': [
      for (var i = 0; i < renamed; i++) {'id': i + 1, 'note': 'old $i'},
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

  Future<void> open(WidgetTester tester, List<Map<String, dynamic>> groups) async {
    await tester.binding.setSurfaceSize(const Size(420, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    similarNotes(groups);
    await tester.pumpWidget(const TestSetup(child: NoteCleanup()));
    await tester.pumpAndSettle();
  }

  final rowUndo = find.descendant(of: find.byType(DoneGroupRow), matching: find.text('Undo'));

  NoteGroupCard card(WidgetTester tester, String title) =>
      tester.widget<NoteGroupCard>(find.ancestor(of: find.text(title).first, matching: find.byType(NoteGroupCard)));

  testWidgets('Lists the groups, the first one open', (tester) async {
    await open(tester, [groceries, coffee, rent]);

    expect(find.text('3 groups of similar notes · 8 spellings'), findsOneWidget);
    expect(find.text('3 suggestions'), findsOneWidget);
    expect(find.byType(NoteGroupCard), findsNWidgets(3));
    expect(card(tester, 'Groceries').open, true);
    expect(card(tester, 'Coffee').open, false);
    // the most used spelling is kept, the others merged into it
    expect(find.text('Keep'), findsOneWidget);
    expect(find.text('Use this'), findsNWidgets(2));
    expect(
      find.text('25 expenses will be renamed to “Groceries”. Their #tags and currency conversions stay as they are.'),
      findsOneWidget,
    );

    await snap(name: 'note_cleanup_list', matchToGolden: true);
  });

  testWidgets('Opening a group closes the other one', (tester) async {
    await open(tester, [groceries, coffee, rent]);

    await tester.tap(find.text('Coffee').first);
    await tester.pumpAndSettle();

    expect(card(tester, 'Groceries').open, false);
    expect(card(tester, 'Coffee').open, true);
  });

  testWidgets('Less sure spellings are left out until ticked', (tester) async {
    await open(tester, [coffee]);

    expect(find.text('3 expenses · less sure'), findsOneWidget);
    expect(
      find.textContaining('4 expenses will be renamed to “Coffee”.'),
      findsOneWidget,
      reason: 'only the sure spelling is merged',
    );
    expect(find.textContaining('Unticked spellings are left out.'), findsOneWidget);

    final merge = nock(validServerUrl).post('/API/Expense/notes/merge', {
      'categoryId': 1,
      'from': ['Coffee', 'coffee', 'Coffee beans'],
      'to': 'Coffee',
    })..reply(200, jsonEncode(mergeResult(7)));
    similarNotes([]);

    await tester.tap(find.text('Coffee beans').last);
    await tester.pumpAndSettle();
    expect(
      find.text('7 expenses will be renamed to “Coffee”. Their #tags and currency conversions stay as they are.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Merge'));
    await tester.pumpAndSettle();
    expect(merge.isDone, true);
  });

  testWidgets('Another spelling or a new name can be kept', (tester) async {
    await open(tester, [groceries]);

    // keeping another spelling
    await tester.tap(find.text('Use this').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('43 expenses will be renamed to “groceries”.'), findsOneWidget);

    // typing a new name, every ticked spelling is renamed
    await tester.enterText(find.byType(TextField), 'Food shopping');
    await tester.pumpAndSettle();
    expect(find.text('Keep'), findsNothing);
    expect(find.textContaining('66 expenses will be renamed to “Food shopping”.'), findsOneWidget);
    await snap(name: 'note_cleanup_new_name', matchToGolden: true, from: find.byType(NoteGroupCard));

    // tags can't be added there
    await tester.enterText(find.byType(TextField), 'Food #shopping');
    await tester.pumpAndSettle();
    expect(find.text("Tags stay on each expense, don't add any here"), findsOneWidget);
    expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Merge')).onPressed, isNull);

    final merge = nock(validServerUrl).post('/API/Expense/notes/merge', {
      'categoryId': 1,
      'from': ['Groceries', 'groceries', 'Grocceries'],
      'to': 'Food shopping',
    })..reply(200, jsonEncode(mergeResult(66)));
    similarNotes([]);

    await tester.enterText(find.byType(TextField), 'Food shopping');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Merge'));
    await tester.pumpAndSettle();
    expect(merge.isDone, true);
  });

  testWidgets('Nothing to merge when only the kept spelling is ticked', (tester) async {
    await open(tester, [rent]);

    await tester.tap(find.text('rent'));
    await tester.pumpAndSettle();

    expect(find.text('Nothing to rename. Tick at least one other spelling.'), findsOneWidget);
    expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Merge')).onPressed, isNull);
  });

  testWidgets('A merged group can be undone', (tester) async {
    await open(tester, [groceries, coffee]);

    final merge = nock(validServerUrl).post('/API/Expense/notes/merge', {
      'categoryId': 1,
      'from': ['Groceries', 'groceries', 'Grocceries'],
      'to': 'Groceries',
    })..reply(200, jsonEncode(mergeResult(2)));
    similarNotes([coffee]);

    await tester.tap(find.text('Merge'));
    await tester.pumpAndSettle();

    expect(merge.isDone, true);
    expect(find.text('Merged into “Groceries”'), findsOneWidget);
    expect(find.text('2 expenses renamed'), findsOneWidget);
    expect(find.text('2 expenses renamed to “Groceries”'), findsOneWidget, reason: 'confirmed in a snackbar');
    // the next group is open
    expect(card(tester, 'Coffee').open, true);
    expect(find.text('1 suggestion'), findsOneWidget);
    await snap(name: 'note_cleanup_merged', matchToGolden: true);

    final undo = nock(validServerUrl).post('/API/Expense/notes/merge/undo', [
      {'id': 1, 'note': 'old 0'},
      {'id': 2, 'note': 'old 1'},
    ])..reply(200, '2');
    similarNotes([groceries, coffee]);

    await tester.tap(rowUndo);
    await tester.pumpAndSettle();

    expect(undo.isDone, true);
    expect(find.text('Merged into “Groceries”'), findsNothing);
    expect(find.byType(NoteGroupCard), findsNWidgets(2));
    // back where it was
    expect(
      tester.getTopLeft(find.text('Groceries').first).dy,
      lessThan(tester.getTopLeft(find.text('Coffee').first).dy),
    );
    expect(find.byType(SnackBar), findsNothing, reason: 'its undo would undo nothing anymore');
  });

  testWidgets('A merge can be undone from the snackbar', (tester) async {
    await open(tester, [rent]);

    nock(validServerUrl)
        .post('/API/Expense/notes/merge', {
          'categoryId': 2,
          'from': ['Rent', 'rent'],
          'to': 'Rent',
        })
        .reply(200, jsonEncode(mergeResult(1)));
    similarNotes([]);
    await tester.tap(find.text('Merge'));
    await tester.pumpAndSettle();
    expect(find.text('Your notes are tidy'), findsOneWidget);

    final undo = nock(validServerUrl).post('/API/Expense/notes/merge/undo', [
      {'id': 1, 'note': 'old 0'},
    ])..reply(200, '1');
    similarNotes([rent]);

    await tester.tap(find.widgetWithText(SnackBarAction, 'Undo'));
    await tester.pumpAndSettle();

    expect(undo.isDone, true);
    expect(find.byType(NoteGroupCard), findsOneWidget);
    expect(find.text('Your notes are tidy'), findsNothing);
  });

  testWidgets('A group kept separate can be undone', (tester) async {
    await open(tester, [rent, groceries]);

    final dismiss = nock(validServerUrl).post('/API/Expense/notes/dismiss', {
      'categoryId': 2,
      'notes': ['Rent', 'rent'],
    })..reply(200, '7');

    await tester.tap(find.text('Not the same'));
    await tester.pumpAndSettle();

    expect(dismiss.isDone, true);
    expect(find.text('Kept separate: Rent, rent'), findsOneWidget);
    expect(find.text("Kept separate. It won't be suggested again."), findsOneWidget);
    expect(card(tester, 'Groceries').open, true);

    final undo = nock(validServerUrl).delete('/API/Expense/notes/dismiss/7')..reply(200, 'true');
    similarNotes([rent, groceries]);

    await tester.tap(rowUndo);
    await tester.pumpAndSettle();

    expect(undo.isDone, true);
    expect(find.text('Kept separate: Rent, rent'), findsNothing);
    expect(find.byType(NoteGroupCard), findsNWidgets(2));
  });

  testWidgets('Accepting every suggestion merges the sure spellings of each group', (tester) async {
    await open(tester, [groceries, coffee]);

    final mergeGroceries = nock(validServerUrl).post('/API/Expense/notes/merge', {
      'categoryId': 1,
      'from': ['Groceries', 'groceries', 'Grocceries'],
      'to': 'Groceries',
    })..reply(200, jsonEncode(mergeResult(25)));
    final mergeCoffee = nock(validServerUrl).post('/API/Expense/notes/merge', {
      'categoryId': 1,
      'from': ['Coffee', 'coffee'],
      'to': 'Coffee',
    })..reply(200, jsonEncode(mergeResult(4)));
    similarNotes([]);

    await tester.tap(find.text('Accept all suggestions'));
    await tester.pumpAndSettle();

    expect(mergeGroceries.isDone, true);
    expect(mergeCoffee.isDone, true);
    expect(find.text('29 expenses renamed in 2 groups'), findsOneWidget);
    expect(find.text('Merged into “Groceries”'), findsOneWidget);
    expect(find.text('Merged into “Coffee”'), findsOneWidget);
    expect(find.text('Your notes are tidy'), findsOneWidget);
    expect(find.text('Accept all suggestions'), findsNothing);
  });

  testWidgets('Groups can be filtered by category', (tester) async {
    await open(tester, [groceries, coffee, rent]);

    await tester.tap(find.widgetWithText(FilterChip, '1'));
    await tester.pumpAndSettle();

    expect(find.byType(NoteGroupCard), findsOneWidget);
    expect(find.text('Rent'), findsWidgets);
    expect(card(tester, 'Rent').open, true, reason: 'the open group was filtered out');
    expect(find.text('1 suggestion'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilterChip, 'All'));
    await tester.pumpAndSettle();
    expect(find.byType(NoteGroupCard), findsNWidgets(3));
  });

  testWidgets('Tidy notes', (tester) async {
    await open(tester, []);

    expect(find.text('Your notes are tidy'), findsOneWidget);
    expect(find.text('Accept all suggestions'), findsNothing);
    expect(find.byType(FilterChip), findsNothing);

    await snap(name: 'note_cleanup_empty', matchToGolden: true);
  });
}
