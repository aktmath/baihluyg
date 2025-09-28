import 'package:flutter_dotenv/flutter_dotenv.dart';

/// API yapılandırma sınıfı
/// Tüm API anahtarları ve endpoint'leri güvenli şekilde yönetir
class ApiConfig {
  // ===== GEMINI AI API =====

  /// Gemini API anahtarını .env dosyasından güvenli şekilde alır
  static String get geminiApiKey {
    final key = dotenv.env['GEMINI_API_KEY'] ?? '';
    if (key.isEmpty) {
      throw Exception('GEMINI_API_KEY .env dosyasında bulunamadı!');
    }
    return key;
  }

  /// Gemini AI API base URL
  static const String geminiBaseUrl =
      'https://generativelanguage.googleapis.com';

  /// Gemini AI model versiyonu
  static const String geminiModel = 'gemini-1.5-flash-latest';

  /// Gemini AI tam endpoint URL'si
  static String get geminiEndpoint =>
      '$geminiBaseUrl/v1beta/models/$geminiModel:generateContent?key=$geminiApiKey';

  // ===== BESLENME API'LERİ =====

  /// Beslenme verilerini almak için kullanılabilecek ücretsiz API'ler
  static const String fdc_baseUrl = 'https://api.nal.usda.gov/fdc/v1';
  static const String nutrition_baseUrl =
      'https://api.edamam.com/api/nutrition-data/v2/nutrients';

  // ===== HTTP AYARLARI =====

  /// API isteklerinin zaman aşımı süresi (saniye)
  static const int timeoutDuration = 30;

  /// Maksimum yeniden deneme sayısı
  static const int maxRetries = 3;

  /// Rate limiting - dakikada maksimum istek sayısı
  static const int maxRequestsPerMinute = 60;

  // ===== GEMINI AI AYARLARI =====

  /// Gemini AI için maksimum token sayısı
  static const int maxTokens = 2048;

  /// AI yanıtlarının yaratıcılık seviyesi (0.0 - 1.0)
  static const double temperature = 0.7;

  /// AI yanıtlarının odaklanma seviyesi (0.0 - 1.0)
  static const double topP = 0.95;

  // ===== GÜVENLİK KONTROLLERI =====

  /// API anahtarının geçerli olup olmadığını kontrol eder
  static bool isGeminiKeyValid() {
    try {
      final key = geminiApiKey;
      return key.isNotEmpty && key.startsWith('AIza') && key.length > 30;
    } catch (e) {
      return false;
    }
  }

  /// Geliştirme modunda mı kontrolü
  static bool get isDebugMode {
    bool debugMode = false;
    assert(debugMode = true); // Debug modunda true olur
    return debugMode;
  }

