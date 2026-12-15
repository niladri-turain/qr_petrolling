class DateFormatter {
  DateFormatter._();

  /// 20:04 -> "8:04 PM"
  static String time(DateTime t) {
    final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m ${t.hour < 12 ? 'AM' : 'PM'}';
  }

  /// "8:00 PM – 10:00 PM"
  static String timeRange(DateTime? start, DateTime? end) {
    if (start == null || end == null) return '';
    return '${time(start)} – ${time(end)}';
  }

  /// Good morning / afternoon / evening, based on the current hour.
  static String greeting([DateTime? now]) {
    final h = (now ?? DateTime.now()).hour;
    if (h < 12) return 'Good morning,';
    if (h < 17) return 'Good afternoon,';
    return 'Good evening,';
  }

  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  /// "09 Dec"
  static String dayMonth(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')} ${_months[d.month - 1]}';

  /// "8:00–9:28 PM" (AM/PM written once when both times share it).
  static String compactRange(DateTime start, DateTime end) {
    final s = time(start);
    final e = time(end);
    final sameHalf = (start.hour < 12) == (end.hour < 12);
    return '${sameHalf ? s.substring(0, s.length - 3) : s}–$e';
  }

  /// Short countdown: "<1 min", "12 min", "1 h 05 min".
  static String countdown(Duration d) {
    if (d.isNegative || d.inMinutes < 1) return '<1 min';
    final h = d.inHours;
    final m = d.inMinutes % 60;
    if (h == 0) return '$m min';
    return '$h h ${m.toString().padLeft(2, '0')} min';
  }
}
