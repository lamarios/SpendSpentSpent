import 'package:fanny/fanny.dart';
import 'package:flutter/gestures.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spend_spent_spent/categories/models/category.dart';
import 'package:spend_spent_spent/categories/views/components/category_entry.dart';
import 'package:spend_spent_spent/categories/views/components/category_grid_item.dart';
import 'package:spend_spent_spent/globals.dart';
import 'package:spend_spent_spent/icons.dart';
import 'package:spend_spent_spent/service.dart';
import 'package:stupid_simple_sheet/stupid_simple_sheet.dart';

/// Name of the route that hosts the Fanny flow runner.
const fannyRouteName = 'fanny';

const _amountTimeout = Duration(seconds: 10);
const _pollInterval = Duration(milliseconds: 200);

/// Same format as formatCurrency, used to parse the amounts back.
final _amountFormat = NumberFormat.currency(decimalDigits: 2, symbol: '');

/// Wires the Fanny flow runner. Debug builds only.
void setupFanny() {
  final registry = FlowHandlerRegistry.instance;
  registerFannyUiHandlers(registry);
  registerFannyServiceExtensions();

  // Fanny takes any PopupRoute that is not a dialog for a dropdown menu and pops it after a tap. The app's dialogs
  // (showModal from package:animations, a private class, hence the type name) and bottom sheets are PopupRoutes.
  UiDriver.dialogRouteTest = (route) =>
      route is StupidSimpleSheetRoute || route.runtimeType.toString().startsWith('_ModalRoute');

  // Buttons have no GestureDetector for Fanny to call, it taps their position instead, which the HUD can cover (the
  // buttons at the bottom of the sheets).
  UiDriver.buttonTapResolver = (element) => switch (element.widget) {
    ButtonStyleButton button => button.onPressed,
    IconButton button => button.onPressed,
    _ => null,
  };

  // Lets `enabled: true` wait for a button that is disabled while its screen loads (the expense sheet's edit button).
  UiDriver.enabledTest = (element) => switch (element.widget) {
    ButtonStyleButton button => button.onPressed != null,
    IconButton button => button.onPressed != null,
    _ => true,
  };

  UiFlowConfig.configure(
    // Fanny pops the top route by default, which pops the home page when a flow is started from the service extensions
    // while the runner is not open, and leaves the Run All summary over the runner. Pop down to the home route
    // instead: the runner, and whatever Fanny or a failed flow left above the app's pages (the summary, a dialog, a
    // sheet, the settings), so the next flow starts on the home screen, on a phone and on a tablet alike.
    leaveRunnerShell: (context) => _popToHome(Navigator.of(context, rootNavigator: true)),
    // Before each flow of a batch: a flow that failed halfway must not leave its page over the next flows.
    resetToHome: () async {
      final navigator = _rootNavigator();
      if (navigator != null) {
        await _popToHome(navigator);
      }
    },
    reopenFannyFlow: openFanny,
  );

  registry.register(
    'app.iconName',
    (params) async {
      final glyph = params['glyph'] as String;
      final icon = iconMap.entries.where((e) => e.value == glyph).firstOrNull?.key;
      if (icon == null) {
        throw StateError('No category icon is drawn with "$glyph"');
      }
      return {'status': 'ok', 'icon': icon};
    },
    spec: const FannyActionSpec(
      description: 'Name of the category icon drawn with a glyph',
      requiredParams: {'glyph'},
      returns: {'status', 'icon'},
    ),
  );

  registry.register(
    'app.readAmount',
    (params) async {
      final key = params['key'] as String;
      final deadline = DateTime.now().add(_amountTimeout);
      while (true) {
        final amount = _amountAt(key);
        if (amount != null) {
          return {'status': 'ok', 'amount': amount};
        }
        if (DateTime.now().isAfter(deadline)) {
          throw StateError('No amount under key $key');
        }
        await Future.delayed(_pollInterval);
      }
    },
    spec: const FannyActionSpec(
      description: 'Reads the amount shown under a key',
      requiredParams: {'key'},
      returns: {'status', 'amount'},
    ),
  );

  registry.register(
    'app.expectAmount',
    (params) async {
      final key = params['key'] as String;
      final expected = _round(_toDouble(params['base']) + _toDouble(params['plus']));
      final deadline = DateTime.now().add(_amountTimeout);
      double? actual;
      // the screens reload their data after a change, wait for it
      while (true) {
        actual = _amountAt(key);
        if (actual != null && _round(actual) == expected) {
          return {'status': 'ok', 'amount': actual, 'expected': expected};
        }
        if (DateTime.now().isAfter(deadline)) {
          throw StateError('Key $key shows ${actual ?? 'nothing'}, expected $expected');
        }
        await Future.delayed(_pollInterval);
      }
    },
    spec: const FannyActionSpec(
      description: 'Waits until the amount under a key equals base + plus',
      requiredParams: {'key'},
      optionalParams: {'base', 'plus'},
      returns: {'status', 'amount', 'expected'},
    ),
  );

  registry.register(
    'app.expectTextCount',
    (params) async {
      final text = params['text'] as String;
      final key = params['withinKey'] as String;
      final expected = (params['count'] as num).toInt();
      final deadline = DateTime.now().add(_amountTimeout);
      // the lists reload their data after a change, wait for it
      while (true) {
        final actual = _textCountAt(key, text);
        if (actual == expected) {
          return {'status': 'ok', 'count': actual};
        }
        if (DateTime.now().isAfter(deadline)) {
          throw StateError('Key $key shows "$text" $actual times, expected $expected');
        }
        await Future.delayed(_pollInterval);
      }
    },
    spec: const FannyActionSpec(
      description: 'Waits until a text is shown exactly count times under a key',
      requiredParams: {'text', 'withinKey', 'count'},
      returns: {'status', 'count'},
    ),
  );

  registry.register(
    'app.readFieldText',
    (params) async {
      final key = params['key'] as String;
      final element = UiDriver.firstMatch({'key': key});
      String? text;
      void visit(Element e) {
        final widget = e.widget;
        if (widget is EditableText) {
          text = widget.controller.text;
        } else if (text == null) {
          e.visitChildren(visit);
        }
      }

      if (element != null && element.mounted) {
        visit(element);
      }
      if (text == null) {
        throw StateError('No text field under key $key');
      }
      return {'status': 'ok', 'text': text};
    },
    spec: const FannyActionSpec(
      description: 'Reads the text of the text field under a key, which ui.readText cannot',
      requiredParams: {'key'},
      returns: {'status', 'text'},
    ),
  );

  registry.register(
    'app.callApi',
    (params) async {
      final apiKey = params['apiKey'] as String;
      // the server takes an API key as the Authorization header, without the Bearer a session token has
      final response = await http.get(await service.formatUrl(CATEGORY_ALL), headers: {'Authorization': apiKey});
      return {'status': 'ok', 'statusCode': response.statusCode};
    },
    spec: const FannyActionSpec(
      description: 'Lists the categories through the API with an API key',
      requiredParams: {'apiKey'},
      returns: {'status', 'statusCode'},
    ),
  );

  registry.register(
    'app.gridCategory',
    (params) async {
      final index = (params['index'] as num).toInt();
      final grid = UiDriver.firstMatch({'key': 'categoryGrid'});
      final categories = <Category>[];
      void visit(Element e) {
        final widget = e.widget;
        if (widget is CategoryGridItem) {
          categories.add(widget.category);
        } else {
          e.visitChildren(visit);
        }
      }

      if (grid != null && grid.mounted) {
        visit(grid);
      }
      if (index >= categories.length) {
        throw StateError('The grid has ${categories.length} categories, it has no category $index');
      }
      final icon = categories[index].icon!;
      return {'status': 'ok', 'icon': icon, 'glyph': iconMap[icon]};
    },
    spec: const FannyActionSpec(
      description: 'The icon of a category of the grid, by its position, and the glyph that draws it',
      requiredParams: {'index'},
      returns: {'status', 'icon', 'glyph'},
    ),
  );

  registry.register(
    'app.expectCategoryOrder',
    (params) async {
      final withinKey = params['withinKey'] as String? ?? 'categoryGrid';
      final first = params['first'] as String;
      final second = params['second'] as String;
      final deadline = DateTime.now().add(_amountTimeout);
      // the grid and the settings list reload after a change, wait for them
      while (true) {
        final icons = _categoryIconsAt(withinKey);
        final firstIndex = icons.indexOf(first);
        final secondIndex = icons.indexOf(second);
        if (firstIndex >= 0 && secondIndex >= 0 && firstIndex < secondIndex) {
          return {'status': 'ok', 'firstIndex': firstIndex, 'secondIndex': secondIndex};
        }
        if (DateTime.now().isAfter(deadline)) {
          throw StateError(
            'Expected $first before $second under $withinKey, the categories are in this order: ${icons.join(', ')}',
          );
        }
        await Future.delayed(_pollInterval);
      }
    },
    spec: const FannyActionSpec(
      description: 'Waits until a category comes before another in the grid, or in the category settings list',
      requiredParams: {'first', 'second'},
      returns: {'status', 'firstIndex', 'secondIndex'},
    ),
  );

  registry.register(
    'app.dragRangeSlider',
    _dragRangeSlider,
    spec: const FannyActionSpec(
      description: 'Drags a thumb of the range slider under a key until it reaches a value, with a real touch',
      requiredParams: {'key', 'thumb', 'value'},
      returns: {'status', 'start', 'end', 'min', 'max'},
    ),
  );

  registry.register(
    'app.searchDates',
    (params) async {
      final button = UiDriver.firstMatch({'key': 'searchDatesButton'});
      if (button == null || !button.mounted) {
        throw StateError('The search is not open');
      }
      final localizations = MaterialLocalizations.of(button);
      final today = DateUtils.dateOnly(DateTime.now());
      final yesterday = today.subtract(const Duration(days: 1));
      // the picker refuses a date before the oldest expense
      final bounds = await service.getSearchParameters(null);
      final oldest = DateUtils.dateOnly(DateTime.fromMillisecondsSinceEpoch(bounds.minDate ?? 0));
      if (yesterday.isBefore(oldest)) {
        throw StateError('No expense is older than today, the date picker has no day before today');
      }
      var weekBeforeYesterday = yesterday.subtract(const Duration(days: 7));
      if (weekBeforeYesterday.isBefore(oldest)) {
        weekBeforeYesterday = oldest;
      }
      return {
        'status': 'ok',
        'today': localizations.formatCompactDate(today),
        'yesterday': localizations.formatCompactDate(yesterday),
        'weekBeforeYesterday': localizations.formatCompactDate(weekBeforeYesterday),
      };
    },
    spec: const FannyActionSpec(
      description: 'Dates to type in the search date picker, as it reads them',
      returns: {'status', 'today', 'yesterday', 'weekBeforeYesterday'},
    ),
  );

  registry.register(
    'app.expectRecurringBreakdown',
    _expectRecurringBreakdown,
    spec: const FannyActionSpec(
      description: 'Waits until the recurring cost breakdown includes a new recurring expense',
      requiredParams: {'baseYearly', 'amount', 'recurrence'},
      returns: {'status', 'yearly', 'recurringPerYear', 'recurringPerMonth', 'recurringPerWeek', 'recurringPerDay'},
    ),
  );
}

