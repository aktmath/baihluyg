import 'package:intl/intl.dart';

/// Tarih işlemleri için yardımcı sınıf
class DateHelper {
  // Türkçe tarih formatları
  static final DateFormat _dayFormat = DateFormat('dd');
  static final DateFormat _monthFormat = DateFormat('MM');
  static final DateFormat _yearFormat = DateFormat('yyyy');
  static final DateFormat _dayNameFormat = DateFormat('EEEE', 'tr_TR');
  static final DateFormat _monthNameFormat = DateFormat('MMMM', 'tr_TR');
  static final DateFormat _shortDayNameFormat = DateFormat('EEE', 'tr_TR');
  static final DateFormat _shortMonthNameFormat = DateFormat('MMM', 'tr_TR');

  // Standart formatlar
  static final DateFormat _dateFormat = DateFormat('dd.MM.yyyy');
  static final DateFormat _timeFormat = DateFormat('HH:mm');
  static final DateFormat _dateTimeFormat = DateFormat('dd.MM.yyyy HH:mm');
  static final DateFormat _isoFormat = DateFormat('yyyy-MM-dd');

  /// Tarih formatı: "25.12.2024"
  static String formatDate(DateTime date) {
    return _dateFormat.format(date);
  }

  /// Saat formatı: "14:30"
  static String formatTime(DateTime date) {
    return _timeFormat.format(date);
  }

  /// Tarih ve saat formatı: "25.12.2024 14:30"
  static String formatDateTime(DateTime date) {
    return _dateTimeFormat.format(date);
  }

  /// Gün formatı: "25"
  static String formatDay(DateTime date) {
    return _dayFormat.format(date);
  }

  /// Ay formatı: "12"
  static String formatMonth(DateTime date) {
    return _monthFormat.format(date);
  }

  /// Yıl formatı: "2024"
  static String formatYear(DateTime date) {
    return _yearFormat.format(date);
  }

  /// ISO formatı: "2024-12-25"
  static String formatISO(DateTime date) {
    return _isoFormat.format(date);
  }

  /// Gün adı: "Pazartesi"
  static String formatDayName(DateTime date) {
    return _dayNameFormat.format(date);
  }

  /// Kısa gün adı: "Pzt"
  static String formatShortDayName(DateTime date) {
    return _shortDayNameFormat.format(date);
  }

  /// Ay adı: "Aralık"
  static String formatMonthName(DateTime date) {
    return _monthNameFormat.format(date);
  }

  /// Kısa ay adı: "Ara"
  static String formatShortMonthName(DateTime date) {
    return _shortMonthNameFormat.format(date);
  }

  /// Göreli tarih: "Bugün", "Dün", "2 gün önce"
  static String formatRelativeDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final inputDate = DateTime(date.year, date.month, date.day);

    final difference = today.difference(inputDate).inDays;

