import 'package:cloud_firestore/cloud_firestore.dart';

/// Günlük beslenme ve egzersiz kayıtları için ana model
class DailyLog {
  final String id;
  final String userId;
  final DateTime date;
  final List<Meal> meals;
  final List<Exercise> exercises;
  final int totalCalories;
  final double totalProtein;
  final double totalCarbs;
  final double totalFat;
  final int exerciseCalories;
  final DateTime createdAt;
  final DateTime updatedAt;

  DailyLog({
    required this.id,
    required this.userId,
    required this.date,
    required this.meals,
    required this.exercises,
    required this.totalCalories,
    required this.totalProtein,
    required this.totalCarbs,
    required this.totalFat,
    required this.exerciseCalories,
    required this.createdAt,
    required this.updatedAt,
  });

  // Boş günlük log oluşturma
  factory DailyLog.empty({
    required String userId,
    required DateTime date,
  }) {
    return DailyLog(
      id: '',
      userId: userId,
      date: date,
      meals: [],
      exercises: [],
      totalCalories: 0,
      totalProtein: 0.0,
      totalCarbs: 0.0,
      totalFat: 0.0,
      exerciseCalories: 0,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  // Firebase'den veri çekme
  factory DailyLog.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

    return DailyLog(
      id: doc.id,
      userId: data['userId'] ?? '',
      date: (data['date'] as Timestamp).toDate(),
      meals: (data['meals'] as List<dynamic>? ?? [])
          .map((meal) => Meal.fromMap(meal as Map<String, dynamic>))
          .toList(),
      exercises: (data['exercises'] as List<dynamic>? ?? [])
          .map((exercise) => Exercise.fromMap(exercise as Map<String, dynamic>))
          .toList(),
      totalCalories: data['totalCalories'] ?? 0,
      totalProtein: (data['totalProtein'] ?? 0.0).toDouble(),
      totalCarbs: (data['totalCarbs'] ?? 0.0).toDouble(),
      totalFat: (data['totalFat'] ?? 0.0).toDouble(),
      exerciseCalories: data['exerciseCalories'] ?? 0,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  // Firebase'e veri gönderme
  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'date': Timestamp.fromDate(date),
      'meals': meals.map((meal) => meal.toMap()).toList(),
      'exercises': exercises.map((exercise) => exercise.toMap()).toList(),
      'totalCalories': totalCalories,
      'totalProtein': totalProtein,
      'totalCarbs': totalCarbs,
      'totalFat': totalFat,
      'exerciseCalories': exerciseCalories,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(DateTime.now()),
    };
  }

  // Kopyalama için
  DailyLog copyWith({
    String? id,
    String? userId,
    DateTime? date,
    List<Meal>? meals,
    List<Exercise>? exercises,
    int? totalCalories,
    double? totalProtein,
    double? totalCarbs,
    double? totalFat,
    int? exerciseCalories,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return DailyLog(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      date: date ?? this.date,
      meals: meals ?? this.meals,
      exercises: exercises ?? this.exercises,
      totalCalories: totalCalories ?? this.totalCalories,
      totalProtein: totalProtein ?? this.totalProtein,
      totalCarbs: totalCarbs ?? this.totalCarbs,
      totalFat: totalFat ?? this.totalFat,
      exerciseCalories: exerciseCalories ?? this.exerciseCalories,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // Net kalori hesaplama (tüketilen - yakılan)
  int get netCalories => totalCalories - exerciseCalories;

  // Günün tamamlanma yüzdesi (kabaca)
  double get completionPercentage {
    int itemCount = meals.length + exercises.length;
    return (itemCount / 6.0).clamp(0.0, 1.0); // 4 öğün + 2 egzersiz = ideal gün
  }
}

/// Öğün modeli (kahvaltı, öğle, akşam, atıştırmalık)
class Meal {
  final String id;
  final String name; // 'breakfast', 'lunch', 'dinner', 'snack'
  final String displayName; // 'Kahvaltı', 'Öğle Yemeği', vs.
  final List<FoodItem> foods;
  final int totalCalories;
  final double totalProtein;
  final double totalCarbs;
  final double totalFat;
  final DateTime timestamp;

  Meal({
    required this.id,
    required this.name,
    required this.displayName,
    required this.foods,
    required this.totalCalories,
    required this.totalProtein,
    required this.totalCarbs,
    required this.totalFat,
    required this.timestamp,
  });

  // Boş öğün oluşturma
  factory Meal.empty(String mealType) {
    Map<String, String> mealNames = {
      'breakfast': 'Kahvaltı',
      'lunch': 'Öğle Yemeği',
      'dinner': 'Akşam Yemeği',
      'snack': 'Atıştırmalık',
    };

    return Meal(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: mealType,
      displayName: mealNames[mealType] ?? mealType,
      foods: [],
      totalCalories: 0,
      totalProtein: 0.0,
      totalCarbs: 0.0,
      totalFat: 0.0,
      timestamp: DateTime.now(),
    );
  }

  // Map'ten meal oluşturma
  factory Meal.fromMap(Map<String, dynamic> map) {
    return Meal(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      displayName: map['displayName'] ?? '',
      foods: (map['foods'] as List<dynamic>? ?? [])
          .map((food) => FoodItem.fromMap(food as Map<String, dynamic>))
          .toList(),
      totalCalories: map['totalCalories'] ?? 0,
      totalProtein: (map['totalProtein'] ?? 0.0).toDouble(),
      totalCarbs: (map['totalCarbs'] ?? 0.0).toDouble(),
      totalFat: (map['totalFat'] ?? 0.0).toDouble(),
      timestamp:
          DateTime.parse(map['timestamp'] ?? DateTime.now().toIso8601String()),
    );
  }

  // Map'e çevirme
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'displayName': displayName,
      'foods': foods.map((food) => food.toMap()).toList(),
      'totalCalories': totalCalories,
      'totalProtein': totalProtein,
      'totalCarbs': totalCarbs,
      'totalFat': totalFat,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  // Yiyecek ekleme
  Meal addFood(FoodItem food) {
    List<FoodItem> newFoods = List.from(foods)..add(food);
    return _recalculateNutrition(newFoods);
  }

  // Yiyecek çıkarma
  Meal removeFood(String foodId) {
    List<FoodItem> newFoods = foods.where((food) => food.id != foodId).toList();
    return _recalculateNutrition(newFoods);
  }

  // Beslenme değerlerini yeniden hesaplama
  Meal _recalculateNutrition(List<FoodItem> newFoods) {
    int calories = 0;
    double protein = 0.0;
    double carbs = 0.0;
    double fat = 0.0;

    for (FoodItem food in newFoods) {
      calories += food.totalCalories;
      protein += food.totalProtein;
      carbs += food.totalCarbs;
      fat += food.totalFat;
    }

    return Meal(
      id: id,
      name: name,
      displayName: displayName,
      foods: newFoods,
      totalCalories: calories,
      totalProtein: protein,
      totalCarbs: carbs,
      totalFat: fat,
      timestamp: timestamp,
    );
  }
}

/// Yiyecek öğesi modeli
class FoodItem {
  final String id;
  final String name;
  final double quantity; // gram cinsinden
  final String unit; // 'g', 'adet', 'porsiyon'
  final double caloriesPer100g;
  final double proteinPer100g;
  final double carbsPer100g;
  final double fatPer100g;

  FoodItem({
    required this.id,
    required this.name,
    required this.quantity,
    required this.unit,
    required this.caloriesPer100g,
    required this.proteinPer100g,
    required this.carbsPer100g,
    required this.fatPer100g,
  });

  // Map'ten food item oluşturma
  factory FoodItem.fromMap(Map<String, dynamic> map) {
    return FoodItem(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      quantity: (map['quantity'] ?? 0.0).toDouble(),
      unit: map['unit'] ?? 'g',
      caloriesPer100g: (map['caloriesPer100g'] ?? 0.0).toDouble(),
      proteinPer100g: (map['proteinPer100g'] ?? 0.0).toDouble(),
      carbsPer100g: (map['carbsPer100g'] ?? 0.0).toDouble(),
      fatPer100g: (map['fatPer100g'] ?? 0.0).toDouble(),
    );
  }

  // Map'e çevirme
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'quantity': quantity,
      'unit': unit,
      'caloriesPer100g': caloriesPer100g,
      'proteinPer100g': proteinPer100g,
      'carbsPer100g': carbsPer100g,
      'fatPer100g': fatPer100g,
    };
  }

  // Toplam besin değerleri (miktar bazında)
  int get totalCalories => (caloriesPer100g * quantity / 100).round();
  double get totalProtein => proteinPer100g * quantity / 100;
  double get totalCarbs => carbsPer100g * quantity / 100;
  double get totalFat => fatPer100g * quantity / 100;

  // Miktar güncelleme
  FoodItem updateQuantity(double newQuantity) {
    return FoodItem(
      id: id,
      name: name,
      quantity: newQuantity,
      unit: unit,
      caloriesPer100g: caloriesPer100g,
      proteinPer100g: proteinPer100g,
      carbsPer100g: carbsPer100g,
      fatPer100g: fatPer100g,
    );
  }
}

/// Egzersiz modeli
class Exercise {
  final String id;
  final String name;
  final String type; // 'Kardiyo', 'Güç', 'Esneklik', 'Spor'
  final int duration; // dakika cinsinden
  final int caloriesBurned;
  final int intensity; // 1-3 arası (1: düşük, 2: orta, 3: yüksek)
  final DateTime date;

  Exercise({
    required this.id,
    required this.name,
    required this.type,
    required this.duration,
    required this.caloriesBurned,
    required this.intensity,
    required this.date,
  });

  // Map'ten exercise oluşturma
  factory Exercise.fromMap(Map<String, dynamic> map) {
    return Exercise(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      type: map['type'] ?? 'Kardiyo',
      duration: map['duration'] ?? 0,
      caloriesBurned: map['caloriesBurned'] ?? 0,
      intensity: map['intensity'] ?? 1,
      date: DateTime.parse(map['date'] ?? DateTime.now().toIso8601String()),
    );
  }

  // Map'e çevirme
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'duration': duration,
      'caloriesBurned': caloriesBurned,
      'intensity': intensity,
      'date': date.toIso8601String(),
    };
  }