/// Pops every route above the home route, and waits for the last one to finish closing: its exit transition covers
/// the app, and the next flow taps right after this returns.
Future<void> _popToHome(NavigatorState navigator) async {
  var closing = Duration.zero;
  navigator.popUntil((route) {
    if (route.isFirst) return true;
    if (route is TransitionRoute && route.reverseTransitionDuration > closing) {
      closing = route.reverseTransitionDuration;
    }
    return false;
  });
  if (closing > Duration.zero) {
    await Future.delayed(closing + const Duration(milliseconds: 100));
  }
}

/// The app's root navigator, found from the widget tree: resetToHome gets no context.
NavigatorState? _rootNavigator() {
  NavigatorState? navigator;
  void visit(Element element) {
    if (navigator != null) return;
    if (element is StatefulElement && element.state is NavigatorState) {
      navigator = element.state as NavigatorState;
      return;
    }
    element.visitChildren(visit);
  }

  final root = WidgetsBinding.instance.rootElement;
  if (root != null) visit(root);
  return navigator;
}

/// The icons of the categories under the widget with [key], in order: the grid's or the category settings list's.
List<String> _categoryIconsAt(String key) {
  final element = UiDriver.firstMatch({'key': key});
  final icons = <String>[];
  void visit(Element e) {
    final widget = e.widget;
    if (widget is CategoryGridItem) {
      icons.add(widget.category.icon ?? '');
    } else if (widget is CategoryEntry) {
      icons.add(widget.category.icon ?? '');
    } else {
      e.visitChildren(visit);
    }
  }

  if (element != null && element.mounted) {
    visit(element);
  }
  return icons;
}

