enum ExerciseType {
  cardio,
  strength,
  flexibility,
  sports,
  daily,
}

enum ExerciseIntensity {
  light,
  moderate,
  vigorous,
  veryVigorous,
}

class ExerciseModel {
  final String id;
  final String userId;
  final String name;
  final ExerciseType type;
  final ExerciseIntensity intensity;
  final double duration; // dakika cinsinden
  final double caloriesBurned;
  final double? metValue; // Metabolic Equivalent
  final DateTime date;
  final String? notes;
  final Map<String, dynamic>? additionalData;
  final DateTime createdAt;
  final DateTime? updatedAt;

  ExerciseModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.type,
    required this.intensity,
    required this.duration,
    required this.caloriesBurned,
    this.metValue,
    required this.date,
    this.notes,
    this.additionalData,
    required this.createdAt,
    this.updatedAt,
  });

  // Firestore'dan oluştur
  factory ExerciseModel.fromFirestore(Map<String, dynamic> data) {
    return ExerciseModel(
      id: data['id'] ?? '',
      userId: data['userId'] ?? '',
      name: data['name'] ?? '',
      type: _parseExerciseType(data['type']),
      intensity: _parseIntensity(data['intensity']),
      duration: (data['duration'] ?? 0).toDouble(),
      caloriesBurned: (data['caloriesBurned'] ?? 0).toDouble(),
      metValue: data['metValue'] != null ? (data['metValue']).toDouble() : null,
      date:
          data['date'] != null ? DateTime.parse(data['date']) : DateTime.now(),
      notes: data['notes'],
      additionalData: data['additionalData'],
      createdAt: data['createdAt'] != null
          ? DateTime.parse(data['createdAt'])
          : DateTime.now(),
      updatedAt:
          data['updatedAt'] != null ? DateTime.parse(data['updatedAt']) : null,
    );
  }

  // Firestore'a kaydet
  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'userId': userId,
      'name': name,
      'type': type.toString().split('.').last,
      'intensity': intensity.toString().split('.').last,
      'duration': duration,
      'caloriesBurned': caloriesBurned,
      'metValue': metValue,
      'date': date.toIso8601String(),
      'notes': notes,
      'additionalData': additionalData,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  // JSON serialize/deserialize
  factory ExerciseModel.fromJson(Map<String, dynamic> json) {
    return ExerciseModel.fromFirestore(json);
  }

  Map<String, dynamic> toJson() {
    return toFirestore();
  }

  // Copy with method
  ExerciseModel copyWith({
    String? id,
    String? userId,
    String? name,
    ExerciseType? type,
    ExerciseIntensity? intensity,
    double? duration,
    double? caloriesBurned,
    double? metValue,
    DateTime? date,
    String? notes,
    Map<String, dynamic>? additionalData,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ExerciseModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      type: type ?? this.type,
      intensity: intensity ?? this.intensity,
      duration: duration ?? this.duration,
      caloriesBurned: caloriesBurned ?? this.caloriesBurned,
      metValue: metValue ?? this.metValue,
      date: date ?? this.date,
      notes: notes ?? this.notes,
      additionalData: additionalData ?? this.additionalData,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // Getter'lar
  String get typeDisplayName {
    switch (type) {
      case ExerciseType.cardio:
        return 'Kardiyovasküler';
      case ExerciseType.strength:
        return 'Güç Antrenmanı';
      case ExerciseType.flexibility:
        return 'Esneklik';
      case ExerciseType.sports:
        return 'Spor';
      case ExerciseType.daily:
        return 'Günlük Aktivite';
    }
  }

  String get intensityDisplayName {
    switch (intensity) {
      case ExerciseIntensity.light:
        return 'Hafif';
      case ExerciseIntensity.moderate:
        return 'Orta';
      case ExerciseIntensity.vigorous:
        return 'Yoğun';
      case ExerciseIntensity.veryVigorous:
        return 'Çok Yoğun';
    }
  }

  String get typeColorHex {
    switch (type) {
      case ExerciseType.cardio:
        return '#F44336'; // Red
      case ExerciseType.strength:
        return '#3F51B5'; // Indigo
      case ExerciseType.flexibility:
        return '#4CAF50'; // Green
      case ExerciseType.sports:
        return '#FF9800'; // Orange
      case ExerciseType.daily:
        return '#9C27B0'; // Purple
    }
  }

  String get typeIcon {
    switch (type) {
      case ExerciseType.cardio:
        return 'directions_run';
      case ExerciseType.strength:
        return 'fitness_center';
      case ExerciseType.flexibility:
        return 'self_improvement';
      case ExerciseType.sports:
        return 'sports_soccer';
      case ExerciseType.daily:
        return 'directions_walk';
    }
  }

  double get intensityMultiplier {
    switch (intensity) {
      case ExerciseIntensity.light:
        return 0.7;
      case ExerciseIntensity.moderate:
        return 1.0;
      case ExerciseIntensity.vigorous:
        return 1.3;
      case ExerciseIntensity.veryVigorous:
        return 1.6;
    }
  }

  // Kalori hesaplama (eğer metValue varsa)
  double calculateCalories({double? userWeight}) {
    if (metValue == null) return caloriesBurned;

    final weight = userWeight ?? 70.0; // Default 70kg
    final hours = duration / 60.0;
    return metValue! * weight * hours * intensityMultiplier;
  }

  // Egzersiz süresi formatı
  String get formattedDuration {
    if (duration >= 60) {
      final hours = (duration / 60).floor();
      final minutes = (duration % 60).toInt();
      if (minutes == 0) {
        return '$hours saat';
      } else {
        return '$hours sa ${minutes}dk';
      }
    } else {
      return '${duration.toInt()} dakika';
    }
  }

  // Egzersiz yoğunluğu açıklaması
  String get intensityDescription {
    switch (intensity) {
      case ExerciseIntensity.light:
        return 'Hafif tempo, nefes alıp verme normal';
      case ExerciseIntensity.moderate:
        return 'Orta tempo, hafif terlemeli';
      case ExerciseIntensity.vigorous:
        return 'Yoğun tempo, belirgin terleme';
      case ExerciseIntensity.veryVigorous:
        return 'Çok yoğun, maksimum efor';
    }
  }

  // Egzersiz önerisi (aynı kategoriden)
  List<String> get similarExercises {
    switch (type) {
      case ExerciseType.cardio:
        return ['Koşu', 'Yürüyüş', 'Bisiklet', 'Yüzme', 'Eliptik'];
      case ExerciseType.strength:
        return ['Bench Press', 'Squat', 'Deadlift', 'Dumbell', 'Şınav'];
      case ExerciseType.flexibility:
        return ['Yoga', 'Pilates', 'Streching', 'Meditasyon'];
      case ExerciseType.sports:
        return ['Futbol', 'Basketbol', 'Tenis', 'Voleybol', 'Badminton'];
      case ExerciseType.daily:
        return ['Yürüyüş', 'Merdiven Çıkma', 'Temizlik', 'Bahçe İşi'];
    }
  }

  // Egzersiz performans skoru (1-10)
  double get performanceScore {
    double score = 5.0; // Base score

    // Duration bonus
    if (duration >= 60)
      score += 2.0;
    else if (duration >= 30)
      score += 1.0;
    else if (duration >= 15) score += 0.5;

    // Intensity bonus
    score += intensityMultiplier;

    // Calorie bonus
    if (caloriesBurned >= 500)
      score += 1.5;
    else if (caloriesBurned >= 300)
      score += 1.0;
    else if (caloriesBurned >= 150) score += 0.5;

    return score.clamp(1.0, 10.0);
  }

  // Egzersiz kategori açıklaması
  String get categoryDescription {
    switch (type) {
      case ExerciseType.cardio:
        return 'Kalp ve akciğer sağlığını destekler, yağ yakar';
      case ExerciseType.strength:
        return 'Kas kütlesi artırır, metabolizmayı hızlandırır';
      case ExerciseType.flexibility:
        return 'Esneklik artırır, kas gerginliğini azaltır';
      case ExerciseType.sports:
        return 'Eğlenceli, koordinasyon ve dayanıklılık geliştirir';
      case ExerciseType.daily:
        return 'Günlük yaşam aktiviteleri, sürdürülebilir';
    }
  }

  // Tarih formatı
  String get formattedDate {
    DateTime now = DateTime.now();
    Duration difference = now.difference(date);

    if (difference.inDays == 0) {
      return 'Bugün';
    } else if (difference.inDays == 1) {
      return 'Dün';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} gün önce';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  // Egzersiz özeti
  String get summary {
    return '$name - $formattedDuration - ${caloriesBurned.toInt()} kal';
  }

  // Validasyon
  bool get isValid {
    return name.isNotEmpty &&
        duration > 0 &&
        caloriesBurned >= 0 &&
        userId.isNotEmpty;
  }

  // Parse metodları
  static ExerciseType _parseExerciseType(dynamic value) {
    if (value == null) return ExerciseType.cardio;
    if (value is ExerciseType) return value;

    switch (value.toString().toLowerCase()) {
      case 'cardio':
        return ExerciseType.cardio;
      case 'strength':
        return ExerciseType.strength;
      case 'flexibility':
        return ExerciseType.flexibility;
      case 'sports':
        return ExerciseType.sports;
      case 'daily':
        return ExerciseType.daily;
      default:
        return ExerciseType.cardio;
    }
  }

  static ExerciseIntensity _parseIntensity(dynamic value) {
    if (value == null) return ExerciseIntensity.moderate;
    if (value is ExerciseIntensity) return value;

    switch (value.toString().toLowerCase()) {
      case 'light':
        return ExerciseIntensity.light;
      case 'moderate':
        return ExerciseIntensity.moderate;
      case 'vigorous':
        return ExerciseIntensity.vigorous;
      case 'veryvigorous':
        return ExerciseIntensity.veryVigorous;
      default:
        return ExerciseIntensity.moderate;
    }
  }

  @override
  String toString() {
    return 'ExerciseModel(name: $name, duration: ${duration}dk, calories: ${caloriesBurned.toInt()})';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ExerciseModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

// Extension for additional utilities
extension ExerciseModelExtensions on ExerciseModel {
  // Get weekly exercise summary
  Map<String, dynamic> getWeeklySummary(List<ExerciseModel> weeklyExercises) {
    double totalDuration = 0;
    double totalCalories = 0;
    Map<ExerciseType, int> typeCount = {};

    for (final exercise in weeklyExercises) {
      totalDuration += exercise.duration;
      totalCalories += exercise.caloriesBurned;
      typeCount[exercise.type] = (typeCount[exercise.type] ?? 0) + 1;
    }

    return {
      'totalDuration': totalDuration,
      'totalCalories': totalCalories,
      'averageDaily': totalDuration / 7,
      'exerciseCount': weeklyExercises.length,
      'typeBreakdown': typeCount,
      'mostPopularType': typeCount.isNotEmpty
          ? typeCount.entries.reduce((a, b) => a.value > b.value ? a : b).key
          : null,
    };
  }

  // Egzersiz hedef karşılaştırması
  Map<String, dynamic> compareToGoals({
    required double weeklyTargetMinutes,
    required double weeklyTargetCalories,
  }) {
    return {
      'durationProgress': duration / weeklyTargetMinutes,
      'calorieProgress': caloriesBurned / weeklyTargetCalories,
      'isOnTrack':
          (duration / weeklyTargetMinutes) >= 0.14, // Daily target (1/7)
    };
  }
}
