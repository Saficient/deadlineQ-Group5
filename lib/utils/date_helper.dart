import 'package:intl/intl.dart';

class DateHelper {
  static String formatFull(DateTime dt) =>
      DateFormat('EEEE, d MMMM yyyy • hh:mm a').format(dt);

  static String formatShort(DateTime dt) =>
      DateFormat('d MMM yyyy').format(dt);

  static String formatTime(DateTime dt) =>
      DateFormat('hh:mm a').format(dt);

  static String formatRelative(DateTime dt) {
    final now = DateTime.now();
    final diff = dt.difference(now);

    if (diff.isNegative) {
      final overdue = now.difference(dt);
      if (overdue.inDays > 0) return 'Overdue by ${overdue.inDays}d';
      if (overdue.inHours > 0) return 'Overdue by ${overdue.inHours}h';
      return 'Just overdue';
    }

    if (diff.inDays == 0) {
      if (diff.inHours == 0) return 'Due in ${diff.inMinutes}m';
      return 'Due in ${diff.inHours}h ${diff.inMinutes.remainder(60)}m';
    }
    if (diff.inDays == 1) return 'Due tomorrow';
    if (diff.inDays <= 7) return 'Due in ${diff.inDays} days';
    return formatShort(dt);
  }

  static bool isOverdue(DateTime dt) => dt.isBefore(DateTime.now());

  static bool isDueToday(DateTime dt) {
    final now = DateTime.now();
    return dt.year == now.year && dt.month == now.month && dt.day == now.day;
  }

  static bool isDueSoon(DateTime dt) {
    final diff = dt.difference(DateTime.now());
    return !diff.isNegative && diff.inHours <= 24;
  }

  static DateTime nextRecurrence(DateTime current, String type) {
    switch (type) {
      case 'daily':
        return current.add(const Duration(days: 1));
      case 'weekly':
        return current.add(const Duration(days: 7));
      case 'monthly':
        return DateTime(current.year, current.month + 1, current.day,
            current.hour, current.minute);
      default:
        return current;
    }
  }
}
