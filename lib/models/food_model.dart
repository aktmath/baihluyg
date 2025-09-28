import 'package:cloud_firestore/cloud_firestore.dart';

class FoodModel {
  final String id;
  final String name;
  final String category;
  final int caloriesPer100g;
  final double proteinPer100g;
  final double carbsPer100g;
  final double fatPer100g;
  final String unit;
  final double? servingSize;
  final String? brand;
  final bool isVerified;
  final bool isCustom;
  final List<String> searchTerms;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? lastUsed;
  final int usageCount;
  final bool isFavorite;
  final String? description;
  final Map<String, dynamic>? additionalNutrients;
  final double? fiber;
  final double? sugar;
  final double? sodium;
  final double? cholesterol;
  final double? vitaminC;
  final double? vitaminD;
  final double? calcium;
  final double? iron;
  final String? imageUrl;
  final List<String>? allergens;
  final String? barcode;
  final double? price;
  final String? currency;
  final double? rating;
  final int? reviewCount;
  final String? source;
  final Map<String, dynamic>? metadata;

  FoodModel({
    required this.id,
    required this.name,
    required this.category,
    required this.caloriesPer100g,
    required this.proteinPer100g,
    required this.carbsPer100g,
    required this.fatPer100g,
    required this.unit,
    this.servingSize,
    this.brand,
    this.isVerified = false,
    this.isCustom = false,
    this.searchTerms = const [],
    this.createdAt,
    this.updatedAt,
    this.lastUsed,
    this.usageCount = 0,
    this.isFavorite = false,
    this.description,
    this.additionalNutrients,
    this.fiber,
    this.sugar,
    this.sodium,
    this.cholesterol,
    this.vitaminC,
    this.vitaminD,
    this.calcium,
    this.iron,
    this.imageUrl,
    this.allergens,
    this.barcode,
    this.price,
    this.currency,
    this.rating,
    this.reviewCount,
    this.source,
    this.metadata,
  });

  // Getters for computed properties
  String get displayName => brand != null ? '$name ($brand)' : name;

  bool get isHighProtein => proteinPer100g > 20.0;
  bool get isHighCarb => carbsPer100g > 45.0;
  bool get isHighFat => fatPer100g > 20.0;
  bool get isLowCalorie => caloriesPer100g < 100;
  bool get isHighFiber => (fiber ?? 0) > 10.0;
  bool get isLowSodium => (sodium ?? 0) < 140;
  bool get isLowSugar => (sugar ?? 0) < 5.0;

  String get primaryMacro {
    double totalMacros = proteinPer100g + carbsPer100g + fatPer100g;
    if (totalMacros == 0) return 'Bilinmiyor';

    double proteinRatio = proteinPer100g / totalMacros;
    double carbRatio = carbsPer100g / totalMacros;
    double fatRatio = fatPer100g / totalMacros;

    if (proteinRatio > carbRatio && proteinRatio > fatRatio) {
      return 'Protein';
    } else if (carbRatio > fatRatio) {
      return 'Karbonhidrat';
    } else {
      return 'Yağ';
    }
  }

  String get macroProfile {
    if (isHighProtein && isLowCarb) return 'Yüksek Protein, Düşük Karb';
    if (isHighCarb && isLowFat) return 'Yüksek Karb, Düşük Yağ';
    if (isHighFat && isLowCarb) return 'Yüksek Yağ, Düşük Karb';
    if (isLowCalorie) return 'Düşük Kalori';
    return 'Dengeli';
  }

  bool get isLowCarb => carbsPer100g < 10.0;
  bool get isLowFat => fatPer100g < 3.0;

  double get proteinPercentage {
    double totalCalories = caloriesPer100g.toDouble();
    if (totalCalories == 0) return 0;
    return (proteinPer100g * 4) / totalCalories * 100;
  }

  double get carbPercentage {
    double totalCalories = caloriesPer100g.toDouble();
    if (totalCalories == 0) return 0;
    return (carbsPer100g * 4) / totalCalories * 100;
  }

  double get fatPercentage {
    double totalCalories = caloriesPer100g.toDouble();
    if (totalCalories == 0) return 0;
    return (fatPer100g * 9) / totalCalories * 100;
  }

