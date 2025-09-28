import '../utils/constants.dart';

class Validators {
  // Email validation
  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'E-posta adresi gerekli';
    }

    String trimmedValue = value.trim();

    // Basic email regex pattern
    String pattern = r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$';
    RegExp regExp = RegExp(pattern);

    if (!regExp.hasMatch(trimmedValue)) {
      return AppConstants.errorInvalidEmail;
    }

    return null;
  }

  // Password validation
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Şifre gerekli';
    }

    if (value.length < 6) {
      return AppConstants.errorWeakPassword;
    }

    // Check for at least one letter and one number (optional, can be enabled)
    // if (!RegExp(r'^(?=.*[A-Za-z])(?=.*\d)').hasMatch(value)) {
    //   return 'Şifre en az bir harf ve bir rakam içermeli';
    // }

    return null;
  }

  // Confirm password validation
  static String? validateConfirmPassword(
      String? value, String? originalPassword) {
    if (value == null || value.isEmpty) {
      return 'Şifre tekrarı gerekli';
    }

    if (value != originalPassword) {
      return 'Şifreler eşleşmiyor';
    }

    return null;
  }

  // Name validation
  static String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Ad soyad gerekli';
    }

    String trimmedValue = value.trim();

    if (trimmedValue.length < 2) {
      return 'Ad en az 2 karakter olmalı';
    }

    if (trimmedValue.length > 50) {
      return 'Ad en fazla 50 karakter olabilir';
    }

    // Check for valid characters (letters, spaces, Turkish characters)
    String pattern = r'^[a-zA-ZçÇğĞıİöÖşŞüÜ\s]+$';
    RegExp regExp = RegExp(pattern);

    if (!regExp.hasMatch(trimmedValue)) {
      return 'Ad sadece harf ve boşluk içerebilir';
    }

    return null;
  }

  // Age validation
  static String? validateAge(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Yaş gerekli';
    }

    int? age = int.tryParse(value.trim());

    if (age == null) {
      return 'Geçerli bir yaş girin';
    }

    if (age < AppConstants.minAge || age > AppConstants.maxAge) {
      return 'Yaş ${AppConstants.minAge}-${AppConstants.maxAge} arasında olmalı';
    }

    return null;
  }

  // Height validation
  static String? validateHeight(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Boy gerekli';
    }

    double? height = double.tryParse(value.trim());

    if (height == null) {
      return 'Geçerli bir boy değeri girin';
    }

    if (height < AppConstants.minHeight || height > AppConstants.maxHeight) {
      return 'Boy ${AppConstants.minHeight}-${AppConstants.maxHeight} cm arasında olmalı';
    }

    return null;
  }

  // Weight validation
  static String? validateWeight(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Kilo gerekli';
    }

    double? weight = double.tryParse(value.trim());

    if (weight == null) {
      return 'Geçerli bir kilo değeri girin';
    }

    if (weight < AppConstants.minWeight || weight > AppConstants.maxWeight) {
      return 'Kilo ${AppConstants.minWeight}-${AppConstants.maxWeight} kg arasında olmalı';
    }

    return null;
  }

  // Food amount validation
  static String? validateFoodAmount(String? value,
      {double minAmount = 0.1, double maxAmount = 10000}) {
    if (value == null || value.trim().isEmpty) {
      return 'Miktar gerekli';
    }

    double? amount = double.tryParse(value.trim());

    if (amount == null) {
      return 'Geçerli bir miktar girin';
    }

    if (amount <= 0) {
      return 'Miktar sıfırdan büyük olmalı';
    }

    if (amount < minAmount || amount > maxAmount) {
      return 'Miktar $minAmount-$maxAmount arasında olmalı';
    }

    return null;
  }

  // Exercise duration validation
  static String? validateExerciseDuration(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Süre gerekli';
    }

    int? duration = int.tryParse(value.trim());

    if (duration == null) {
      return 'Geçerli bir süre girin';
    }

    if (duration <= 0) {
      return 'Süre sıfırdan büyük olmalı';
    }

    if (duration > 1440) {
      // 24 hours in minutes
      return 'Süre 24 saatten fazla olamaz';
    }

    return null;
  }

  // Calories burned validation
  static String? validateCaloriesBurned(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Yakılan kalori gerekli';
    }

    int? calories = int.tryParse(value.trim());

    if (calories == null) {
      return 'Geçerli bir kalori değeri girin';
    }

    if (calories <= 0) {
      return 'Yakılan kalori sıfırdan büyük olmalı';
    }

    if (calories > 5000) {
      return 'Yakılan kalori makul değerlerde olmalı';
    }

    return null;
  }

  // Weekly goal validation
  static String? validateWeeklyGoal(String? value, {double maxGoal = 1.0}) {
    if (value == null || value.trim().isEmpty) {
      return 'Haftalık hedef gerekli';
    }

    double? goal = double.tryParse(value.trim());

    if (goal == null) {
      return 'Geçerli bir hedef değeri girin';
    }

    if (goal <= 0) {
      return 'Hedef sıfırdan büyük olmalı';
    }

    if (goal > maxGoal) {
      return 'Sağlıklı kilo değişimi için haftalık hedef maksimum $maxGoal kg olmalı';
    }

    return null;
  }

  // Notes validation (optional field)
  static String? validateNotes(String? value, {int maxLength = 500}) {
    if (value == null || value.trim().isEmpty) {
      return null; // Notes are optional
    }

    if (value.trim().length > maxLength) {
      return 'Not maksimum $maxLength karakter olabilir';
    }

    return null;
  }

  // Generic number validation
  static String? validateNumber(
    String? value, {
    required String fieldName,
    double? min,
    double? max,
    bool allowDecimals = true,
    bool required = true,
  }) {
    if (value == null || value.trim().isEmpty) {
      return required ? '$fieldName gerekli' : null;
    }

    num? number;

    if (allowDecimals) {
      number = double.tryParse(value.trim());
    } else {
      number = int.tryParse(value.trim());
    }

    if (number == null) {
      return 'Geçerli bir sayı girin';
    }

    if (min != null && number < min) {
      return '$fieldName minimum $min olmalı';
    }

    if (max != null && number > max) {
      return '$fieldName maksimum $max olmalı';
    }

    return null;
  }

  // Phone number validation (optional for Turkish format)
  static String? validatePhoneNumber(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null; // Phone is optional in most cases
    }

    String trimmedValue = value
        .trim()
        .replaceAll(' ', '')
        .replaceAll('-', '')
        .replaceAll('(', '')
        .replaceAll(')', '');

    // Turkish phone number pattern: starts with +90 or 0, followed by 10 digits
    String pattern = r'^(\+90|0)?[5-9]\d{9}$';
    RegExp regExp = RegExp(pattern);

    if (!regExp.hasMatch(trimmedValue)) {
      return 'Geçerli bir telefon numarası girin';
    }

    return null;
  }

  // Date validation
  static String? validateDate(String? value,
      {DateTime? minDate, DateTime? maxDate}) {
    if (value == null || value.trim().isEmpty) {
      return 'Tarih gerekli';
    }

    try {
      DateTime date = DateTime.parse(value.trim());

      if (minDate != null && date.isBefore(minDate)) {
        return 'Tarih ${_formatDate(minDate)} tarihinden sonra olmalı';
      }

      if (maxDate != null && date.isAfter(maxDate)) {
        return 'Tarih ${_formatDate(maxDate)} tarihinden önce olmalı';
      }

      return null;
    } catch (e) {
      return 'Geçerli bir tarih girin';
    }
  }

  // URL validation
  static String? validateUrl(String? value, {bool required = false}) {
    if (value == null || value.trim().isEmpty) {
      return required ? 'URL gerekli' : null;
    }

    String trimmedValue = value.trim();

    try {
      Uri uri = Uri.parse(trimmedValue);
      if (!uri.hasScheme || (uri.scheme != 'http' && uri.scheme != 'https')) {
        return 'Geçerli bir URL girin (http:// veya https:// ile başlamalı)';
      }
      return null;
    } catch (e) {
      return 'Geçerli bir URL formatı girin';
    }
  }

  // Helper method to format date
  static String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';
  }

  // Validate target weight against current weight
  static String? validateTargetWeight(
      String? targetWeightStr, double? currentWeight, String goalType) {
    String? basicValidation = validateWeight(targetWeightStr);
    if (basicValidation != null) return basicValidation;

    double targetWeight = double.parse(targetWeightStr!);

    if (currentWeight == null) return null;

    // Additional validation based on goal type
    if (goalType.toLowerCase().contains('lose') ||
        goalType.toLowerCase().contains('ver')) {
      if (targetWeight >= currentWeight) {
        return 'Kilo vermek için hedef kilo mevcut kilodan az olmalı';
      }
    } else if (goalType.toLowerCase().contains('gain') ||
        goalType.toLowerCase().contains('al')) {
      if (targetWeight <= currentWeight) {
        return 'Kilo almak için hedef kilo mevcut kilodan fazla olmalı';
      }
    }

    // Check for extreme weight changes
    double weightDifference = (targetWeight - currentWeight).abs();
    double maxChange = currentWeight * 0.3; // Maximum 30% weight change

    if (weightDifference > maxChange) {
      return 'Hedef kilo mevcut kilonuzdan çok farklı. Daha makul bir hedef belirleyin.';
    }

    return null;
  }

  // Composite validation for user profile
  static Map<String, String?> validateUserProfile({
    required String? name,
    required String? email,
    required String? age,
    required String? height,
    required String? currentWeight,
    required String? targetWeight,
    required String goalType,
  }) {
    return {
      'name': validateName(name),
      'email': validateEmail(email),
      'age': validateAge(age),
      'height': validateHeight(height),
      'currentWeight': validateWeight(currentWeight),
      'targetWeight': validateTargetWeight(
        targetWeight,
        currentWeight != null ? double.tryParse(currentWeight) : null,
        goalType,
      ),
    };
  }
}
