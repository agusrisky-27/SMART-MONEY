import 'package:intl/intl.dart';

class DateHelper {
  static const List<String> indonesianMonths = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
  ];

  static String formatFull(DateTime date) {
    return '${date.day} ${indonesianMonths[date.month - 1]} ${date.year}';
  }

  static String formatShort(DateTime date) {
    final monthsShort = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
    return '${date.day} ${monthsShort[date.month - 1]} ${date.year}';
  }

  static String formatMonthYear(int month, int year) {
    return '${indonesianMonths[month - 1]} $year';
  }

  static String formatRelative(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final itemDate = DateTime(date.year, date.month, date.day);
    final timeStr = DateFormat('HH:mm').format(date);

    if (itemDate == today) {
      return 'Hari ini, $timeStr';
    } else if (itemDate == today.subtract(const Duration(days: 1))) {
      return 'Kemarin, $timeStr';
    } else {
      return '${formatShort(date)}, $timeStr';
    }
  }
}
