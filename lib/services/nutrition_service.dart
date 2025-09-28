import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/food_model.dart';
import '../models/daily_log_model.dart';
import '../utils/constants.dart';

class NutritionService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Search foods in local database and external APIs
  Future<List<FoodModel>> searchFoods(String query, {int limit = 20}) async {
    List<FoodModel> results = [];

    try {
      // First search in local default foods
      results.addAll(_searchInDefaultFoods(query));

      // Then search in Firestore custom foods
      List<FoodModel> firestoreFoods = await _searchInFirestore(query, limit);
      results.addAll(firestoreFoods);

      // Sort by relevance
      results.sort((a, b) =>
          b.getSearchRelevance(query).compareTo(a.getSearchRelevance(query)));

      return results.take(limit).toList();
    } catch (e) {
      print('Error searching foods: $e');
      return _searchInDefaultFoods(query).take(limit).toList();
    }
  }

  // Search in default foods from constants
  List<FoodModel> _searchInDefaultFoods(String query) {
    List<FoodModel> results = [];
    String lowerQuery = query.toLowerCase();

    AppConstants.defaultFoods.forEach((name, data) {
      if (name.toLowerCase().contains(lowerQuery)) {
        results.add(FoodModel(
          id: name.replaceAll(' ', '_').toLowerCase(),
          name: name,
          caloriesPer100g: data['calories'],
          proteinPer100g: data['protein'].toDouble(),
          carbsPer100g: data['carbs'].toDouble(),
          fatPer100g: data['fat'].toDouble(),
          unit: data['unit'],
          category: _getCategoryForFood(name),
          servingSize: data['serving_size']?.toDouble(),
          isVerified: true,
        ));
      }
    });

    return results;
  }

  // Search in Firestore food database
  Future<List<FoodModel>> _searchInFirestore(String query, int limit) async {
    try {
      String lowerQuery = query.toLowerCase();

      QuerySnapshot snapshot = await _firestore
          .collection('foods')
          .where('searchTerms', arrayContainsAny: [lowerQuery])
          .limit(limit)
          .get();

      return snapshot.docs.map((doc) {
        return FoodModel.fromFirestore(
          doc.data() as Map<String, dynamic>,
          doc.id,
        );
      }).toList();
    } catch (e) {
      print('Error searching Firestore foods: $e');
      return [];
    }
  }

  // Get user's recent foods
  Future<List<FoodModel>> getRecentFoods({int limit = 10}) async {
    try {
      User? currentUser = _auth.currentUser;
      if (currentUser == null) return [];

      QuerySnapshot snapshot = await _firestore
          .collection(AppConstants.usersCollection)
          .doc(currentUser.uid)
          .collection('recentFoods')
          .orderBy('lastUsed', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs.map((doc) {
        return FoodModel.fromFirestore(
          doc.data() as Map<String, dynamic>,
          doc.id,
        );
      }).toList();
    } catch (e) {
      print('Error getting recent foods: $e');
      return [];
    }
  }

  // Get user's favorite foods
  Future<List<FoodModel>> getFavoriteFoods({int limit = 20}) async {
    try {
      User? currentUser = _auth.currentUser;
      if (currentUser == null) return [];

      QuerySnapshot snapshot = await _firestore
          .collection(AppConstants.usersCollection)
          .doc(currentUser.uid)
          .collection('favoriteFoods')
          .orderBy('usageCount', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs.map((doc) {
        return FoodModel.fromFirestore(
          doc.data() as Map<String, dynamic>,
          doc.id,
        );
      }).toList();
    } catch (e) {
      print('Error getting favorite foods: $e');
      return [];
    }
  }

  // Add food to recent foods
  Future<void> addToRecentFoods(FoodModel food) async {
    try {
      User? currentUser = _auth.currentUser;
      if (currentUser == null) return;

      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(currentUser.uid)
          .collection('recentFoods')
          .doc(food.id)
          .set({
        ...food.toFirestore(),
        'lastUsed': FieldValue.serverTimestamp(),
        'usageCount': FieldValue.increment(1),
      }, SetOptions(merge: true));

      // Keep only last 20 recent foods
      await _cleanupRecentFoods();
    } catch (e) {
      print('Error adding to recent foods: $e');
    }
  }

  // Toggle food favorite status
  Future<bool> toggleFavorite(FoodModel food) async {
    try {
      User? currentUser = _auth.currentUser;
      if (currentUser == null) return false;

      DocumentReference favoriteRef = _firestore
          .collection(AppConstants.usersCollection)
          .doc(currentUser.uid)
          .collection('favoriteFoods')
          .doc(food.id);

      DocumentSnapshot doc = await favoriteRef.get();

      if (doc.exists) {
        // Remove from favorites
        await favoriteRef.delete();
        return false;
      } else {
        // Add to favorites
        await favoriteRef.set({
          ...food.toFirestore(),
          'addedToFavorites': FieldValue.serverTimestamp(),
          'usageCount': FieldValue.increment(1),
        });
        return true;
      }
    } catch (e) {
      print('Error toggling favorite: $e');
      return false;
    }
  }

  // Calculate nutrition for a specific amount of food
  Map<String, double> calculateNutrition(FoodModel food, double amount) {
    double multiplier;

    if (food.unit == 'adet' && food.servingSize != null) {
      // For items sold by piece (e.g., eggs)
      multiplier = (amount * food.servingSize!) / 100;
    } else {
      // For items measured in grams/ml
      multiplier = amount / 100;
    }

    return {
      'calories': food.caloriesPer100g * multiplier,
      'protein': food.proteinPer100g * multiplier,
      'carbs': food.carbsPer100g * multiplier,
      'fat': food.fatPer100g * multiplier,
    };
  }

  // Get nutrition totals for a list of food entries
  Map<String, double> calculateTotalNutrition(List<FoodEntry> entries) {
    double totalCalories = 0;
    double totalProtein = 0;
    double totalCarbs = 0;
    double totalFat = 0;

    for (FoodEntry entry in entries) {
      Map<String, double> nutrition =
          calculateNutrition(entry.food, entry.amount);
      totalCalories += nutrition['calories']!;
      totalProtein += nutrition['protein']!;
      totalCarbs += nutrition['carbs']!;
      totalFat += nutrition['fat']!;
    }

    return {
      'calories': totalCalories,
      'protein': totalProtein,
      'carbs': totalCarbs,
      'fat': totalFat,
    };
  }

  // Get nutrition analysis for daily intake
  Map<String, dynamic> analyzeDailyNutrition({
    required double consumedCalories,
    required double targetCalories,
    required double consumedProtein,
    required double targetProtein,
    required double consumedCarbs,
    required double targetCarbs,
    required double consumedFat,
    required double targetFat,
  }) {
    return {
      'caloriePercentage':
          targetCalories > 0 ? (consumedCalories / targetCalories) * 100 : 0,
      'proteinPercentage':
          targetProtein > 0 ? (consumedProtein / targetProtein) * 100 : 0,
      'carbsPercentage':
          targetCarbs > 0 ? (consumedCarbs / targetCarbs) * 100 : 0,
      'fatPercentage': targetFat > 0 ? (consumedFat / targetFat) * 100 : 0,
      'calorieBalance': consumedCalories - targetCalories,
      'proteinDeficit': targetProtein - consumedProtein,
      'carbsDeficit': targetCarbs - consumedCarbs,
      'fatDeficit': targetFat - consumedFat,
      'overallBalance': _getOverallBalance(
        consumedCalories / targetCalories,
        consumedProtein / targetProtein,
        consumedCarbs / targetCarbs,
        consumedFat / targetFat,
      ),
    };
  }

  // Create a custom food entry
  Future<FoodModel?> createCustomFood({
    required String name,
    required String category,
    required int caloriesPer100g,
    required double proteinPer100g,
    required double carbsPer100g,
    required double fatPer100g,
    required String unit,
    double? servingSize,
    String? brand,
  }) async {
    try {
      User? currentUser = _auth.currentUser;
      if (currentUser == null) return null;

      // Create food document
      DocumentReference foodRef = await _firestore.collection('foods').add({
        'name': name,
        'category': category,
        'caloriesPer100g': caloriesPer100g,
        'proteinPer100g': proteinPer100g,
        'carbsPer100g': carbsPer100g,
        'fatPer100g': fatPer100g,
        'unit': unit,
        'servingSize': servingSize,
        'brand': brand,
        'createdBy': currentUser.uid,
        'createdAt': FieldValue.serverTimestamp(),
        'isVerified': false,
        'searchTerms': _generateSearchTerms(name, category, brand),
        'usageCount': 0,
      });

      // Return the created food
      DocumentSnapshot doc = await foodRef.get();
      return FoodModel.fromFirestore(
        doc.data() as Map<String, dynamic>,
        doc.id,
      );
    } catch (e) {
      print('Error creating custom food: $e');
      return null;
    }
  }

  // Get food recommendations based on missing nutrients
  Future<List<FoodModel>> getRecommendationsForMissingNutrients({
    required double missingProtein,
    required double missingCarbs,
    required double missingFat,
    required int missingCalories,
  }) async {
    List<FoodModel> recommendations = [];

    try {
      // If missing protein, recommend high protein foods
      if (missingProtein > 5) {
        List<FoodModel> proteinFoods = await _getHighProteinFoods();
        recommendations.addAll(proteinFoods);
      }

      // If missing carbs, recommend high carb foods
      if (missingCarbs > 10) {
        List<FoodModel> carbFoods = await _getHighCarbFoods();
        recommendations.addAll(carbFoods);
      }

      // If missing calories, recommend calorie-dense foods
      if (missingCalories > 200) {
        List<FoodModel> calorieFoods = await _getCalorieDenseFoods();
        recommendations.addAll(calorieFoods);
      }

      // Remove duplicates and limit results
      Map<String, FoodModel> uniqueFoods = {};
      for (FoodModel food in recommendations) {
        uniqueFoods[food.id] = food;
      }

      return uniqueFoods.values.take(10).toList();
    } catch (e) {
      print('Error getting recommendations: $e');
      return [];
    }
  }

  // Helper methods
  String _getCategoryForFood(String foodName) {
    String lowerName = foodName.toLowerCase();
    if (lowerName.contains('tavuk') ||
        lowerName.contains('et') ||
        lowerName.contains('yumurta')) {
      return 'Et ve Alternatifi';
    } else if (lowerName.contains('süt') ||
        lowerName.contains('peynir') ||
        lowerName.contains('yoğurt')) {
      return 'Süt ve Ürünleri';
    } else if (lowerName.contains('ekmek') ||
        lowerName.contains('pilav') ||
        lowerName.contains('makarna')) {
      return 'Tahıllar';
    } else if (lowerName.contains('elma') ||
        lowerName.contains('muz') ||
        lowerName.contains('meyve')) {
      return 'Meyveler';
    } else if (lowerName.contains('domates') ||
        lowerName.contains('salatalık') ||
        lowerName.contains('sebze')) {
      return 'Sebzeler';
    } else if (lowerName.contains('yağ') || lowerName.contains('tereyağ')) {
      return 'Yağlar';
    }
    return 'Diğer';
  }

  List<String> _generateSearchTerms(
      String name, String category, String? brand) {
    List<String> terms = [];

    // Add name words
    terms.addAll(name.toLowerCase().split(' '));

    // Add category words
    terms.addAll(category.toLowerCase().split(' '));

    // Add brand words
    if (brand != null) {
      terms.addAll(brand.toLowerCase().split(' '));
    }

    // Remove duplicates and empty strings
    return terms.where((term) => term.isNotEmpty).toSet().toList();
  }

  String _getOverallBalance(double calorieRatio, double proteinRatio,
      double carbsRatio, double fatRatio) {
    double avgRatio = (calorieRatio + proteinRatio + carbsRatio + fatRatio) / 4;

    if (avgRatio >= 0.9 && avgRatio <= 1.1) {
      return 'Mükemmel';
    } else if (avgRatio >= 0.7 && avgRatio <= 1.3) {
      return 'İyi';
    } else {
      return 'Geliştirilmeli';
    }
  }

  Future<List<FoodModel>> _getHighProteinFoods() async {
    // Return high protein foods from default foods
    return _searchInDefaultFoods('tavuk').take(3).toList() +
        _searchInDefaultFoods('yumurta').take(2).toList();
  }

  Future<List<FoodModel>> _getHighCarbFoods() async {
    // Return high carb foods from default foods
    return _searchInDefaultFoods('pilav').take(2).toList() +
        _searchInDefaultFoods('ekmek').take(2).toList() +
        _searchInDefaultFoods('muz').take(1).toList();
  }

  Future<List<FoodModel>> _getCalorieDenseFoods() async {
    // Return calorie-dense foods from default foods
    return _searchInDefaultFoods('zeytinyağı').take(1).toList() +
        _searchInDefaultFoods('ekmek').take(2).toList();
  }

  Future<void> _cleanupRecentFoods() async {
    try {
      User? currentUser = _auth.currentUser;
      if (currentUser == null) return;

      QuerySnapshot snapshot = await _firestore
          .collection(AppConstants.usersCollection)
          .doc(currentUser.uid)
          .collection('recentFoods')
          .orderBy('lastUsed', descending: false)
          .get();

      if (snapshot.docs.length > 20) {
        // Delete oldest entries beyond 20
        List<DocumentSnapshot> toDelete =
            snapshot.docs.take(snapshot.docs.length - 20).toList();

        for (DocumentSnapshot doc in toDelete) {
          await doc.reference.delete();
        }
      }
    } catch (e) {
      print('Error cleaning up recent foods: $e');
    }
  }
}

// Helper class for food entries in meals
class FoodEntry {
  final FoodModel food;
  final double amount;
  final String unit;
  final DateTime addedAt;

  FoodEntry({
    required this.food,
    required this.amount,
    required this.unit,
    required this.addedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'foodId': food.id,
      'foodName': food.name,
      'amount': amount,
      'unit': unit,
      'addedAt': addedAt.toIso8601String(),
      'calories': food.calculateNutrition(amount).calories,
      'protein': food.calculateNutrition(amount).protein,
      'carbs': food.calculateNutrition(amount).carbs,
      'fat': food.calculateNutrition(amount).fat,
    };
  }

  factory FoodEntry.fromMap(Map<String, dynamic> map, FoodModel food) {
    return FoodEntry(
      food: food,
      amount: map['amount'].toDouble(),
      unit: map['unit'] ?? food.unit,
      addedAt: DateTime.parse(map['addedAt']),
    );
  }
}
