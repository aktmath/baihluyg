import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../models/user_model.dart';
import '../models/ai_suggestion_model.dart';

class AIService {
  static late GenerativeModel _model;
  static bool _initialized = false;

  // Initialize the AI service with API key
  static Future<void> initialize() async {
    if (_initialized) return;

    try {
      String apiKey = dotenv.env['GEMINI_API_KEY'] ?? '';
      if (apiKey.isEmpty) {
        throw Exception('Gemini API key bulunamadı');
      }

      _model = GenerativeModel(
        model: 'gemini-1.5-flash',
        apiKey: apiKey,
        generationConfig: GenerationConfig(
          temperature: 0.7,
          topK: 40,
          topP: 0.95,
          maxOutputTokens: 1000,
        ),
        safetySettings: [
          SafetySetting(HarmCategory.harassment, HarmBlockThreshold.medium),
          SafetySetting(HarmCategory.hateSpeech, HarmBlockThreshold.medium),
          SafetySetting(
              HarmCategory.sexuallyExplicit, HarmBlockThreshold.medium),
          SafetySetting(
              HarmCategory.dangerousContent, HarmBlockThreshold.medium),
        ],
      );

      _initialized = true;
    } catch (e) {
      print('AI Service initialization error: $e');
      rethrow;
    }
  }

  // Generate daily nutrition analysis and suggestions
  static Future<AISuggestionModel> generateDailySummary({
    required UserModel user,
    required int consumedCalories,
    required int targetCalories,
    required double consumedProtein,
    required double targetProtein,
    required double consumedCarbs,
    required double targetCarbs,
    required double consumedFat,
    required double targetFat,
    required int exerciseCalories,
  }) async {
    if (!_initialized) {
      await initialize();
    }

    try {
      // Calculate percentages and metrics
      double caloriePercentage =
          targetCalories > 0 ? (consumedCalories / targetCalories) * 100 : 0;
      double proteinPercentage =
          targetProtein > 0 ? (consumedProtein / targetProtein) * 100 : 0;
      double carbsPercentage =
          targetCarbs > 0 ? (consumedCarbs / targetCarbs) * 100 : 0;
      double fatPercentage =
          targetFat > 0 ? (consumedFat / targetFat) * 100 : 0;

      int netCalories = consumedCalories - exerciseCalories;
      int calorieBalance = netCalories - targetCalories;

      String prompt = _buildNutritionPrompt(
        user: user,
        caloriePercentage: caloriePercentage,
        proteinPercentage: proteinPercentage,
        carbsPercentage: carbsPercentage,
        fatPercentage: fatPercentage,
        calorieBalance: calorieBalance,
        consumedCalories: consumedCalories,
        targetCalories: targetCalories,
        exerciseCalories: exerciseCalories,
      );

      final content = [Content.text(prompt)];
      final response = await _model.generateContent(content);

      if (response.text == null || response.text!.isEmpty) {
        throw Exception('AI\'dan yanıt alınamadı');
      }

      return _parseAIResponse(response.text!, calorieBalance, user);
    } catch (e) {
      print('AI Service error: $e');
      return _createFallbackResponse(user, 0);
    }
  }

  // Generate food suggestions based on missing macros
  static Future<List<String>> generateFoodSuggestions({
    required double missingProtein,
    required double missingCarbs,
    required double missingFat,
    required int missingCalories,
    required String mealType,
  }) async {
    if (!_initialized) {
      await initialize();
    }

    try {
      String prompt = '''
Türkçe olarak, $mealType öğünü için besin önerisi yap.

Eksik makrolar:
- Protein: ${missingProtein.toStringAsFixed(1)}g
- Karbonhidrat: ${missingCarbs.toStringAsFixed(1)}g  
- Yağ: ${missingFat.toStringAsFixed(1)}g
- Toplam kalori: ${missingCalories}kcal

Lütfen 5 pratik yiyecek önerisi yap. Her öneri için:
- Yiyecek adı
- Tahmini miktar (gram/adet)
- Neden iyi olduğunu kısaca açıkla

Sağlıklı, ulaşılabilir ve Türk mutfağına uygun öneriler ver.
Aşırı kısıtlayıcı olmayan, dengeli beslenmeyi destekleyecek öneriler yap.
''';

      final content = [Content.text(prompt)];
      final response = await _model.generateContent(content);

      if (response.text != null && response.text!.isNotEmpty) {
        return _parseFoodSuggestions(response.text!);
      }

      return _getFallbackFoodSuggestions(mealType);
    } catch (e) {
      print('AI Food Suggestions error: $e');
      return _getFallbackFoodSuggestions(mealType);
    }
  }

