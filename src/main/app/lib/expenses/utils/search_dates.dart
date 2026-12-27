/// Date helpers for the expense search filter.
///
/// `showDateRangePicker` asserts `firstDate <= start <= end <= lastDate` and
/// throws otherwise, which silently prevents the calendar from opening. These
/// helpers keep the search date range valid.
library;

/// How far back the search filter looks by default.
const defaultSearchWindow = Duration(days: 7);

/// The default start date (epoch ms) for the search filter: [defaultSearchWindow]
/// before [maxDate], the newest date available. It is anchored on [maxDate]
/// rather than "now" so the start is never after the end when the newest
/// expense is older than the window. Never earlier than [boundsMinDate], the
/// oldest date available. Falls back to [now] when [maxDate] is unknown.
int defaultSearchMinDate({int? boundsMinDate, int? maxDate, DateTime? now}) {
  final anchor = maxDate ?? (now ?? DateTime.now()).millisecondsSinceEpoch;
  final minDate = anchor - defaultSearchWindow.inMilliseconds;
  if (boundsMinDate != null && minDate < boundsMinDate) {
    return boundsMinDate;
  }
  return minDate;
}

/// Clamps [start] and [end] into [firstDate]..[lastDate] and makes sure
/// start is not after end, so the result is always a valid initial range for
/// `showDateRangePicker`. Returned as a record because `DateTimeRange` itself
/// asserts start <= end.
({DateTime start, DateTime end}) clampSearchDateRange({
  required DateTime start,
  required DateTime end,
  required DateTime firstDate,
  required DateTime lastDate,
}) {
  DateTime clamp(DateTime d) => d.isBefore(firstDate) ? firstDate : (d.isAfter(lastDate) ? lastDate : d);

  var clampedStart = clamp(start);
  final clampedEnd = clamp(end);
  if (clampedStart.isAfter(clampedEnd)) {
    clampedStart = clampedEnd;
  }
  return (start: clampedStart, end: clampedEnd);
}
