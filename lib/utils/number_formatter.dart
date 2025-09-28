import 'package:intl/intl.dart';

class NumberFormatter {
  /// Sayıyı 1 ondalık basamakla formatlar (örn: 12.5)
  static String formatDecimal(double number, {int decimals = 1}) {
    return number.toStringAsFixed(decimals);
  }

  /// Sayıyı tam sayı olarak formatlar (örn: 12)
  static String formatInteger(double number) {
    return number.round().toString();
  }

  /// Kalori değerini formatlar
  static String formatCalorie(double calories) {
    if (calories >= 1000) {
      return '${(calories / 1000).toStringAsFixed(1)}k';
    }
    return calories.round().toString();
  }

  /// Kilo değerini formatlar (örn: 75.5 kg)
  static String formatWeight(double weight, {bool showUnit = true}) {
    String formatted = weight.toStringAsFixed(1);
    return showUnit ? '$formatted kg' : formatted;
  }

  /// Boy değerini formatlar (örn: 175 cm)
  static String formatHeight(double height, {bool showUnit = true}) {
    String formatted = height.round().toString();
    return showUnit ? '$formatted cm' : formatted;
  }

  /// Makro değerini formatlar (örn: 45g)
  static String formatMacro(double value, {bool showUnit = true}) {
    String formatted = value.round().toString();
    return showUnit ? '${formatted}g' : formatted;
  }

  /// Yüzde değerini formatlar (örn: %65)
  static String formatPercentage(double percentage) {
    return '${percentage.round()}%';
  }

  /// BMI değerini formatlar (örn: 23.5)
  static String formatBMI(double bmi) {
    return bmi.toStringAsFixed(1);
  }

  /// Büyük sayıları formatlar (1000 -> 1K, 1000000 -> 1M)
  static String formatLargeNumber(double number) {
    if (number >= 1000000) {
      return '${(number / 1000000).toStringAsFixed(1)}M';
    } else if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(1)}K';
    }
    return number.round().toString();
  }

  /// Türk lirası formatı (₺1.234,56)
  static String formatCurrency(double amount) {
    final formatter = NumberFormat.currency(
      locale: 'tr_TR',
      symbol: '₺',
      decimalDigits: 2,
    );
    return formatter.format(amount);
  }

  /// Su miktarını formatlar (ml/L)
  static String formatWater(double ml) {
    if (ml >= 1000) {
      return '${(ml / 1000).toStringAsFixed(1)}L';
    }
    return '${ml.round()}ml';
  }

  /// Süre formatı (dakika/saat)
  static String formatDuration(int minutes) {
    if (minutes >= 60) {
      int hours = minutes ~/ 60;
      int remainingMinutes = minutes % 60;
      if (remainingMinutes == 0) {
        return '${hours}sa';
      }
      return '${hours}sa ${remainingMinutes}dk';
    }
    return '${minutes}dk';
  }

  /// Mesafe formatı (m/km)
  static String formatDistance(double meters) {
    if (meters >= 1000) {
      return '${(meters / 1000).toStringAsFixed(1)}km';
    }
    return '${meters.round()}m';
  }
}