  String get nutritionGrade {
    int score = 0;

    // Protein bonus
    if (isHighProtein)
      score += 2;
    else if (proteinPer100g > 10) score += 1;

    // Fiber bonus
    if (isHighFiber)
      score += 2;
    else if ((fiber ?? 0) > 3) score += 1;

    // Low calorie bonus
    if (isLowCalorie) score += 1;

    // Low sodium bonus
    if (isLowSodium) score += 1;

    // Low sugar bonus
    if (isLowSugar) score += 1;

    // High calorie penalty
    if (caloriesPer100g > 400)
      score -= 2;
    else if (caloriesPer100g > 300) score -= 1;

    // High fat penalty (except for nuts, oils)
    if (isHighFat &&
        !category.toLowerCase().contains('yağ') &&
        !category.toLowerCase().contains('fındık')) score -= 1;

    if (score >= 6) return 'A';
    if (score >= 4) return 'B';
    if (score >= 2) return 'C';
    if (score >= 0) return 'D';
    return 'E';
  }

  bool get hasAllergens => allergens != null && allergens!.isNotEmpty;

  List<String> get healthBenefits {
    List<String> benefits = [];

    if (isHighProtein) benefits.add('Kas gelişimini destekler');
    if (isHighFiber) benefits.add('Sindirime yardımcı');
    if (isLowCalorie) benefits.add('Kilo kontrolü için uygun');
    if (isLowSodium) benefits.add('Kalp sağlığı için uygun');
    if ((vitaminC ?? 0) > 30) benefits.add('Bağışıklık sistemini güçlendirir');
    if ((calcium ?? 0) > 200) benefits.add('Kemik sağlığı için önemli');
    if ((iron ?? 0) > 5) benefits.add('Kan yapımını destekler');

    return benefits;
  }

  List<String> get warnings {
    List<String> warnings = [];

    if (caloriesPer100g > 500) warnings.add('Yüksek kalorili');
    if ((sodium ?? 0) > 1000) warnings.add('Yüksek sodyum');
    if ((sugar ?? 0) > 20) warnings.add('Yüksek şeker');
    if ((cholesterol ?? 0) > 100) warnings.add('Yüksek kolesterol');
    if (hasAllergens) warnings.add('Alerjen içerir');

    return warnings;
  }

  // Calculate nutrition for a specific amount
  NutritionData calculateNutrition(double amount) {
    double multiplier;

    if (unit == 'adet' && servingSize != null) {
      multiplier = (amount * servingSize!) / 100;
    } else {
      multiplier = amount / 100;
    }

    return NutritionData(
      calories: (caloriesPer100g * multiplier).round(),
      protein: proteinPer100g * multiplier,
      carbs: carbsPer100g * multiplier,
      fat: fatPer100g * multiplier,
      fiber: (fiber ?? 0) * multiplier,
      sugar: (sugar ?? 0) * multiplier,
      sodium: (sodium ?? 0) * multiplier,
      cholesterol: (cholesterol ?? 0) * multiplier,
      vitaminC: (vitaminC ?? 0) * multiplier,
      vitaminD: (vitaminD ?? 0) * multiplier,
      calcium: (calcium ?? 0) * multiplier,
      iron: (iron ?? 0) * multiplier,
    );
  }

  // Calculate serving size nutrition
  NutritionData get servingNutrition {
    if (servingSize != null) {
      return calculateNutrition(unit == 'adet' ? 1 : servingSize!);
    }
    return calculateNutrition(100);
  }

  // Search relevance score
  double getSearchRelevance(String query) {
    if (query.isEmpty) return 0.0;

    String lowerQuery = query.toLowerCase();
    String lowerName = name.toLowerCase();
    String lowerCategory = category.toLowerCase();

    double score = 0.0;

    // Exact match gets highest score
    if (lowerName == lowerQuery) {
      score += 100.0;
    }
    // Name starts with query
    else if (lowerName.startsWith(lowerQuery)) {
      score += 80.0;
    }
    // Name contains query
    else if (lowerName.contains(lowerQuery)) {
      score += 60.0;
    }

    // Category match
    if (lowerCategory.contains(lowerQuery)) {
      score += 20.0;
    }

    // Brand match
    if (brand != null && brand!.toLowerCase().contains(lowerQuery)) {
      score += 30.0;
    }

    // Search terms match
    for (String term in searchTerms) {
      if (term.toLowerCase().contains(lowerQuery)) {
        score += 10.0;
      }
    }

    // Description match
    if (description != null &&
        description!.toLowerCase().contains(lowerQuery)) {
      score += 15.0;
    }

    // Boost for verified foods
    if (isVerified) {
      score += 5.0;
    }

    // Boost for frequently used foods
    score += usageCount * 0.1;

    // Boost for favorites
    if (isFavorite) {
      score += 15.0;
    }

    // Boost for recently used
    if (lastUsed != null) {
      int daysSinceLastUsed = DateTime.now().difference(lastUsed!).inDays;
      if (daysSinceLastUsed < 7) {
        score += 10.0 - daysSinceLastUsed;
      }
    }

    // Boost for highly rated
    if (rating != null && rating! > 4.0) {
      score += 5.0;
    }

    return score;
  }

