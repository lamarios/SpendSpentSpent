import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nock/nock.dart';
import 'package:spend_spent_spent/categories/models/category.dart';
import 'package:spend_spent_spent/expenses/models/search_parameters.dart';
import 'package:spend_spent_spent/expenses/utils/search_dates.dart';
import 'package:spend_spent_spent/expenses/state/search.dart';
import 'package:spend_spent_spent/expenses/views/components/search.dart';

import '../helper_widget/test_app_setup_widget.dart';
import '../utils/test_utils.dart';

const _day = Duration(days: 1);

int _ms(DateTime d) => d.millisecondsSinceEpoch;

void main() {
  group('defaultSearchMinDate', () {
    final now = DateTime(2026, 12, 27);

    test('is one window before the newest expense, not before now', () {
      // Newest expense is a month old: the old "now - 7 days" default landed
      // after it, which made the range invalid.
      final maxDate = DateTime(2026, 11, 13);
      final minDate = defaultSearchMinDate(boundsMinDate: _ms(DateTime(2025)), maxDate: _ms(maxDate), now: now);

      expect(minDate, _ms(maxDate) - defaultSearchWindow.inMilliseconds);
      expect(minDate, lessThanOrEqualTo(_ms(maxDate)));
    });

    test('never goes earlier than the oldest expense', () {
      final boundsMinDate = DateTime(2026, 11, 10);
      final maxDate = DateTime(2026, 11, 13);
      final minDate = defaultSearchMinDate(boundsMinDate: _ms(boundsMinDate), maxDate: _ms(maxDate), now: now);

      expect(minDate, _ms(boundsMinDate));
    });

    test('falls back to now when there is no newest date', () {
      final minDate = defaultSearchMinDate(now: now);

      expect(minDate, _ms(now) - defaultSearchWindow.inMilliseconds);
    });
  });

  group('clampSearchDateRange', () {
    final firstDate = DateTime(2026, 1, 1);
    final lastDate = DateTime(2026, 11, 13);

    void expectValid(({DateTime start, DateTime end}) r) {
      expect(r.start.isBefore(firstDate), isFalse, reason: 'start before firstDate');
      expect(r.end.isAfter(lastDate), isFalse, reason: 'end after lastDate');
      expect(r.start.isAfter(r.end), isFalse, reason: 'start after end');
    }

    test('leaves a valid range untouched', () {
      final start = DateTime(2026, 3, 1);
      final end = DateTime(2026, 4, 1);
      final r = clampSearchDateRange(start: start, end: end, firstDate: firstDate, lastDate: lastDate);

      expect(r.start, start);
      expect(r.end, end);
    });

    test('fixes a start after the end (the original bug)', () {
      final r = clampSearchDateRange(
        start: DateTime(2026, 12, 20),
        end: DateTime(2026, 11, 13),
        firstDate: firstDate,
        lastDate: lastDate,
      );

      expectValid(r);
      expect(r.end, lastDate);
    });

    test('pulls dates outside the bounds back in', () {
      final r = clampSearchDateRange(
        start: DateTime(2020),
        end: DateTime(2030),
        firstDate: firstDate,
        lastDate: lastDate,
      );

      expect(r.start, firstDate);
      expect(r.end, lastDate);
    });

    test('handles a range entirely after the bounds', () {
      final r = clampSearchDateRange(
        start: DateTime(2027, 1, 1),
        end: DateTime(2027, 2, 1),
        firstDate: firstDate,
        lastDate: lastDate,
      );

      expectValid(r);
    });
  });

  group('search filter with a newest expense older than the default window', () {
    final food = Category(categoryOrder: 0, icon: 'food', id: 1, user: testUser);

    // Relative to the real clock on purpose: the bug only happened when the
    // newest expense was older than "now - 7 days".
    final now = DateTime.now();
    final boundsMinDate = now.subtract(_day * 400);
    final boundsMaxDate = now.subtract(_day * 30);

    void mockSearchBounds() {
      final bounds = SearchParameters(
        categories: [food],
        minAmount: 0,
        maxAmount: 100,
        minDate: _ms(boundsMinDate),
        maxDate: _ms(boundsMaxDate),
      );
      nock(validServerUrl).get('/API/Search')
        ..reply(200, jsonEncode(bounds.toJson()))
        ..persist(true);
      nock(validServerUrl).get('/config')
        ..reply(200, loadFixture('valid_server_config.json'))
        ..persist(true);
      nock(validServerUrl).post('/API/Search', anything)
        ..reply(200, '{}')
        ..persist(true);
    }

    setUpAll(() {
      nock.init();
    });

    setUp(() async {
      await setupTests(loggedIn: true, categories: [food]);
      mockSearchBounds();
    });

    tearDown(() {
      nock.cleanAll();
    });

    test('cubit defaults to a valid date range', () async {
      final cubit = SearchCubit(const SearchState(), (_) {});
      addTearDown(cubit.close);

      final state = await cubit.stream.firstWhere((s) => s.searchParametersBounds.maxDate != null);
      final params = state.searchParameters;

      expect(params.minDate, isNotNull);
      expect(params.maxDate, _ms(boundsMaxDate));
      expect(params.minDate!, lessThanOrEqualTo(params.maxDate!), reason: 'start after end');
      expect(params.minDate!, greaterThanOrEqualTo(_ms(boundsMinDate)), reason: 'start before oldest expense');
    });

    testWidgets('calendar opens from the date button', (tester) async {
      await tester.binding.setSurfaceSize(const Size(420, 1000));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(TestSetup(child: Search(search: (_) {})));
      // Let the search parameters request resolve. pumpAndSettle would time
      // out on the loading indicator's endless animation.
      await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 200)));
      await tester.pump(const Duration(seconds: 1));

      await tester.tap(find.byIcon(Icons.calendar_month));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(tester.takeException(), isNull);
      expect(find.byType(DateRangePickerDialog), findsOneWidget);
    });
  });
}
