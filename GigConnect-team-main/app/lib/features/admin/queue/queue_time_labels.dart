import '../../../core/format/kl_time.dart';

/// "3 days", "1 day", "5 hours", "12 minutes": how long a case has waited.
String waitingLabel(Duration waiting) {
  if (waiting.inDays >= 1) return _count(waiting.inDays, 'day');
  if (waiting.inHours >= 1) return _count(waiting.inHours, 'hour');
  return _count(waiting.inMinutes < 1 ? 1 : waiting.inMinutes, 'minute');
}

String _count(int n, String unit) => '$n $unit${n == 1 ? '' : 's'}';

/// "Today, 10:42" for a decision made today in Kuala Lumpur, otherwise "16 Nov".
String decidedLabel(DateTime decidedAt, DateTime now) {
  final decided = KlTime.wallClock(decidedAt);
  final today = KlTime.wallClock(now);
  if (decided.year == today.year &&
      decided.month == today.month &&
      decided.day == today.day) {
    final hour = decided.hour.toString().padLeft(2, '0');
    final minute = decided.minute.toString().padLeft(2, '0');
    return 'Today, $hour:$minute';
  }
  return '${decided.day} ${_months[decided.month - 1]}';
}

const _months = [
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
