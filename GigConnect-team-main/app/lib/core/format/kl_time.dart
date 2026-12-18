/// Dates and times as people in Malaysia read them. The API stores UTC (register §4);
/// every job is in Malaysia, so the app shows and reads Asia/Kuala_Lumpur time (UTC+8, no
/// daylight saving) whatever the phone's own time zone is.
abstract final class KlTime {
  static const _offset = Duration(hours: 8);
  static const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  /// A value whose fields (year … minute) read as the Kuala Lumpur wall clock.
  static DateTime wallClock(DateTime instant) => instant.toUtc().add(_offset);

  /// The instant of a Kuala Lumpur wall-clock date and time.
  static DateTime instant(int year, int month, int day, int hour, int minute) =>
      DateTime.utc(year, month, day, hour, minute).subtract(_offset);

  /// "Sat, 21 Nov 2026"
  static String date(DateTime instant) {
    final t = wallClock(instant);
    return '${_days[t.weekday - 1]}, ${t.day} ${_months[t.month - 1]} ${t.year}';
  }

  /// "8:00am"
  static String time(DateTime instant) {
    final t = wallClock(instant);
    return clock(t.hour, t.minute);
  }

  /// "8:00am" from a 24-hour hour and a minute.
  static String clock(int hour, int minute) {
    final h = hour % 12 == 0 ? 12 : hour % 12;
    return '$h:${minute.toString().padLeft(2, '0')}${hour < 12 ? 'am' : 'pm'}';
  }

  /// "Sat 21 Nov, 8am–2pm": a shift on a card.
  static String shift(DateTime start, DateTime end) {
    final s = wallClock(start);
    return '${_days[s.weekday - 1]} ${s.day} ${_months[s.month - 1]}, ${_short(start)}–${_short(end)}';
  }

  static String _short(DateTime instant) {
    final t = wallClock(instant);
    final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
    final minutes = t.minute == 0
        ? ''
        : ':${t.minute.toString().padLeft(2, '0')}';
    return '$h$minutes${t.hour < 12 ? 'am' : 'pm'}';
  }
}