var _nextPointer = 9000;

/// Drags the start or end thumb of the RangeSlider under key until it reaches value, with touch events, the way a
/// person would. It presses at the thumb's end of the slider and drags outward first: the thumb snaps to its bound and
/// the drag wins over the page swipe. Then it drags inward until the thumb reaches the value, so a value at or past
/// the bound resets the thumb.
Future<Map<String, dynamic>> _dragRangeSlider(Map<String, dynamic> params) async {
  final key = params['key'] as String;
  final isEnd = switch (params['thumb']) {
    'start' => false,
    'end' => true,
    final thumb => throw ArgumentError('thumb is start or end, not $thumb'),
  };
  final target = _toDouble(params['value']);

  RangeSlider slider() {
    final element = UiDriver.firstMatch({'key': key});
    final widget = element?.widget;
    if (element == null || !element.mounted || widget is! RangeSlider) {
      throw StateError('No range slider under key $key');
    }
    return widget;
  }

  double value() => isEnd ? slider().values.end : slider().values.start;
  bool reached() => isEnd ? value() <= target : value() >= target;

  slider();
  final box = UiDriver.firstMatch({'key': key})!.findRenderObject()! as RenderBox;
  final rect = box.localToGlobal(Offset.zero) & box.size;
  final y = rect.center.dy;
  var x = isEnd ? rect.right - 1 : rect.left + 1;
  final inward = isEnd ? -1.0 : 1.0;
  const step = 3.0;
  final pointer = _nextPointer++;
  final clock = Stopwatch()..start();

  Future<void> frame() async {
    await Future<void>.delayed(const Duration(milliseconds: 16));
    await WidgetsBinding.instance.endOfFrame;
  }

  Future<void> move(double dx) async {
    x += dx;
    GestureBinding.instance.handlePointerEvent(
      PointerMoveEvent(pointer: pointer, position: Offset(x, y), delta: Offset(dx, 0), timeStamp: clock.elapsed),
    );
    await frame();
  }

  GestureBinding.instance.handlePointerEvent(
    PointerDownEvent(pointer: pointer, position: Offset(x, y), timeStamp: clock.elapsed),
  );
  await frame();
  for (var i = 0; i < 10; i++) {
    await move(-inward * step);
  }
  while (!reached() && (isEnd ? x > rect.left : x < rect.right)) {
    await move(inward * step);
  }
  GestureBinding.instance.handlePointerEvent(
    PointerUpEvent(pointer: pointer, position: Offset(x, y), timeStamp: clock.elapsed),
  );
  await frame();

  final values = slider().values;
  if (!reached()) {
    throw StateError('The ${params['thumb']} thumb stopped at ${value()}, it did not reach $target');
  }
  return {'status': 'ok', 'start': values.start, 'end': values.end, 'min': slider().min, 'max': slider().max};
}

