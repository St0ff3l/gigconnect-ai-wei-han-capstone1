/// Money as the brand writes it (branding/guidelines.md §8): "RM" and the amount with no
/// space and two decimals, e.g. RM96.00. Amounts are integer sen (register §4).
String formatRm(int sen) {
  final ringgit = (sen ~/ 100).toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+$)'),
    (_) => ',',
  );
  return 'RM$ringgit.${(sen % 100).toString().padLeft(2, '0')}';
}

/// Reads what a poster types as a pay rate ("16", "16.5", "RM 16.50") into sen, or null.
int? parseRm(String text) {
  final cleaned = text.trim().toLowerCase().replaceAll('rm', '').trim();
  if (!RegExp(r'^\d{1,4}(\.\d{1,2})?$').hasMatch(cleaned)) return null;
  final parts = cleaned.split('.');
  final cents = parts.length == 2 ? parts[1].padRight(2, '0') : '00';
  return int.parse(parts[0]) * 100 + int.parse(cents);
}

/// Paid time for the "Hours" field: 360 minutes is "6", 390 is "6.5".
String formatHours(int minutes) =>
    minutes % 60 == 0 ? '${minutes ~/ 60}' : (minutes / 60).toString();

/// Reads "6" or "6.5" into minutes; null unless it is a whole or half hour.
int? parseHours(String text) {
  final hours = double.tryParse(text.trim());
  if (hours == null || hours <= 0) return null;
  final minutes = hours * 60;
  return minutes % 30 == 0 ? minutes.round() : null;
}