  // Yoğunluk metni
  String get intensityText {
    switch (intensity) {
      case 1:
        return 'Düşük';
      case 2:
        return 'Orta';
      case 3:
        return 'Yüksek';
      default:
        return 'Orta';
    }
  }

  // Dakika başına kalori
  double get caloriesPerMinute => caloriesBurned / duration;
}

/// Öğün türleri enum'u
enum MealType {
  breakfast,
  lunch,
  dinner,
  snack;

  String get displayName {
    switch (this) {
      case MealType.breakfast:
        return 'Kahvaltı';
      case MealType.lunch:
        return 'Öğle Yemeği';
      case MealType.dinner:
        return 'Akşam Yemeği';
      case MealType.snack:
        return 'Atıştırmalık';
    }
  }

  String get key {
    switch (this) {
      case MealType.breakfast:
        return 'breakfast';
      case MealType.lunch:
        return 'lunch';
      case MealType.dinner:
        return 'dinner';
      case MealType.snack:
        return 'snack';
    }
  }
}

/// Egzersiz türleri enum'u
enum ExerciseType {
  cardio,
  strength,
  flexibility,
  sports,
  other;

  String get displayName {
    switch (this) {
      case ExerciseType.cardio:
        return 'Kardiyo';
      case ExerciseType.strength:
        return 'Güç';
      case ExerciseType.flexibility:
        return 'Esneklik';
      case ExerciseType.sports:
        return 'Spor';
      case ExerciseType.other:
        return 'Diğer';
    }
  }
}