/// Checks the recurring cost breakdown after adding a recurring expense of [amount] repeating every [recurrence] (daily,
/// weekly, monthly or yearly) to recurring expenses costing [baseYearly] a year. The tiles are derived from the yearly
/// cost, each rounded to the cent, so they may be a cent off.
Future<Map<String, dynamic>> _expectRecurringBreakdown(Map<String, dynamic> params) async {
  final year = DateTime.now().year;
  final daysInYear = DateTime(year + 1).difference(DateTime(year)).inDays;
  final recurrence = params['recurrence'] as String;
  final timesAYear = switch (recurrence) {
    'daily' => daysInYear,
    'weekly' => 52,
    'monthly' => 12,
    'yearly' => 1,
    _ => throw ArgumentError('Unknown recurrence $recurrence'),
  };
  final yearly = _round(_toDouble(params['baseYearly'])) + _round(_toDouble(params['amount'])) * timesAYear;
  final expected = {
    'recurringPerYear': (cents: yearly, tolerance: 0),
    'recurringPerMonth': (cents: (yearly / 12).round(), tolerance: 1),
    'recurringPerWeek': (cents: (yearly / 52).round(), tolerance: 1),
    'recurringPerDay': (cents: (yearly / daysInYear).round(), tolerance: 1),
  };

  final deadline = DateTime.now().add(_amountTimeout);
  // the list reloads after a change, wait for it
  while (true) {
    final mismatches = <String>[];
    for (final MapEntry(key: key, value: (:cents, :tolerance)) in expected.entries) {
      final actual = _amountAt(key);
      if (actual == null || (_round(actual) - cents).abs() > tolerance) {
        mismatches.add('$key shows ${actual ?? 'nothing'}, expected ${cents / 100}');
      }
    }
    if (mismatches.isEmpty) {
      return {
        'status': 'ok',
        'yearly': yearly / 100,
        for (final MapEntry(:key, :value) in expected.entries) key: value.cents / 100,
      };
    }
    if (DateTime.now().isAfter(deadline)) {
      throw StateError(mismatches.join('\n'));
    }
    await Future.delayed(_pollInterval);
  }
}