  // Generate personalized weight prediction
  static Future<String> generateWeightPrediction({
    required UserModel user,
    required int averageDailyCalorieBalance,
    required int days,
  }) async {
    if (!_initialized) {
      await initialize();
    }

    try {
      double predictedWeightChange =
          (averageDailyCalorieBalance * days) / 7700.0; // 7700 cal = 1kg
      double predictedWeight = user.currentWeight + predictedWeightChange;

      String prompt = '''
Kişisel bilgiler:
- Mevcut kilo: ${user.currentWeight}kg
- Hedef kilo: ${user.targetWeight}kg
- Yaş: ${user.age}, Cinsiyet: ${user.gender == Gender.male ? 'Erkek' : 'Kadın'}
- Günlük ortalama kalori dengesi: $averageDailyCalorieBalance kcal

Bu tempoda $days günde tahmini kilo: ${predictedWeight.toStringAsFixed(1)}kg olacak.

Türkçe olarak:
1. Bu sonucu değerlendir (sağlıklı mı, hızlı mı, yavaş mı?)
2. Hedef kiloya ulaşma süresi tahmini ver
3. Motivasyonel ve sağlıklı bir yorum yap
4. Gerekirse öneriler sun

Dengeli ve sabırlı yaklaşımı teşvik et. Aşırı hızlı kilo değişiminden kaçındır.
Maximum 150 kelime ile yanıtla.
''';

      final content = [Content.text(prompt)];
      final response = await _model.generateContent(content);

      return response.text ??
          _getFallbackWeightPrediction(predictedWeight, user.targetWeight);
    } catch (e) {
      print('AI Weight Prediction error: $e');
      return _getFallbackWeightPrediction(
          user.currentWeight, user.targetWeight);
    }
  }

  // Build comprehensive nutrition analysis prompt
  static String _buildNutritionPrompt({
    required UserModel user,
    required double caloriePercentage,
    required double proteinPercentage,
    required double carbsPercentage,
    required double fatPercentage,
    required int calorieBalance,
    required int consumedCalories,
    required int targetCalories,
    required int exerciseCalories,
  }) {
    String goalText = user.goalType == GoalType.loseWeight
        ? 'kilo vermek'
        : user.goalType == GoalType.gainWeight
            ? 'kilo almak'
            : 'kilomu korumak';

    return '''
Sen profesyonel bir diyetisyensin. Türkçe olarak günlük beslenme analizi yap.

KİŞİSEL BİLGİLER:
- ${user.age} yaşında, ${user.gender == Gender.male ? 'erkek' : 'kadın'}
- Boy: ${user.height}cm, Mevcut kilo: ${user.currentWeight}kg
- Hedef: $goalText (hedef kilo: ${user.targetWeight}kg)
- Aktivite: ${user.activityLevelDisplayName}

GÜNLÜK BESİN ALIMI:
- Kalori: $consumedCalories/$targetCalories kcal (%${caloriePercentage.toStringAsFixed(0)})
- Protein: ${proteinPercentage.toStringAsFixed(0)}% hedefin
- Karbonhidrat: ${carbsPercentage.toStringAsFixed(0)}% hedefin  
- Yağ: ${fatPercentage.toStringAsFixed(0)}% hedefin
- Egzersiz: -${exerciseCalories} kcal
- Kalori dengesi: ${calorieBalance > 0 ? '+' : ''}$calorieBalance kcal

GÖREVLER:
1. Genel değerlendirme yap (başarılı/orta/geliştirilmeli)
2. En önemli eksik veya fazla makroları belirt
3. Yarın için 2-3 pratik öneri ver
4. Motivasyonel kapanış yap

Dengeli beslenmeyi teşvik et. Aşırı kısıtlama yapma. Pozitif ve destekleyici ol.
Türk yemek kültürüne uygun öneriler ver.
Maximum 200 kelime ile yanıtla.
''';
  }

  // Parse AI response into structured model
  static AISuggestionModel _parseAIResponse(
      String response, int calorieBalance, UserModel user) {
    // Simple parsing - in production, you might want more sophisticated parsing
    List<String> lines =
        response.split('\n').where((line) => line.trim().isNotEmpty).toList();

    String overallAssessment =
        lines.isNotEmpty ? lines[0] : 'Değerlendirme yapılamadı';
    List<String> suggestions = lines.length > 1
        ? lines.skip(1).take(3).toList()
        : ['Yarın daha dengeli beslenmeye odaklanın'];

    // Determine rating based on calorie balance and content analysis
    AssessmentRating rating;
    if (response.toLowerCase().contains('başarılı') ||
        response.toLowerCase().contains('harika')) {
      rating = AssessmentRating.excellent;
    } else if (response.toLowerCase().contains('orta') ||
        response.toLowerCase().contains('iyi')) {
      rating = AssessmentRating.good;
    } else {
      rating = AssessmentRating.needsImprovement;
    }

    return AISuggestionModel(
      overallAssessment: overallAssessment,
      suggestions: suggestions,
      rating: rating,
      calorieBalance: calorieBalance,
      generatedAt: DateTime.now(),
      fullResponse: response,
    );
  }