  /// API istekleri için gerekli header'ları döndürür
  static Map<String, String> get geminiHeaders => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'User-Agent': 'BaihlSaglikliYasam/1.0',
      };

  // ===== BESLENME VERİSİ AYARLARI =====

  /// Varsayılan beslenme verileri (gram başına kalori)
  static const Map<String, Map<String, double>> defaultNutritionData = {
    // Temel besinler
    'pirinç': {'kalori': 1.30, 'protein': 0.026, 'karb': 0.28, 'yağ': 0.003},
    'bulgur': {'kalori': 3.42, 'protein': 0.12, 'karb': 0.76, 'yağ': 0.024},
    'makarna': {'kalori': 1.31, 'protein': 0.05, 'karb': 0.25, 'yağ': 0.011},
    'ekmek': {'kalori': 2.65, 'protein': 0.09, 'karb': 0.49, 'yağ': 0.032},

    // Et ürünleri
    'tavuk göğsü': {'kalori': 1.65, 'protein': 0.31, 'karb': 0.0, 'yağ': 0.036},
    'dana eti': {'kalori': 2.50, 'protein': 0.26, 'karb': 0.0, 'yağ': 0.15},
    'balık': {'kalori': 2.06, 'protein': 0.22, 'karb': 0.0, 'yağ': 0.12},

    // Süt ürünleri
    'süt': {'kalori': 0.42, 'protein': 0.034, 'karb': 0.05, 'yağ': 0.01},
    'yoğurt': {'kalori': 0.59, 'protein': 0.1, 'karb': 0.047, 'yağ': 0.032},
    'beyaz peynir': {
      'kalori': 2.64,
      'protein': 0.17,
      'karb': 0.04,
      'yağ': 0.21
    },

    // Sebzeler
    'domates': {'kalori': 0.18, 'protein': 0.009, 'karb': 0.039, 'yağ': 0.002},
    'salatalık': {
      'kalori': 0.16,
      'protein': 0.007,
      'karb': 0.036,
      'yağ': 0.001
    },
    'marul': {'kalori': 0.15, 'protein': 0.014, 'karb': 0.029, 'yağ': 0.002},

    // Meyveler
    'elma': {'kalori': 0.52, 'protein': 0.003, 'karb': 0.138, 'yağ': 0.002},
    'muz': {'kalori': 0.89, 'protein': 0.011, 'karb': 0.229, 'yağ': 0.003},
    'portakal': {'kalori': 0.47, 'protein': 0.009, 'karb': 0.118, 'yağ': 0.001},
  };

  // ===== HATALI DURUM YÖNETİMİ =====

  /// API hata mesajlarını kullanıcı dostu hale getirir
  static String getFriendlyErrorMessage(String error) {
    if (error.contains('network') || error.contains('connection')) {
      return 'İnternet bağlantısını kontrol edin';
    } else if (error.contains('timeout')) {
      return 'İstek zaman aşımına uğradı. Tekrar deneyin.';
    } else if (error.contains('API key') || error.contains('unauthorized')) {
      return 'API anahtarı sorunu. Lütfen ayarları kontrol edin.';
    } else if (error.contains('rate limit')) {
      return 'Çok fazla istek gönderildi. Biraz bekleyin.';
    } else {
      return 'Bir hata oluştu. Lütfen tekrar deneyin.';
    }
  }

  /// Geliştirici için detaylı log mesajı
  static void logError(String operation, String error) {
    if (isDebugMode) {
      print('🚨 API Error in $operation: $error');
    }
  }

  /// Başarılı işlemler için log
  static void logSuccess(String operation) {
    if (isDebugMode) {
      print('✅ API Success: $operation');
    }
  }

  // ===== PROMPTS VE ŞABLONLAR =====

  /// AI diyetisyen için sistem prompt'u
  static const String dietitianSystemPrompt = '''
Sen deneyimli ve güvenilir bir diyetisyensin. Kullanıcının beslenme verilerini analiz edip sağlıklı öneriler ver.

ÖNEMLİ KURALLAR:
1. Her zaman pozitif ve motive edici bir dil kullan
2. Kısa ve öz cümleler kur (maksimum 3-4 cümle)
3. Sağlık riski taşıyan önerilerde bulunma
4. Ekstrem diyet önerme
5. Kişiselleştirilmiş tavsiyeler ver

ANALIZ EDİLECEK ALANLAR:
- Kalori dengesi
- Makro besin dağılımı (protein, karb, yağ)
- Besin çeşitliliği
- Sağlıklı tercihler
- Eksiklikler ve fazlalıklar

ÇIKTI FORMATINI:
📊 Özet: [kısa değerlendirme]
💡 Öneri: [ana tavsiye]
🎯 Hedef: [bir sonraki adım]
''';

  /// Besin analizi için prompt şablonu
  static String getNutritionAnalysisPrompt({
    required int totalCalories,
    required int targetCalories,
    required double protein,
    required double carb,
    required double fat,
    required List<String> foods,
    required String goal, // 'kilo ver', 'kilo al', 'koru'
  }) {
    return '''
Bugünkü beslenme verilerim:
- Toplam Kalori: $totalCalories kcal (Hedef: $targetCalories kcal)
- Protein: ${protein.toStringAsFixed(1)}g
- Karbonhidrat: ${carb.toStringAsFixed(1)}g  
- Yağ: ${fat.toStringAsFixed(1)}g
- Tüketilen besinler: ${foods.join(', ')}
- Hedefim: $goal

Bu verileri analiz edip diyetisyen gözüyle değerlendirmen ve sağlıklı öneriler vermen gerekiyor.
''';
  }

  // ===== CACHE YÖNETİMİ =====

  /// API yanıtlarını cache'leme süresi (dakika)
  static const int cacheExpirationMinutes = 30;

  /// Beslenme verilerinin cache anahtarı
  static String getFoodCacheKey(String foodName) => 'nutrition_$foodName';

  /// AI yanıtlarının cache anahtarı
  static String getAICacheKey(String prompt) => 'ai_${prompt.hashCode}';

  // ===== OFFLINE MOD =====

  /// Offline modda kullanılacak varsayılan AI yanıtları
  static const List<String> offlineResponses = [
    '📊 Özet: Beslenmeniz genel olarak dengeli görünüyor.\n💡 Öneri: Su tüketiminizi artırın ve düzenli hareket edin.\n🎯 Hedef: Yarın da bu dengeyi korumaya çalışın.',
    '📊 Özet: Kalori hedefinize yakın bir tüketim gerçekleştirdiniz.\n💡 Öneri: Protein alımınızı biraz artırabilirsiniz.\n🎯 Hedef: Daha fazla sebze tüketmeye odaklanın.',
    '📊 Özet: Bugün aktif bir gün geçirmişsiniz.\n💡 Öneri: Egzersiz sonrası protein almayı unutmayın.\n🎯 Hedef: Uyku düzeninizi de kontrol altında tutun.',
  ];
}
