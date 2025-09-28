import 'package:flutter/material.dart';

/// Uygulama renkleri
class AppColors {
  // Ana renkler
  static const Color primary = Color(0xFF4CAF50); // Yeşil
  static const Color secondary = Color(0xFF2196F3); // Mavi
  static const Color accent = Color(0xFFFF9800); // Turuncu

  // Durum renkleri
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFF9800);
  static const Color error = Color(0xFFF44336);
  static const Color info = Color(0xFF2196F3);

  // Metin renkleri
  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF757575);
  static const Color textLight = Color(0xFFBDBDBD);

  // Arka plan renkleri
  static const Color background = Color(0xFFFAFAFA);
  static const Color surface = Colors.white;
  static const Color cardBackground = Colors.white;

  // Gri tonları
  static const Color lightGrey = Color(0xFFF5F5F5);
  static const Color mediumGrey = Color(0xFFE0E0E0);
  static const Color darkGrey = Color(0xFF424242);

  // Makro besin renkleri
  static const Color proteinColor = Color(0xFFE91E63); // Pembe
  static const Color carbColor = Color(0xFF2196F3); // Mavi
  static const Color fatColor = Color(0xFFFF9800); // Turuncu

  // BMI kategorisi renkleri
  static const Color bmiUnderweight = Color(0xFF2196F3); // Mavi
  static const Color bmiNormal = Color(0xFF4CAF50); // Yeşil
  static const Color bmiOverweight = Color(0xFFFF9800); // Turuncu
  static const Color bmiObese = Color(0xFFF44336); // Kırmızı
}

class AppConstants {
  // App Info
  static const String appName = 'Baihl Sağlıklı Yaşam';
  static const String appVersion = '1.0.0';

  // BMI Categories
  static const double bmiUnderweight = 18.5;
  static const double bmiNormal = 24.9;
  static const double bmiOverweight = 29.9;
  static const double bmiObese = 30.0;

  // Calorie Constants
  static const int caloriesPerKgFat = 7700; // 1 kg yağ = 7700 kalori
  static const double maxWeightChangePerWeek = 1.0; // Max 1kg/hafta

  // Activity Levels
  static const double sedentaryMultiplier = 1.2;
  static const double lightlyActiveMultiplier = 1.375;
  static const double moderatelyActiveMultiplier = 1.55;
  static const double veryActiveMultiplier = 1.725;

  // Macro Ratios (Default)
  static const double proteinRatio = 0.25; // %25
  static const double carbRatio = 0.45; // %45
  static const double fatRatio = 0.30; // %30

  // Calories per gram
  static const int proteinCaloriesPerGram = 4;
  static const int carbCaloriesPerGram = 4;
  static const int fatCaloriesPerGram = 9;

  // Data Retention
  static const int maxDaysToKeep = 7; // 7 günlük veri saklama

  // Validation
  static const int minAge = 13;
  static const int maxAge = 100;
  static const double minHeight = 100.0; // cm
  static const double maxHeight = 250.0; // cm
  static const double minWeight = 30.0; // kg
  static const double maxWeight = 300.0; // kg

  // Firebase Collections
  static const String usersCollection = 'users';
  static const String dailyLogsCollection = 'dailyLogs';
  static const String weightHistoryCollection = 'weightHistory';

  // Shared Preferences Keys
  static const String keyUserId = 'user_id';
  static const String keyUserEmail = 'user_email';
  static const String keyIsFirstTime = 'is_first_time';
  static const String keyLastWeightUpdate = 'last_weight_update';

  // Error Messages
  static const String errorGeneric = 'Bir hata oluştu. Lütfen tekrar deneyin.';
  static const String errorNetwork = 'İnternet bağlantınızı kontrol edin.';
  static const String errorInvalidEmail = 'Geçerli bir e-posta adresi girin.';
  static const String errorWeakPassword = 'Şifre en az 6 karakter olmalıdır.';
  static const String errorUserNotFound = 'Kullanıcı bulunamadı.';
  static const String errorWrongPassword = 'Hatalı şifre.';
  static const String errorEmailInUse = 'Bu e-posta adresi zaten kullanımda.';

  // Success Messages
  static const String successLogin = 'Başarıyla giriş yapıldı!';
  static const String successRegister = 'Hesap başarıyla oluşturuldu!';
  static const String successProfileUpdate = 'Profil güncellendi!';
  static const String successWeightAdded = 'Kilo kaydedildi!';
  static const String successDayCompleted = 'Günlük tamamlandı!';

