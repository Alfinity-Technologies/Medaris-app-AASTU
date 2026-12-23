import 'package:intl/intl.dart';

String get _locale => Intl.defaultLocale ?? 'en';

String _weekdayShort(int weekday) =>
    DateFormat('EEE', _locale).dateSymbols.SHORTWEEKDAYS[weekday % 7];

String _monthShort(int month) =>
    DateFormat('MMM', _locale).dateSymbols.SHORTMONTHS[month - 1];

String _two(int value) => value.toString().padLeft(2, '0');

/// Parses an ISO-8601 timestamp as local time. Dates without a timezone are
/// treated as local.
DateTime? parseDate(Object? value) {
  if (value == null) return null;
  final text = value.toString();
  if (text.isEmpty) return null;
  final parsed = DateTime.tryParse(text);
  if (parsed == null) return null;
  return text.endsWith('Z') || text.contains('+') ? parsed.toLocal() : parsed;
}

/// Parses a date-only value (backend `@db.Date`) keeping the calendar day in
/// UTC so timezone offsets never shift it.
DateTime parseDateOnly(Object? value) {
  final parsed = DateTime.tryParse(value?.toString() ?? '') ?? DateTime.now();
  return DateTime.utc(parsed.year, parsed.month, parsed.day);
}

/// Formats a time-of-day field (`@db.Time`, stored as UTC) without applying the
/// device timezone.
String formatClock(DateTime value) {
  final utc = value.toUtc();
  return '${_two(utc.hour)}:${_two(utc.minute)}';
}

String formatTimeRange(DateTime start, DateTime end) =>
    '${formatClock(start)}–${formatClock(end)}';

/// Formats a real timestamp in the device timezone.
String formatLocalClock(DateTime value) {
  final local = value.toLocal();
  return '${_two(local.hour)}:${_two(local.minute)}';
}

String formatLocalTimeRange(DateTime start, DateTime end) =>
    '${formatLocalClock(start)}–${formatLocalClock(end)}';

String formatDate(DateTime value) {
  final local = value.toLocal();
  return '${_weekdayShort(local.weekday)}, ${local.day} ${_monthShort(local.month)} ${local.year}';
}

String formatDateOnly(DateTime value) =>
    '${_weekdayShort(value.weekday)}, ${value.day} ${_monthShort(value.month)} ${value.year}';

String formatShortDate(DateTime value) {
  final local = value.toLocal();
  return '${local.day} ${_monthShort(local.month)}';
}

String formatWeekdayShort(DateTime value) => _weekdayShort(value.weekday);

String formatMonthShort(int month) => _monthShort(month);

String formatFileSize(int bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(0)} KB';
  return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
}

String formatDuration(int? seconds) {
  if (seconds == null || seconds <= 0) return '';
  final minutes = seconds ~/ 60;
  final remainder = seconds % 60;
  return '${_two(minutes)}:${_two(remainder)}';
}
