import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/daily_log_model.dart';
import '../utils/constants.dart';

/// Günlük beslenme ve egzersiz kayıtlarını yöneten servis
class DailyLogService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Mevcut kullanıcının ID'sini alır
  String? get _currentUserId => _auth.currentUser?.uid;

  /// Belirli bir tarih için günlük log'u getirir
  Future<DailyLog?> getDailyLog(DateTime date) async {
    try {
      if (_currentUserId == null) throw Exception('Kullanıcı giriş yapmamış');

      String dateKey = _formatDateKey(date);

      DocumentSnapshot doc = await _firestore
          .collection(AppConstants.usersCollection)
          .doc(_currentUserId)
          .collection(AppConstants.dailyLogsCollection)
          .doc(dateKey)
          .get();

      if (doc.exists) {
        return DailyLog.fromFirestore(doc);
      } else {
        // Boş günlük log oluştur
        return DailyLog.empty(
          userId: _currentUserId!,
          date: date,
        );
      }
    } catch (e) {
      print('DailyLogService.getDailyLog error: $e');
      return null;
    }
  }

  /// Günlük log'u kaydeder
  Future<bool> saveDailyLog(DailyLog dailyLog) async {
    try {
      if (_currentUserId == null) throw Exception('Kullanıcı giriş yapmamış');

      String dateKey = _formatDateKey(dailyLog.date);

      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(_currentUserId)
          .collection(AppConstants.dailyLogsCollection)
          .doc(dateKey)
          .set(dailyLog.toFirestore());

      return true;
    } catch (e) {
      print('DailyLogService.saveDailyLog error: $e');
      return false;
    }
  }

  /// Öğüne yiyecek ekler
  Future<bool> addFoodToMeal(
      DateTime date, String mealType, FoodItem food) async {
    try {
      DailyLog? dailyLog = await getDailyLog(date);
      if (dailyLog == null) return false;

      // Mevcut öğünü bul veya oluştur
      Meal? existingMeal = dailyLog.meals
          .cast<Meal?>()
          .firstWhere((meal) => meal?.name == mealType, orElse: () => null);

      if (existingMeal != null) {
        // Mevcut öğüne yiyecek ekle
        Meal updatedMeal = existingMeal.addFood(food);
        List<Meal> updatedMeals = dailyLog.meals
            .map((meal) => meal.name == mealType ? updatedMeal : meal)
            .toList();

        DailyLog updatedLog = dailyLog.copyWith(meals: updatedMeals);
        updatedLog = _recalculateTotals(updatedLog);
        return await saveDailyLog(updatedLog);
      } else {
        // Yeni öğün oluştur
        Meal newMeal = Meal.empty(mealType).addFood(food);
        List<Meal> updatedMeals = List.from(dailyLog.meals)..add(newMeal);

        DailyLog updatedLog = dailyLog.copyWith(meals: updatedMeals);
        updatedLog = _recalculateTotals(updatedLog);
        return await saveDailyLog(updatedLog);
      }
    } catch (e) {
      print('DailyLogService.addFoodToMeal error: $e');
      return false;
    }
  }

  /// Öğünden yiyecek çıkarır
  Future<bool> removeFoodFromMeal(
      DateTime date, String mealType, String foodId) async {
    try {
      DailyLog? dailyLog = await getDailyLog(date);
      if (dailyLog == null) return false;

      List<Meal> updatedMeals = dailyLog.meals.map((meal) {
        if (meal.name == mealType) {
          return meal.removeFood(foodId);
        }
        return meal;
      }).toList();

      DailyLog updatedLog = dailyLog.copyWith(meals: updatedMeals);
      updatedLog = _recalculateTotals(updatedLog);
      return await saveDailyLog(updatedLog);
    } catch (e) {
      print('DailyLogService.removeFoodFromMeal error: $e');
      return false;
    }
  }

  /// Egzersiz ekler
  Future<bool> addExercise(DateTime date, Exercise exercise) async {
    try {
      DailyLog? dailyLog = await getDailyLog(date);
      if (dailyLog == null) return false;

      List<Exercise> updatedExercises = List.from(dailyLog.exercises)
        ..add(exercise);
      DailyLog updatedLog = dailyLog.copyWith(exercises: updatedExercises);
      updatedLog = _recalculateTotals(updatedLog);

      return await saveDailyLog(updatedLog);
    } catch (e) {
      print('DailyLogService.addExercise error: $e');
      return false;
    }
  }

  /// Egzersiz çıkarır
  Future<bool> removeExercise(DateTime date, String exerciseId) async {
    try {
      DailyLog? dailyLog = await getDailyLog(date);
      if (dailyLog == null) return false;

      List<Exercise> updatedExercises = dailyLog.exercises
          .where((exercise) => exercise.id != exerciseId)
          .toList();

      DailyLog updatedLog = dailyLog.copyWith(exercises: updatedExercises);
      updatedLog = _recalculateTotals(updatedLog);

      return await saveDailyLog(updatedLog);
    } catch (e) {
      print('DailyLogService.removeExercise error: $e');
      return false;
    }
  }

  /// Belirli bir tarih aralığındaki günlük logları getirir
  Future<List<DailyLog>> getDailyLogsInRange(
      DateTime startDate, DateTime endDate) async {
    try {
      if (_currentUserId == null) throw Exception('Kullanıcı giriş yapmamış');

      QuerySnapshot querySnapshot = await _firestore
          .collection(AppConstants.usersCollection)
          .doc(_currentUserId)
          .collection(AppConstants.dailyLogsCollection)
          .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
          .where('date', isLessThanOrEqualTo: Timestamp.fromDate(endDate))
          .orderBy('date', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => DailyLog.fromFirestore(doc))
          .toList();
    } catch (e) {
      print('DailyLogService.getDailyLogsInRange error: $e');
      return [];
    }
  }

  /// Son X günün verilerini getirir
  Future<List<DailyLog>> getRecentLogs(int days) async {
    DateTime endDate = DateTime.now();
    DateTime startDate = endDate.subtract(Duration(days: days - 1));
    return await getDailyLogsInRange(startDate, endDate);
  }

  /// Eski verileri temizler (7 günden eskiler)
  Future<void> cleanOldData() async {
    try {
      if (_currentUserId == null) return;

      DateTime cutoffDate =
          DateTime.now().subtract(Duration(days: AppConstants.maxDaysToKeep));

      QuerySnapshot oldLogs = await _firestore
          .collection(AppConstants.usersCollection)
          .doc(_currentUserId)
          .collection(AppConstants.dailyLogsCollection)
          .where('date', isLessThan: Timestamp.fromDate(cutoffDate))
          .get();

      // Batch silme işlemi
      WriteBatch batch = _firestore.batch();
      for (DocumentSnapshot doc in oldLogs.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();

      print('Cleaned ${oldLogs.docs.length} old daily logs');
    } catch (e) {
      print('DailyLogService.cleanOldData error: $e');
    }
  }

  /// Günlük istatistikleri hesaplar
  Future<Map<String, dynamic>> getDailyStats(DateTime date) async {
    try {
      DailyLog? dailyLog = await getDailyLog(date);
      if (dailyLog == null) {
        return {
          'totalCalories': 0,
          'totalProtein': 0.0,
          'totalCarbs': 0.0,
          'totalFat': 0.0,
          'exerciseCalories': 0,
          'netCalories': 0,
          'mealCount': 0,
          'exerciseCount': 0,
        };
      }

      return {
        'totalCalories': dailyLog.totalCalories,
        'totalProtein': dailyLog.totalProtein,
        'totalCarbs': dailyLog.totalCarbs,
        'totalFat': dailyLog.totalFat,
        'exerciseCalories': dailyLog.exerciseCalories,
        'netCalories': dailyLog.netCalories,
        'mealCount': dailyLog.meals.length,
        'exerciseCount': dailyLog.exercises.length,
      };
    } catch (e) {
      print('DailyLogService.getDailyStats error: $e');
      return {};
    }
  }

  /// Haftalık ortalama istatistikleri hesaplar
  Future<Map<String, dynamic>> getWeeklyAverageStats() async {
    try {
      List<DailyLog> weeklyLogs = await getRecentLogs(7);
      if (weeklyLogs.isEmpty) return {};

      double totalCalories = 0;
      double totalProtein = 0;
      double totalCarbs = 0;
      double totalFat = 0;
      double totalExerciseCalories = 0;

      for (DailyLog log in weeklyLogs) {
        totalCalories += log.totalCalories;
        totalProtein += log.totalProtein;
        totalCarbs += log.totalCarbs;
        totalFat += log.totalFat;
        totalExerciseCalories += log.exerciseCalories;
      }

      int dayCount = weeklyLogs.length;
      return {
        'avgCalories': totalCalories / dayCount,
        'avgProtein': totalProtein / dayCount,
        'avgCarbs': totalCarbs / dayCount,
        'avgFat': totalFat / dayCount,
        'avgExerciseCalories': totalExerciseCalories / dayCount,
        'dayCount': dayCount,
      };
    } catch (e) {
      print('DailyLogService.getWeeklyAverageStats error: $e');
      return {};
    }
  }

  /// Belirli bir öğün için toplam değerleri hesaplar
  Future<Map<String, dynamic>> getMealTotals(
      DateTime date, String mealType) async {
    try {
      DailyLog? dailyLog = await getDailyLog(date);
      if (dailyLog == null) return {};

      Meal? meal = dailyLog.meals
          .cast<Meal?>()
          .firstWhere((m) => m?.name == mealType, orElse: () => null);

      if (meal == null) {
        return {
          'calories': 0,
          'protein': 0.0,
          'carbs': 0.0,
          'fat': 0.0,
          'foodCount': 0,
        };
      }

      return {
        'calories': meal.totalCalories,
        'protein': meal.totalProtein,
        'carbs': meal.totalCarbs,
        'fat': meal.totalFat,
        'foodCount': meal.foods.length,
      };
    } catch (e) {
      print('DailyLogService.getMealTotals error: $e');
      return {};
    }
  }

  /// Toplam değerleri yeniden hesaplar
  DailyLog _recalculateTotals(DailyLog dailyLog) {
    int totalCalories = 0;
    double totalProtein = 0.0;
    double totalCarbs = 0.0;
    double totalFat = 0.0;

    // Öğün toplamları
    for (Meal meal in dailyLog.meals) {
      totalCalories += meal.totalCalories;
      totalProtein += meal.totalProtein;
      totalCarbs += meal.totalCarbs;
      totalFat += meal.totalFat;
    }

    // Egzersiz toplamları
    int exerciseCalories = 0;
    for (Exercise exercise in dailyLog.exercises) {
      exerciseCalories += exercise.caloriesBurned;
    }

    return dailyLog.copyWith(
      totalCalories: totalCalories,
      totalProtein: totalProtein,
      totalCarbs: totalCarbs,
      totalFat: totalFat,
      exerciseCalories: exerciseCalories,
      updatedAt: DateTime.now(),
    );
  }

  /// Tarih anahtarı formatlar (YYYY-MM-DD)
  String _formatDateKey(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  /// Stream olarak günlük log'u dinler (realtime updates için)
  Stream<DailyLog?> watchDailyLog(DateTime date) {
    if (_currentUserId == null) {
      return Stream.value(null);
    }

    String dateKey = _formatDateKey(date);

    return _firestore
        .collection(AppConstants.usersCollection)
        .doc(_currentUserId)
        .collection(AppConstants.dailyLogsCollection)
        .doc(dateKey)
        .snapshots()
        .map((snapshot) {
      if (snapshot.exists) {
        return DailyLog.fromFirestore(snapshot);
      } else {
        return DailyLog.empty(userId: _currentUserId!, date: date);
      }
    });
  }

  /// Kullanıcıyı çıkış yaptırır ve cache'i temizler
  Future<void> signOut() async {
    try {
      await cleanOldData(); // Çıkış yaparken eski verileri temizle
      // Cache temizleme işlemleri burada yapılabilir
    } catch (e) {
      print('DailyLogService.signOut error: $e');
    }
  }
}