  // Similarity score to another food
  double getSimilarityScore(FoodModel other) {
    double score = 0.0;

    // Category similarity
    if (category.toLowerCase() == other.category.toLowerCase()) {
      score += 30.0;
    }

    // Macro similarity
    double proteinDiff = (proteinPer100g - other.proteinPer100g).abs();
    double carbDiff = (carbsPer100g - other.carbsPer100g).abs();
    double fatDiff = (fatPer100g - other.fatPer100g).abs();
    double calorieDiff = (caloriesPer100g - other.caloriesPer100g).abs();

    score += (20 - proteinDiff).clamp(0, 20);
    score += (20 - carbDiff).clamp(0, 20);
    score += (20 - fatDiff).clamp(0, 20);
    score += (100 - calorieDiff).clamp(0, 10);

    return score;
  }

  // Validation methods
  bool get isValid {
    return name.isNotEmpty &&
        category.isNotEmpty &&
        caloriesPer100g >= 0 &&
        proteinPer100g >= 0 &&
        carbsPer100g >= 0 &&
        fatPer100g >= 0 &&
        unit.isNotEmpty;
  }

  List<String> get validationErrors {
    List<String> errors = [];

    if (name.isEmpty) errors.add('İsim gerekli');
    if (category.isEmpty) errors.add('Kategori gerekli');
    if (caloriesPer100g < 0) errors.add('Kalori negatif olamaz');
    if (proteinPer100g < 0) errors.add('Protein negatif olamaz');
    if (carbsPer100g < 0) errors.add('Karbonhidrat negatif olamaz');
    if (fatPer100g < 0) errors.add('Yağ negatif olamaz');
    if (unit.isEmpty) errors.add('Birim gerekli');

    // Nutritional logic checks
    double calculatedCalories =
        (proteinPer100g * 4) + (carbsPer100g * 4) + (fatPer100g * 9);
    if ((calculatedCalories - caloriesPer100g).abs() > 50) {
      errors.add('Kalori değeri makro besinlerle uyumsuz');
    }

    if (servingSize != null && servingSize! <= 0) {
      errors.add('Porsiyon boyutu pozitif olmalı');
    }

    return errors;
  }

  // Factory constructors
  factory FoodModel.empty() {
    return FoodModel(
      id: '',
      name: '',
      category: '',
      caloriesPer100g: 0,
      proteinPer100g: 0.0,
      carbsPer100g: 0.0,
      fatPer100g: 0.0,
      unit: 'gram',
    );
  }

  factory FoodModel.fromBarcode(String barcode, Map<String, dynamic> data) {
    return FoodModel.fromJson(data).copyWith(
      id: barcode,
      barcode: barcode,
      source: 'barcode',
    );
  }

  factory FoodModel.fromAPI(Map<String, dynamic> apiData, String source) {
    return FoodModel(
      id: apiData['id']?.toString() ?? '',
      name: apiData['name'] ?? apiData['product_name'] ?? '',
      category:
          _mapAPICategory(apiData['category'] ?? apiData['categories'] ?? ''),
      caloriesPer100g:
          _parseNumber(apiData['energy_100g'] ?? apiData['calories']).round(),
      proteinPer100g:
          _parseNumber(apiData['proteins_100g'] ?? apiData['protein']),
      carbsPer100g:
          _parseNumber(apiData['carbohydrates_100g'] ?? apiData['carbs']),
      fatPer100g: _parseNumber(apiData['fat_100g'] ?? apiData['fat']),
      unit: 'gram',
      servingSize: _parseNumber(apiData['serving_size']),
      brand: apiData['brand'] ?? apiData['brands'],
      fiber: _parseNumber(apiData['fiber_100g'] ?? apiData['fiber']),
      sugar: _parseNumber(apiData['sugars_100g'] ?? apiData['sugar']),
      sodium: _parseNumber(apiData['sodium_100g'] ?? apiData['sodium']),
      imageUrl: apiData['image_url'] ?? apiData['image'],
      barcode: apiData['barcode']?.toString(),
      source: source,
      isVerified: source == 'official',
      searchTerms: _generateSearchTermsFromAPI(apiData),
    );
  }