    if (difference == 0) {
      return 'Bugün';
    } else if (difference == 1) {
      return 'Dün';
    } else if (difference == -1) {
      return 'Yarın';
    } else if (difference > 1 && difference <= 7) {
      return '$difference gün önce';
    } else if (difference < -1 && difference >= -7) {
      return '${-difference} gün sonra';
    } else {
      return formatDate(date);
    }
  }

  /// Detaylı göreli tarih: "Bugün 14:30", "Dün 09:15"
  static String formatRelativeDateTime(DateTime date) {
    final relativeDate = formatRelativeDate(date);
    if (relativeDate == 'Bugün' ||
        relativeDate == 'Dün' ||
        relativeDate == 'Yarın') {
      return '$relativeDate ${formatTime(date)}';
    } else {
      return formatDateTime(date);
    }
  }

  /// Hafta başlangıcı (Pazartesi)
  static DateTime getWeekStart(DateTime date) {
    final weekday = date.weekday;
    return date.subtract(Duration(days: weekday - 1));
  }

  /// Hafta sonu (Pazar)
  static DateTime getWeekEnd(DateTime date) {
    final weekday = date.weekday;
    return date.add(Duration(days: 7 - weekday));
  }

  /// Ay başlangıcı
  static DateTime getMonthStart(DateTime date) {
    return DateTime(date.year, date.month, 1);
  }

  /// Ay sonu
  static DateTime getMonthEnd(DateTime date) {
    return DateTime(date.year, date.month + 1, 0);
  }

  /// Bugün mü kontrol eder
  static bool isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  /// Dün mü kontrol eder
  static bool isYesterday(DateTime date) {
    final yesterday = DateTime.now().subtract(Duration(days: 1));
    return date.year == yesterday.year &&
        date.month == yesterday.month &&
        date.day == yesterday.day;
  }

  /// Yarın mı kontrol eder
  static bool isTomorrow(DateTime date) {
    final tomorrow = DateTime.now().add(Duration(days: 1));
    return date.year == tomorrow.year &&
        date.month == tomorrow.month &&
        date.day == tomorrow.day;
  }

  /// Bu hafta mı kontrol eder
  static bool isThisWeek(DateTime date) {
    final now = DateTime.now();
    final weekStart = getWeekStart(now);
    final weekEnd = getWeekEnd(now);

    return date.isAfter(weekStart.subtract(Duration(days: 1))) &&
        date.isBefore(weekEnd.add(Duration(days: 1)));
  }

  /// Bu ay mı kontrol eder
  static bool isThisMonth(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year && date.month == now.month;
  }

  /// İki tarih arasındaki gün farkı
  static int daysBetween(DateTime from, DateTime to) {
    from = DateTime(from.year, from.month, from.day);
    to = DateTime(to.year, to.month, to.day);
    return to.difference(from).inDays;
  }

  /// İki tarih arasındaki hafta farkı
  static int weeksBetween(DateTime from, DateTime to) {
    return (daysBetween(from, to) / 7).ceil();
  }

  /// İki tarih arasındaki ay farkı
  static int monthsBetween(DateTime from, DateTime to) {
    return (to.year - from.year) * 12 + to.month - from.month;
  }

  /// Tarih aralığını string olarak döner: "1-7 Aralık 2024"
  static String formatDateRange(DateTime start, DateTime end) {
    if (start.year == end.year && start.month == end.month) {
      // Aynı ay
      if (start.day == end.day) {
        return formatDate(start);
      } else {
        return '${start.day}-${end.day} ${formatMonthName(start)} ${start.year}';
      }
    } else if (start.year == end.year) {
      // Aynı yıl, farklı ay
      return '${start.day} ${formatShortMonthName(start)} - ${end.day} ${formatShortMonthName(end)} ${start.year}';
    } else {
      // Farklı yıl
      return '${formatDate(start)} - ${formatDate(end)}';
    }
  }

  /// Hafta aralığını string olarak döner: "16-22 Aralık 2024"
  static String formatWeekRange(DateTime date) {
    final weekStart = getWeekStart(date);
    final weekEnd = getWeekEnd(date);
    return formatDateRange(weekStart, weekEnd);
  }

  /// Yaş hesaplar
  static int calculateAge(DateTime birthDate) {
    final now = DateTime.now();
    int age = now.year - birthDate.year;

    if (now.month < birthDate.month ||
        (now.month == birthDate.month && now.day < birthDate.day)) {
      age--;
    }

    return age;
  }

  /// String'den DateTime'a çevirme (dd.MM.yyyy formatı)
  static DateTime? parseDate(String dateString) {
    try {
      return _dateFormat.parse(dateString);
    } catch (e) {
      return null;
    }
  }

  /// String'den DateTime'a çevirme (ISO formatı)
  static DateTime? parseISODate(String dateString) {
    try {
      return DateTime.parse(dateString);
    } catch (e) {
      return null;
    }
  }

  /// Tarih geçerli mi kontrol eder
  static bool isValidDate(String dateString) {
    return parseDate(dateString) != null;
  }

  /// Süre formatları
  static String formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');

    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);

    if (hours > 0) {
      return '$hours:${twoDigits(minutes)}:${twoDigits(seconds)}';
    } else {
      return '${twoDigits(minutes)}:${twoDigits(seconds)}';
    }
  }

  /// İki zaman arasındaki süreyi hesaplar
  static Duration durationBetween(DateTime start, DateTime end) {
    return end.difference(start);
  }

  /// Zamanı kelimelerle ifade eder: "2 saat 30 dakika"
  static String formatDurationInWords(Duration duration) {
    final days = duration.inDays;
    final hours = duration.inHours.remainder(24);
    final minutes = duration.inMinutes.remainder(60);

    List<String> parts = [];

    if (days > 0) {
      parts.add('$days gün');
    }
    if (hours > 0) {
      parts.add('$hours saat');
    }
    if (minutes > 0) {
      parts.add('$minutes dakika');
    }

    if (parts.isEmpty) {
      return 'Şimdi';
    }

    return parts.join(' ');
  }

  /// Unix timestamp'den DateTime'a çevirme
  static DateTime fromTimestamp(int timestamp) {
    return DateTime.fromMillisecondsSinceEpoch(timestamp);
  }

  /// DateTime'dan Unix timestamp'e çevirme
  static int toTimestamp(DateTime date) {
    return date.millisecondsSinceEpoch;
  }

  /// UTC zamanını yerel zamana çevirir
  static DateTime toLocal(DateTime utcDate) {
    return utcDate.toLocal();
  }

  /// Yerel zamanı UTC'ye çevirir
  static DateTime toUTC(DateTime localDate) {
    return localDate.toUtc();
  }

  /// Tarih listesini sıralar
  static List<DateTime> sortDates(List<DateTime> dates,
      {bool descending = false}) {
    final sortedList = List<DateTime>.from(dates);
    sortedList.sort((a, b) => descending ? b.compareTo(a) : a.compareTo(b));
    return sortedList;
  }

  /// Benzersiz tarih listesi oluşturur (sadece gün bazında)
  static List<DateTime> getUniqueDates(List<DateTime> dates) {
    final Set<String> seen = {};
    return dates.where((date) {
      final key = formatISO(date);
      return seen.add(key);
    }).toList();
  }

  /// Belirli bir ayın kaç gün olduğunu döner
  static int getDaysInMonth(int year, int month) {
    return DateTime(year, month + 1, 0).day;
  }

  /// Artık yıl kontrol eder
  static bool isLeapYear(int year) {
    return (year % 4 == 0 && year % 100 != 0) || (year % 400 == 0);
  }
}