/// The amount shown by the widget with [key], joining its texts (StylizedAmount splits the decimals off).
double? _amountAt(String key) {
  final element = UiDriver.firstMatch({'key': key});
  if (element == null || !element.mounted) {
    return null;
  }
  final buffer = StringBuffer();
  void visit(Element e) {
    final widget = e.widget;
    if (widget is Text) {
      buffer.write(widget.data ?? widget.textSpan?.toPlainText() ?? '');
    } else {
      e.visitChildren(visit);
    }
  }

  visit(element);
  try {
    return _amountFormat.parse(buffer.toString()).toDouble();
  } on FormatException {
    return null;
  }
}

/// How many Text widgets under the widget with [key] show exactly [text]. Fanny's own finders also count the widgets
/// wrapping a text, so they can't count list items.
int _textCountAt(String key, String text) {
  final element = UiDriver.firstMatch({'key': key});
  if (element == null || !element.mounted) {
    return 0;
  }
  var count = 0;
  void visit(Element e) {
    final widget = e.widget;
    if (widget is Text) {
      if ((widget.data ?? widget.textSpan?.toPlainText()) == text) {
        count++;
      }
    } else {
      e.visitChildren(visit);
    }
  }

  visit(element);
  return count;
}

double _toDouble(Object? value) => switch (value) {
  null => 0,
  num n => n.toDouble(),
  String s => double.parse(s),
  _ => throw ArgumentError('Not a number: $value'),
};

/// Rounded to cents, to compare amounts.
int _round(double amount) => (amount * 100).round();

/// Opens the Fanny flow runner.
void openFanny(BuildContext context) {
  Navigator.of(context, rootNavigator: true).push(
    MaterialPageRoute<void>(
      settings: const RouteSettings(name: fannyRouteName),
      builder: (_) => const FlowRunnerPage(),
    ),
  );
}