  static String _mapAPICategory(dynamic categoryData) {
    if (categoryData == null) return 'Diğer';

    String category = categoryData.toString().toLowerCase();

    if (category.contains('meat') ||
        category.contains('chicken') ||
        category.contains('beef') ||
        category.contains('protein')) {
      return 'Et ve Alternatifi';
    }
    if (category.contains('dairy') ||
        category.contains('milk') ||
        category.contains('cheese') ||
        category.contains('yogurt')) {
      return 'Süt ve Ürünleri';
    }
    if (category.contains('grain') ||
        category.contains('bread') ||
        category.contains('cereal') ||
        category.contains('pasta')) {
      return 'Tahıllar';
    }
    if (category.contains('vegetable') || category.contains('veggie')) {
      return 'Sebzeler';
    }
    if (category.contains('fruit')) {
      return 'Meyveler';
    }
    if (category.contains('oil') ||
        category.contains('fat') ||
        category.contains('butter')) {
      return 'Yağlar';
    }
    if (category.contains('snack') ||
        category.contains('candy') ||
        category.contains('dessert')) {
      return 'Atıştırmalıklar';
    }
    if (category.contains('beverage') ||
        category.contains('drink') ||
        category.contains('juice')) {
      return 'İçecekler';
    }

    return 'Diğer';
  }

  static double _parseNumber(dynamic value) {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    if (value is String) {
      return double.tryParse(value) ?? 0.0;
    }
    return 0.0;
  }

  static List<String> _generateSearchTermsFromAPI(Map<String, dynamic> data) {
    List<String> terms = [];

    String name = data['name'] ?? data['product_name'] ?? '';
    String brand = data['brand'] ?? data['brands'] ?? '';
    String category = data['category'] ?? data['categories'] ?? '';

    terms.addAll(name.toLowerCase().split(' '));
    terms.addAll(brand.toLowerCase().split(' '));
    terms.addAll(category.toLowerCase().split(' '));

    return terms.where((term) => term.isNotEmpty).toSet().toList();
  }

  // Copy with method for updates
  FoodModel copyWith({
    String? id,
    String? name,
    String? category,
    int? caloriesPer100g,
    double? proteinPer100g,
    double? carbsPer100g,
    double? fatPer100g,
    String? unit,
    double? servingSize,
    String? brand,
    bool? isVerified,
    bool? isCustom,
    List<String>? searchTerms,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? lastUsed,
    int? usageCount,
    bool? isFavorite,
    String? description,
    Map<String, dynamic>? additionalNutrients,
    double? fiber,
    double? sugar,
    double? sodium,
    double? cholesterol,
    double? vitaminC,
    double? vitaminD,
    double? calcium,
    double? iron,
    String? imageUrl,
    List<String>? allergens,
    String? barcode,
    double? price,
    String? currency,
    double? rating,
    int? reviewCount,
    String? source,
    Map<String, dynamic>? metadata,
  }) {
    return FoodModel(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      caloriesPer100g: caloriesPer100g ?? this.caloriesPer100g,
      proteinPer100g: proteinPer100g ?? this.proteinPer100g,
      carbsPer100g: carbsPer100g ?? this.carbsPer100g,
      fatPer100g: fatPer100g ?? this.fatPer100g,
      unit: unit ?? this.unit,
      servingSize: servingSize ?? this.servingSize,
      brand: brand ?? this.brand,
      isVerified: isVerified ?? this.isVerified,
      isCustom: isCustom ?? this.isCustom,
      searchTerms: searchTerms ?? this.searchTerms,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      lastUsed: lastUsed ?? this.lastUsed,
      usageCount: usageCount ?? this.usageCount,
      isFavorite: isFavorite ?? this.isFavorite,
      description: description ?? this.description,
      additionalNutrients: additionalNutrients ?? this.additionalNutrients,
      fiber: fiber ?? this.fiber,
      sugar: sugar ?? this.sugar,
      sodium: sodium ?? this.sodium,
      cholesterol: cholesterol ?? this.cholesterol,
      vitaminC: vitaminC ?? this.vitaminC,
      vitaminD: vitaminD ?? this.vitaminD,
      calcium: calcium ?? this.calcium,
      iron: iron ?? this.iron,
      imageUrl: imageUrl ?? this.imageUrl,
      allergens: allergens ?? this.allergens,
      barcode: barcode ?? this.barcode,
      price: price ?? this.price,
      currency: currency ?? this.currency,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      source: source ?? this.source,
      metadata: metadata ?? this.metadata,
    );
  }

