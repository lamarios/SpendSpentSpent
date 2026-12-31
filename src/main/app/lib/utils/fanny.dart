import 'dart:ui' as ui;

import 'package:fanny/fanny.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart' show RenderImage;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spend_spent_spent/add_expense_dialog/state/expense_file_management.dart';
import 'package:spend_spent_spent/categories/models/category.dart';
import 'package:spend_spent_spent/categories/views/components/category_entry.dart';
import 'package:spend_spent_spent/categories/views/components/category_grid_item.dart';
import 'package:spend_spent_spent/expenses/models/sss_file.dart';
import 'package:spend_spent_spent/expenses/views/components/expense.dart';
import 'package:spend_spent_spent/utils/views/components/expense_image.dart';
import 'package:spend_spent_spent/globals.dart';
import 'package:spend_spent_spent/icons.dart';
import 'package:spend_spent_spent/service.dart';
import 'package:stupid_simple_sheet/stupid_simple_sheet.dart';

/// Name of the route that hosts the Fanny flow runner.
const fannyRouteName = 'fanny';

const _amountTimeout = Duration(seconds: 10);
const _pollInterval = Duration(milliseconds: 200);
// pictures are downloaded and decoded, give them more time than an amount
const _imageTimeout = Duration(seconds: 20);

/// Size of the picture app.attachTestPicture uploads, to tell it apart from any other picture once displayed.
const _testPictureWidth = 64;
const _testPictureHeight = 48;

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
    'app.attachTestPicture',
    _attachTestPicture,
    spec: const FannyActionSpec(
      description:
          'Uploads a $_testPictureWidth×$_testPictureHeight picture from the open picture sheet, as if picked from '
          'the gallery',
      returns: {'status', 'fileId', 'count', 'width', 'height'},
    ),
  );

  registry.register(
    'app.expectExpenseImage',
    _expectExpenseImage,
    spec: const FannyActionSpec(
      description:
          'Waits until the first expense picture under a key, or in the row of the expense with a note, is downloaded '
          'and decoded',
      requiredParams: {'withinKey'},
      optionalParams: {'note', 'fileId', 'width', 'height'},
      returns: {'status', 'fileId', 'width', 'height'},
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

/// Stands in for the gallery picker, which Fanny can't drive: draws a picture and uploads it with the open picture
/// sheet's own upload, so it ends up in the sheet like a picked picture.
Future<Map<String, dynamic>> _attachTestPicture(Map<String, dynamic> params) async {
  final sheet = UiDriver.firstMatch({'key': 'expenseFilesSheet'});
  if (sheet == null || !sheet.mounted) {
    throw StateError('The picture sheet is not open');
  }
  final cubit = BlocProvider.of<ExpenseFileManagementCubit>(sheet);
  final before = cubit.state.files.map((f) => f.id).toSet();

  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  canvas.drawRect(
    Rect.fromLTWH(0, 0, _testPictureWidth.toDouble(), _testPictureHeight.toDouble()),
    Paint()..color = Colors.deepPurple,
  );
  canvas.drawCircle(
    Offset(_testPictureWidth / 2, _testPictureHeight / 2),
    _testPictureHeight / 3,
    Paint()..color = Colors.amber,
  );
  final image = await recorder.endRecording().toImage(_testPictureWidth, _testPictureHeight);
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();

  await cubit.uploadImage(
    // the server names the file after the upload's extension and can't serve a file without one. On Android and iOS
    // XFile takes its name from path and ignores name, which only the web reads
    XFile.fromData(png!.buffer.asUint8List(), path: 'fanny.png', name: 'fanny.png', mimeType: 'image/png'),
  );

  final added = cubit.state.files.where((f) => !before.contains(f.id)).firstOrNull;
  if (added == null) {
    throw StateError('The picture was uploaded but did not show up in the picture sheet');
  }
  return {
    'status': 'ok',
    'fileId': added.id,
    'count': cubit.state.files.length,
    'width': _testPictureWidth,
    'height': _testPictureHeight,
  };
}

/// Waits until a picture is displayed: downloaded and decoded, not the error icon or a spinner. It looks at the first
/// ExpenseImage under withinKey, or with note, in the row of the expense with that note. fileId, width and height,
/// when given, must match the picture shown.
Future<Map<String, dynamic>> _expectExpenseImage(Map<String, dynamic> params) async {
  final withinKey = params['withinKey'] as String;
  final note = params['note'] as String?;
  final fileId = params['fileId'] as String?;
  final width = params['width'] == null ? null : _toDouble(params['width']).toInt();
  final height = params['height'] == null ? null : _toDouble(params['height']).toInt();
  final where = note == null ? 'under $withinKey' : 'in the row of "$note" under $withinKey';

  final deadline = DateTime.now().add(_imageTimeout);
  var problem = 'no picture $where';
  while (true) {
    final picture = _pictureAt(withinKey, note);
    if (picture != null) {
      final (:file, :decoded, :failed) = picture;
      if (failed) {
        // the error widget won't recover by itself
        throw StateError('The picture $where failed to load (file ${file.id})');
      } else if (fileId != null && file.id != fileId) {
        problem = 'the picture $where is file ${file.id}, expected $fileId';
      } else if (decoded == null) {
        problem = 'the picture $where (file ${file.id}) is still loading';
      } else if ((width != null && decoded.width != width) || (height != null && decoded.height != height)) {
        problem = 'the picture $where is ${decoded.width}×${decoded.height}, expected ${width ?? '?'}×${height ?? '?'}';
      } else {
        return {'status': 'ok', 'fileId': file.id, 'width': decoded.width, 'height': decoded.height};
      }
    }
    if (DateTime.now().isAfter(deadline)) {
      throw StateError(problem);
    }
    await Future.delayed(_pollInterval);
  }
}

/// The first ExpenseImage under the widget with [key], or in the row of the expense with [note], with the decoded
/// image it paints, if any, and whether it shows its error widget.
({SssFile file, ui.Image? decoded, bool failed})? _pictureAt(String key, String? note) {
  final element = UiDriver.firstMatch({'key': key});
  if (element == null || !element.mounted) {
    return null;
  }

  Element? scope = element;
  if (note != null) {
    scope = null;
    void findRow(Element e) {
      if (scope != null) return;
      final widget = e.widget;
      if (widget is OneExpense && widget.expense.note == note) {
        scope = e;
      } else {
        e.visitChildren(findRow);
      }
    }

    findRow(element);
  }
  if (scope == null) {
    return null;
  }

  Element? imageElement;
  void findImage(Element e) {
    if (imageElement != null) return;
    if (e.widget is ExpenseImage) {
      imageElement = e;
    } else {
      e.visitChildren(findImage);
    }
  }

  findImage(scope!);
  if (imageElement == null) {
    return null;
  }

  ui.Image? decoded;
  var failed = false;
  void inspect(Element e) {
    final renderObject = e is RenderObjectElement ? e.renderObject : null;
    if (renderObject is RenderImage && renderObject.image != null) {
      decoded ??= renderObject.image;
    }
    final widget = e.widget;
    if (widget is Icon && widget.icon == Icons.error_outline) {
      failed = true;
    }
    e.visitChildren(inspect);
  }

  inspect(imageElement!);
  return (file: (imageElement!.widget as ExpenseImage).file, decoded: decoded, failed: failed);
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