  // Parse food suggestions from AI response
  static List<String> _parseFoodSuggestions(String response) {
    List<String> suggestions = [];
    List<String> lines = response.split('\n');

    for (String line in lines) {
      line = line.trim();
      if (line.isNotEmpty &&
          (line.contains('g ') ||
              line.contains('adet') ||
              line.contains('porsiyon'))) {
        suggestions.add(line);
      }
    }

    return suggestions.take(5).toList();
  }

  // Fallback response when AI fails
  static AISuggestionModel _createFallbackResponse(
      UserModel user, int calorieBalance) {
    String assessment;
    AssessmentRating rating;
    List<String> suggestions;

    if (calorieBalance.abs() <= 100) {
      assessment =
          'Bugün kalori hedefinize çok yakın bir beslenme gerçekleştirdiniz. Tebrikler!';
      rating = AssessmentRating.excellent;
      suggestions = [
        'Bu dengeli beslenme alışkanlığınızı sürdürmeye devam edin',
        'Makro besinlerin dengesine de dikkat etmeyi unutmayın',
        'Düzenli egzersizi de ihmal etmeyin'
      ];
    } else if (calorieBalance > 100) {
      assessment =
          'Bugün hedef kalorinizi biraz aştınız. Endişelenmeyin, zaman zaman olabilir.';
      rating = AssessmentRating.good;
      suggestions = [
        'Yarın porsiyon kontrolüne daha dikkat edin',
        'Sebze ağırlıklı yemekler tercih edin',
        'Bol su için ve yürüyüş yapmayı unutmayın'
      ];
    } else {
      assessment =
          'Bugün hedef kalorinizin altında kaldınız. Eksik kalorileri sağlıklı yiyeceklerle tamamlayın.';
      rating = AssessmentRating.needsImprovement;
      suggestions = [
        'Protein içeriği yüksek atıştırmalıklar ekleyin',
        'Öğünlerinizi kaçırmamaya özen gösterin',
        'Sağlıklı yağ kaynaklarını (fındık, avokado) diyetinize ekleyin'
      ];
    }

    return AISuggestionModel(
      overallAssessment: assessment,
      suggestions: suggestions,
      rating: rating,
      calorieBalance: calorieBalance,
      generatedAt: DateTime.now(),
      fullResponse: assessment + '\n\n' + suggestions.join('\n'),
    );
  }

  // Fallback food suggestions
  static List<String> _getFallbackFoodSuggestions(String mealType) {
    Map<String, List<String>> suggestions = {
      'breakfast': [
        'Yumurta ve sebzeli omlet (2 yumurta, domates, biber)',
        'Yulaf ezmesi ve muz (1 porsiyon + 1 orta boy muz)',
        'Tam tahıllı ekmek ve peynir (2 dilim + beyaz peynir)',
        'Yoğurt ve ceviz (1 kase yoğurt + 30g ceviz)',
        'Avokadolu tam tahıl tost (1 dilim ekmek + yarım avokado)'
      ],
      'lunch': [
        'Izgara tavuk ve pilav (150g tavuk + 1 porsiyon pilav)',
        'Balık ve sebze (200g balık + mevsim salatası)',
        'Mercimek çorbası ve ekmek (1 kase + 1 dilim ekmek)',
        'Tavuklu salata (100g tavuk + yeşillik + zeytinyağı)',
        'Sebzeli makarna (1 porsiyon + karışık sebze)'
      ],
      'dinner': [
        'Izgara köfte ve sebze (150g köfte + haşlanmış sebze)',
        'Balık ve salata (180g balık + mevsim salatası)',
        'Tavuk sote (150g tavuk + sebzeli)',
        'Sebze yemeği ve bulgur (1 porsiyon + bulgur pilavı)',
        'Omlet ve salata (2 yumurtalı omlet + yeşil salata)'
      ],
      'snacks': [
        'Meyve ve fındık (1 elma + 20g fındık)',
        'Yoğurt (1 kase süzme yoğurt)',
        'Tam tahıllı kraker ve peynir (5 adet + peynir)',
        'Smoothie (muz + süt + yulaf)',
        'Çiğ sebze ve humus (havuç + 2 yemek kaşığı humus)'
      ],
    };

    return suggestions[mealType] ?? suggestions['snacks']!;
  }

  // Fallback weight prediction
  static String _getFallbackWeightPrediction(
      double predictedWeight, double targetWeight) {
    double difference = (predictedWeight - targetWeight).abs();

    if (difference < 0.5) {
      return 'Bu tempoda hedef kilonuza çok yakınsınız! Mevcut beslenme düzeninizi koruyarak hedefize ulaşabilirsiniz.';
    } else if (predictedWeight > targetWeight) {
      return 'Hedef kilonun üzerinde olacaksınız. Porsiyon kontrolü ve hafif egzersiz ile dengeyi sağlayabilirsiniz.';
    } else {
      return 'Hedef kilonun altında kalacaksınız. Sağlıklı kilo alımı için protein ve kalori alımınızı artırabilirsiniz.';
    }
  }
}