  // Convert to Firestore format
  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'category': category,
      'caloriesPer100g': caloriesPer100g,
      'proteinPer100g': proteinPer100g,
      'carbsPer100g': carbsPer100g,
      'fatPer100g': fatPer100g,
      'unit': unit,
      'servingSize': servingSize,
      'brand': brand,
      'isVerified': isVerified,
      'isCustom': isCustom,
      'searchTerms': searchTerms,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : null,
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
      'lastUsed': lastUsed != null ? Timestamp.fromDate(lastUsed!) : null,
      'usageCount': usageCount,
      'isFavorite': isFavorite,
      'description': description,
      'additionalNutrients': additionalNutrients,
      'fiber': fiber,
      'sugar': sugar,
      'sodium': sodium,
      'cholesterol': cholesterol,
      'vitaminC': vitaminC,
      'vitaminD': vitaminD,
      'calcium': calcium,
      'iron': iron,
      'imageUrl': imageUrl,
      'allergens': allergens,
      'barcode': barcode,
      'price': price,
      'currency': currency,
      'rating': rating,
      'reviewCount': reviewCount,
      'source': source,
      'metadata': metadata,
    };
  }

  // Create from Firestore data
  factory FoodModel.fromFirestore(Map<String, dynamic> data, String id) {
    return FoodModel(
      id: id,
      name: data['name'] ?? '',
      category: data['category'] ?? 'Diğer',
      caloriesPer100g: data['caloriesPer100g'] ?? 0,
      proteinPer100g: (data['proteinPer100g'] ?? 0.0).toDouble(),
      carbsPer100g: (data['carbsPer100g'] ?? 0.0).toDouble(),
      fatPer100g: (data['fatPer100g'] ?? 0.0).toDouble(),
      unit: data['unit'] ?? 'gram',
      servingSize: data['servingSize']?.toDouble(),
      brand: data['brand'],
      isVerified: data['isVerified'] ?? false,
      isCustom: data['isCustom'] ?? false,
      searchTerms: List<String>.from(data['searchTerms'] ?? []),
      createdAt: data['createdAt'] != null
          ? (data['createdAt'] as Timestamp).toDate()
          : null,
      updatedAt: data['updatedAt'] != null
          ? (data['updatedAt'] as Timestamp).toDate()
          : null,
      lastUsed: data['lastUsed'] != null
          ? (data['lastUsed'] as Timestamp).toDate()
          : null,
      usageCount: data['usageCount'] ?? 0,
      isFavorite: data['isFavorite'] ?? false,
      description: data['description'],
      additionalNutrients: data['additionalNutrients'],
      fiber: data['fiber']?.toDouble(),
      sugar: data['sugar']?.toDouble(),
      sodium: data['sodium']?.toDouble(),
      cholesterol: data['cholesterol']?.toDouble(),
      vitaminC: data['vitaminC']?.toDouble(),
      vitaminD: data['vitaminD']?.toDouble(),
      calcium: data['calcium']?.toDouble(),
      iron: data['iron']?.toDouble(),
      imageUrl: data['imageUrl'],
      allergens: data['allergens'] != null
          ? List<String>.from(data['allergens'])
          : null,
      barcode: data['barcode'],
      price: data['price']?.toDouble(),
      currency: data['currency'],
      rating: data['rating']?.toDouble(),
      reviewCount: data['reviewCount'],
      source: data['source'],
      metadata: data['metadata'],
    );
  }

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'caloriesPer100g': caloriesPer100g,
      'proteinPer100g': proteinPer100g,
      'carbsPer100g': carbsPer100g,
      'fatPer100g': fatPer100g,
      'unit': unit,
      'servingSize': servingSize,
      'brand': brand,
      'isVerified': isVerified,
      'isCustom': isCustom,
      'searchTerms': searchTerms,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'lastUsed': lastUsed?.toIso8601String(),
      'usageCount': usageCount,
      'isFavorite': isFavorite,
      'description': description,
      'additionalNutrients': additionalNutrients,
      'fiber': fiber,
      'sugar': sugar,
      'sodium': sodium,
      'cholesterol': cholesterol,
      'vitaminC': vitaminC,
      'vitaminD': vitaminD,
      'calcium': calcium,
      'iron': iron,
      'imageUrl': imageUrl,
      'allergens': allergens,
      'barcode': barcode,
      'price': price,
      'currency': currency,
      'rating': rating,
      'reviewCount': reviewCount,
      'source': source,
      'metadata': metadata,
    };
  }

  // Create from JSON
  factory FoodModel.fromJson(Map<String, dynamic> json) {
    return FoodModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      category: json['category'] ?? 'Diğer',
      caloriesPer100g: json['caloriesPer100g'] ?? 0,
      proteinPer100g: (json['proteinPer100g'] ?? 0.0).toDouble(),
      carbsPer100g: (json['carbsPer100g'] ?? 0.0).toDouble(),
      fatPer100g: (json['fatPer100g'] ?? 0.0).toDouble(),
      unit: json['unit'] ?? 'gram',
      servingSize: json['servingSize']?.toDouble(),
      brand: json['brand'],
      isVerified: json['isVerified'] ?? false,
      isCustom: json['isCustom'] ?? false,
      searchTerms: List<String>.from(json['searchTerms'] ?? []),
      createdAt:
          json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
      updatedAt:
          json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
      lastUsed:
          json['lastUsed'] != null ? DateTime.parse(json['lastUsed']) : null,
      usageCount: json['usageCount'] ?? 0,
      isFavorite: json['isFavorite'] ?? false,
      description: json['description'],
      additionalNutrients: json['additionalNutrients'],
      fiber: json['fiber']?.toDouble(),
      sugar: json['sugar']?.toDouble(),
      sodium: json['sodium']?.toDouble(),
      cholesterol: json['cholesterol']?.toDouble(),
      vitaminC: json['vitaminC']?.toDouble(),
      vitaminD: json['vitaminD']?.toDouble(),
      calcium: json['calcium']?.toDouble(),
      iron: json['iron']?.toDouble(),
      imageUrl: json['imageUrl'],
      allergens: json['allergens'] != null
          ? List<String>.from(json['allergens'])
          : null,
      barcode: json['barcode'],
      price: json['price']?.toDouble(),
      currency: json['currency'],
      rating: json['rating']?.toDouble(),
      reviewCount: json['reviewCount'],
      source: json['source'],
      metadata: json['metadata'],
    );
  }

  @override
  String toString() {
    return 'FoodModel(id: $id, name: $name, category: $category, calories: $caloriesPer100g)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is FoodModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

// Helper class for nutrition data
class NutritionData {
  final int calories;
  final double protein;
  final double carbs;
  final double fat;
  final double fiber;
  final double sugar;
  final double sodium;
  final double cholesterol;
  final double vitaminC;
  final double vitaminD;
  final double calcium;
  final double iron;

  NutritionData({
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    this.fiber = 0.0,
    this.sugar = 0.0,
    this.sodium = 0.0,
    this.cholesterol = 0.0,
    this.vitaminC = 0.0,
    this.vitaminD = 0.0,
    this.calcium = 0.0,
    this.iron = 0.0,
  });

  Map<String, dynamic> toMap() {
    return {
      'calories': calories,
      'protein': protein,
      'carbs': carbs,
      'fat': fat,
      'fiber': fiber,
      'sugar': sugar,
      'sodium': sodium,
      'cholesterol': cholesterol,
      'vitaminC': vitaminC,
      'vitaminD': vitaminD,
      'calcium': calcium,
      'iron': iron,
    };
  }

  @override
  String toString() {
    return 'NutritionData(calories: $calories, protein: ${protein.toStringAsFixed(1)}g, carbs: ${carbs.toStringAsFixed(1)}g, fat: ${fat.toStringAsFixed(1)}g)';
  }
}

// Food categories enum for consistency
enum FoodCategory {
  meat('Et ve Alternatifi'),
  dairy('Süt ve Ürünleri'),
  grains('Tahıllar'),
  vegetables('Sebzeler'),
  fruits('Meyveler'),
  fats('Yağlar'),
  snacks('Atıştırmalıklar'),
  beverages('İçecekler'),
  other('Diğer');

  const FoodCategory(this.displayName);
  final String displayName;

  static FoodCategory fromString(String value) {
    for (FoodCategory category in FoodCategory.values) {
      if (category.displayName.toLowerCase() == value.toLowerCase()) {
        return category;
      }
    }
    return FoodCategory.other;
  }
}

// Allergen types
enum AllergenType {
  gluten('Gluten'),
  dairy('Süt'),
  eggs('Yumurta'),
  nuts('Fındık'),
  peanuts('Fıstık'),
  soy('Soya'),
  fish('Balık'),
  shellfish('Kabuklu Deniz Ürünleri'),
  sesame('Susam');

  const AllergenType(this.displayName);
  final String displayName;
}