  // Default Food Database (Temel yiyecekler - 100g bazında)
  static const Map<String, Map<String, dynamic>> defaultFoods = {
    'tavuk göğsü': {
      'calories': 165,
      'protein': 31.0,
      'carbs': 0.0,
      'fat': 3.6,
      'unit': 'gram'
    },
    'pirinç': {
      'calories': 130,
      'protein': 2.7,
      'carbs': 28.0,
      'fat': 0.3,
      'unit': 'gram'
    },
    'yumurta': {
      'calories': 155,
      'protein': 13.0,
      'carbs': 1.1,
      'fat': 11.0,
      'unit': 'adet',
      'serving_size': 60 // 1 adet = 60g
    },
    'ekmek': {
      'calories': 265,
      'protein': 9.0,
      'carbs': 49.0,
      'fat': 3.2,
      'unit': 'gram'
    },
    'süt': {
      'calories': 42,
      'protein': 3.4,
      'carbs': 5.0,
      'fat': 1.0,
      'unit': 'ml'
    },
    'elma': {
      'calories': 52,
      'protein': 0.3,
      'carbs': 14.0,
      'fat': 0.2,
      'unit': 'gram'
    },
    'muz': {
      'calories': 89,
      'protein': 1.1,
      'carbs': 23.0,
      'fat': 0.3,
      'unit': 'gram'
    },
    'domates': {
      'calories': 18,
      'protein': 0.9,
      'carbs': 3.9,
      'fat': 0.2,
      'unit': 'gram'
    },
    'salatalık': {
      'calories': 16,
      'protein': 0.7,
      'carbs': 4.0,
      'fat': 0.1,
      'unit': 'gram'
    },
    'zeytinyağı': {
      'calories': 884,
      'protein': 0.0,
      'carbs': 0.0,
      'fat': 100.0,
      'unit': 'ml'
    },
  };
}

class AppStrings {
  // Welcome Screen
  static const String welcomeTitle = 'Sağlıklı Yaşama\nHoşgeldin!';
  static const String welcomeSubtitle =
      'Beslenme takibi ve kalori hesaplama ile hedeflerinize ulaşın';
  static const String getStarted = 'Başlayalım';

  // Auth Screens
  static const String login = 'Giriş Yap';
  static const String register = 'Kayıt Ol';
  static const String email = 'E-posta';
  static const String password = 'Şifre';
  static const String name = 'Ad Soyad';
  static const String forgotPassword = 'Şifremi Unuttum';
  static const String dontHaveAccount = 'Hesabınız yok mu?';
  static const String alreadyHaveAccount = 'Zaten hesabınız var mı?';

  // Profile Setup
  static const String profileSetup = 'Profil Oluşturma';
  static const String age = 'Yaş';
  static const String height = 'Boy (cm)';
  static const String weight = 'Kilo (kg)';
  static const String gender = 'Cinsiyet';
  static const String male = 'Erkek';
  static const String female = 'Kadın';
  static const String activityLevel = 'Aktivite Seviyesi';
  static const String sedentary = 'Az Hareketli';
  static const String lightlyActive = 'Hafif Aktif';
  static const String moderatelyActive = 'Orta Aktif';
  static const String veryActive = 'Çok Aktif';

  // Goals
  static const String goalSetting = 'Hedef Belirleme';
  static const String loseWeight = 'Kilo Vermek';
  static const String gainWeight = 'Kilo Almak';
  static const String maintainWeight = 'Kilomu Korumak';
  static const String weeklyGoal = 'Haftalık Hedef';

  // Home Screen
  static const String todaysDiary = 'Bugünün Günlüğü';
  static const String breakfast = 'Kahvaltı';
  static const String lunch = 'Öğle Yemeği';
  static const String dinner = 'Akşam Yemeği';
  static const String snacks = 'Atıştırmalıklar';
  static const String exercise = 'Egzersiz';
  static const String addFood = 'Yiyecek Ekle';
  static const String completeDay = 'Günü Tamamla';

  // Nutrition
  static const String calories = 'Kalori';
  static const String protein = 'Protein';
  static const String carbs = 'Karbonhidrat';
  static const String fat = 'Yağ';
  static const String remaining = 'Kalan';
  static const String consumed = 'Tüketilen';
  static const String goal = 'Hedef';
}

/// UI boyutları ve spacing'ler
class AppSizes {
  // Padding values
  static const double paddingXS = 4.0;
  static const double paddingS = 8.0;
  static const double paddingM = 16.0;
  static const double paddingL = 24.0;
  static const double paddingXL = 32.0;

  // Border radius
  static const double radiusS = 8.0;
  static const double radiusM = 12.0;
  static const double radiusL = 16.0;
  static const double radiusXL = 24.0;

  // Icon sizes
  static const double iconS = 16.0;
  static const double iconM = 24.0;
  static const double iconL = 32.0;
  static const double iconXL = 48.0;

  // Button heights
  static const double buttonHeightS = 32.0;
  static const double buttonHeightM = 48.0;
  static const double buttonHeightL = 56.0;
}
