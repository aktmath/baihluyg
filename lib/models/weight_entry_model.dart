enum WeightTrend {
  increasing,
  decreasing,
  stable,
  fluctuating,
}

enum WeightGoalStatus {
  onTrack,
  ahead,
  behind,
  achieved,
}

class WeightEntry {
  final String id;
  final String userId;
  final double weight; // kg cinsinden
  final DateTime date;
  final String? notes;
  final double? bodyFatPercentage;
  final double? muscleMass;
  final String? measurementMethod; // 'scale', 'manual', 'smart_scale'
  final Map<String, dynamic>? additionalMeasurements;
  final DateTime createdAt;
  final DateTime? updatedAt;

  WeightEntry({
    required this.id,
    required this.userId,
    required this.weight,
    required this.date,
    this.notes,
    this.bodyFatPercentage,
    this.muscleMass,
    this.measurementMethod,
    this.additionalMeasurements,
    required this.createdAt,
    this.updatedAt,
  });

  // Firestore'dan oluştur
  factory WeightEntry.fromFirestore(Map<String, dynamic> data) {
    return WeightEntry(
      id: data['id'] ?? '',
      userId: data['userId'] ?? '',
      weight: (data['weight'] ?? 0).toDouble(),
      date:
          data['date'] != null ? DateTime.parse(data['date']) : DateTime.now(),
      notes: data['notes'],
      bodyFatPercentage: data['bodyFatPercentage'] != null
          ? (data['bodyFatPercentage']).toDouble()
          : null,
      muscleMass:
          data['muscleMass'] != null ? (data['muscleMass']).toDouble() : null,
      measurementMethod: data['measurementMethod'],
      additionalMeasurements: data['additionalMeasurements'],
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
      'weight': weight,
      'date': date.toIso8601String(),
      'notes': notes,
      'bodyFatPercentage': bodyFatPercentage,
      'muscleMass': muscleMass,
      'measurementMethod': measurementMethod,
      'additionalMeasurements': additionalMeasurements,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  // JSON serialize/deserialize
  factory WeightEntry.fromJson(Map<String, dynamic> json) {
    return WeightEntry.fromFirestore(json);
  }

  Map<String, dynamic> toJson() {
    return toFirestore();
  }

  // Copy with method
  WeightEntry copyWith({
    String? id,
    String? userId,
    double? weight,
    DateTime? date,
    String? notes,
    double? bodyFatPercentage,
    double? muscleMass,
    String? measurementMethod,
    Map<String, dynamic>? additionalMeasurements,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return WeightEntry(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      weight: weight ?? this.weight,
      date: date ?? this.date,
      notes: notes ?? this.notes,
      bodyFatPercentage: bodyFatPercentage ?? this.bodyFatPercentage,
      muscleMass: muscleMass ?? this.muscleMass,
      measurementMethod: measurementMethod ?? this.measurementMethod,
      additionalMeasurements:
          additionalMeasurements ?? this.additionalMeasurements,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // Ağırlık formatı
  String get formattedWeight {
    return '${weight.toStringAsFixed(1)} kg';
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
    } else if (difference.inDays < 30) {
      final weeks = (difference.inDays / 7).floor();
      return '$weeks hafta önce';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  // Ölçüm yöntemi görünen adı
  String get measurementMethodDisplayName {
    switch (measurementMethod?.toLowerCase()) {
      case 'scale':
        return 'Dijital Terazi';
      case 'manual':
        return 'Manuel Giriş';
      case 'smart_scale':
        return 'Akıllı Terazi';
      default:
        return 'Bilinmiyor';
    }
  }

  // Vücut yağ oranı formatı
  String? get formattedBodyFat {
    if (bodyFatPercentage == null) return null;
    return '${bodyFatPercentage!.toStringAsFixed(1)}%';
  }

  // Kas kütlesi formatı
  String? get formattedMuscleMass {
    if (muscleMass == null) return null;
    return '${muscleMass!.toStringAsFixed(1)} kg';
  }

  // BMI hesaplama (boy gerekli)
  double? calculateBMI(double heightInCm) {
    if (heightInCm <= 0) return null;
    final heightInM = heightInCm / 100;
    return weight / (heightInM * heightInM);
  }

  // BMI kategorisi
  String getBMICategory(double heightInCm) {
    final bmi = calculateBMI(heightInCm);
    if (bmi == null) return 'Bilinmiyor';

    if (bmi < 18.5) return 'Zayıf';
    if (bmi < 25) return 'Normal';
    if (bmi < 30) return 'Kilolu';
    return 'Obez';
  }

  // BMI rengi
  String getBMIColorHex(double heightInCm) {
    final bmi = calculateBMI(heightInCm);
    if (bmi == null) return '#9E9E9E';

    if (bmi < 18.5) return '#2196F3'; // Mavi
    if (bmi < 25) return '#4CAF50'; // Yeşil
    if (bmi < 30) return '#FF9800'; // Turuncu
    return '#F44336'; // Kırmızı
  }

  // Vücut kompozisyon analizi
  Map<String, dynamic> getBodyComposition() {
    Map<String, dynamic> composition = {
      'weight': weight,
      'date': formattedDate,
    };

    if (bodyFatPercentage != null) {
      composition['bodyFat'] = {
        'percentage': bodyFatPercentage,
        'mass': weight * (bodyFatPercentage! / 100),
        'category': _getBodyFatCategory(),
      };
    }

    if (muscleMass != null) {
      composition['muscle'] = {
        'mass': muscleMass,
        'percentage': (muscleMass! / weight) * 100,
      };
    }

    if (bodyFatPercentage != null && muscleMass != null) {
      final fatMass = weight * (bodyFatPercentage! / 100);
      final otherMass = weight - fatMass - muscleMass!;
      composition['breakdown'] = {
        'fat': fatMass,
        'muscle': muscleMass,
        'other': otherMass, // Kemik, organ, su vs.
      };
    }

    return composition;
  }

  String _getBodyFatCategory() {
    if (bodyFatPercentage == null) return 'Bilinmiyor';

    // Genel kategoriler (cinsiyet ve yaşa göre değişebilir)
    if (bodyFatPercentage! < 10) return 'Çok Düşük';
    if (bodyFatPercentage! < 20) return 'Düşük';
    if (bodyFatPercentage! < 25) return 'Normal';
    if (bodyFatPercentage! < 35) return 'Yüksek';
    return 'Çok Yüksek';
  }

  // Ağırlık değişimi analizi (önceki ölçümle karşılaştırma)
  Map<String, dynamic> compareWith(WeightEntry? previousEntry) {
    if (previousEntry == null) {
      return {
        'hasPrevious': false,
        'message': 'İlk ölçüm',
      };
    }

    final weightDiff = weight - previousEntry.weight;
    final daysDiff = date.difference(previousEntry.date).inDays;
    final weeklyRate = daysDiff > 0 ? (weightDiff / daysDiff) * 7 : 0.0;

    String message = '';
    String trend = '';
    String colorHex = '#9E9E9E';

    if (weightDiff.abs() < 0.1) {
      message = 'Kilo sabit kaldı';
      trend = 'stable';
      colorHex = '#4CAF50';
    } else if (weightDiff > 0) {
      message = '+${weightDiff.toStringAsFixed(1)} kg (${daysDiff} günde)';
      trend = 'gained';
      colorHex = '#FF9800';
    } else {
      message = '${weightDiff.toStringAsFixed(1)} kg (${daysDiff} günde)';
      trend = 'lost';
      colorHex = '#4CAF50';
    }

    return {
      'hasPrevious': true,
      'weightDiff': weightDiff,
      'daysDiff': daysDiff,
      'weeklyRate': weeklyRate,
      'message': message,
      'trend': trend,
      'colorHex': colorHex,
      'isHealthyRate': weeklyRate.abs() <= 1.0, // Max 1kg/hafta
    };
  }

  // Hedef karşılaştırması
  Map<String, dynamic> compareToGoal({
    required double targetWeight,
    required double startWeight,
  }) {
    final totalGoal = (startWeight - targetWeight).abs();
    final currentProgress = (startWeight - weight).abs();
    final progressPercentage =
        totalGoal > 0 ? (currentProgress / totalGoal) * 100 : 0.0;
    final remainingWeight = (weight - targetWeight).abs();

    WeightGoalStatus status;
    if ((targetWeight - weight).abs() < 0.5) {
      status = WeightGoalStatus.achieved;
    } else if (progressPercentage > 120) {
      status = WeightGoalStatus.ahead;
    } else if (progressPercentage > 80) {
      status = WeightGoalStatus.onTrack;
    } else {
      status = WeightGoalStatus.behind;
    }

    return {
      'totalGoal': totalGoal,
      'currentProgress': currentProgress,
      'progressPercentage': progressPercentage,
      'remainingWeight': remainingWeight,
      'status': status,
      'statusDisplayName': _getGoalStatusDisplayName(status),
      'statusColorHex': _getGoalStatusColorHex(status),
    };
  }

  String _getGoalStatusDisplayName(WeightGoalStatus status) {
    switch (status) {
      case WeightGoalStatus.achieved:
        return 'Hedefe Ulaşıldı';
      case WeightGoalStatus.ahead:
        return 'Hedefin Önünde';
      case WeightGoalStatus.onTrack:
        return 'Yolunda Gidiyor';
      case WeightGoalStatus.behind:
        return 'Hedefin Gerisinde';
    }
  }

  String _getGoalStatusColorHex(WeightGoalStatus status) {
    switch (status) {
      case WeightGoalStatus.achieved:
        return '#4CAF50'; // Yeşil
      case WeightGoalStatus.ahead:
        return '#2196F3'; // Mavi
      case WeightGoalStatus.onTrack:
        return '#4CAF50'; // Yeşil
      case WeightGoalStatus.behind:
        return '#FF9800'; // Turuncu
    }
  }

  // Validasyon
  bool get isValid {
    return weight > 0 &&
        weight < 500 && // Maksimum ağırlık kontrolü
        userId.isNotEmpty;
  }

  // Ölçüm güvenilirliği
  double get reliabilityScore {
    double score = 5.0; // Base score

    // Ölçüm yöntemine göre
    switch (measurementMethod?.toLowerCase()) {
      case 'smart_scale':
        score += 2.0;
        break;
      case 'scale':
        score += 1.0;
        break;
      case 'manual':
        score += 0.0;
        break;
    }

    // Ek ölçümler varsa
    if (bodyFatPercentage != null) score += 1.0;
    if (muscleMass != null) score += 1.0;
    if (notes != null && notes!.isNotEmpty) score += 0.5;

    return score.clamp(1.0, 10.0);
  }

  // Ölçüm özeti
  String get summary {
    String result = formattedWeight;
    if (bodyFatPercentage != null) {
      result += ' (${formattedBodyFat} yağ)';
    }
    return result;
  }

  @override
  String toString() {
    return 'WeightEntry(weight: ${formattedWeight}, date: $formattedDate)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is WeightEntry && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

// Extension for additional utilities
extension WeightEntryExtensions on WeightEntry {
  // Trend analizi (çoklu ölçüm listesi gerekir)
  static WeightTrend analyzeTrend(List<WeightEntry> entries) {
    if (entries.length < 3) return WeightTrend.stable;

    // Son 3 ölçümü analiz et
    final sortedEntries = List<WeightEntry>.from(entries)
      ..sort((a, b) => a.date.compareTo(b.date));

    final recent = sortedEntries.takeLast(3).toList();
    final firstWeight = recent.first.weight;
    final lastWeight = recent.last.weight;
    final middleWeight = recent[1].weight;

    final totalChange = lastWeight - firstWeight;
    final variability =
        _calculateVariability(recent.map((e) => e.weight).toList());

    if (variability > 1.0) {
      return WeightTrend.fluctuating;
    } else if (totalChange > 0.5) {
      return WeightTrend.increasing;
    } else if (totalChange < -0.5) {
      return WeightTrend.decreasing;
    } else {
      return WeightTrend.stable;
    }
  }

  static double _calculateVariability(List<double> weights) {
    if (weights.length < 2) return 0.0;

    final mean = weights.reduce((a, b) => a + b) / weights.length;
    final variance =
        weights.map((w) => (w - mean) * (w - mean)).reduce((a, b) => a + b) /
            weights.length;
    return variance;
  }

  // Haftalık ortalama hesaplama
  static Map<String, dynamic> getWeeklyAverage(
      List<WeightEntry> entries, DateTime weekStart) {
    final weekEnd = weekStart.add(Duration(days: 7));
    final weekEntries = entries
        .where((entry) =>
            entry.date.isAfter(weekStart.subtract(Duration(days: 1))) &&
            entry.date.isBefore(weekEnd))
        .toList();

    if (weekEntries.isEmpty) {
      return {
        'hasData': false,
        'message': 'Bu hafta ölçüm yok',
      };
    }

    final totalWeight =
        weekEntries.map((e) => e.weight).reduce((a, b) => a + b);
    final averageWeight = totalWeight / weekEntries.length;
    final minWeight =
        weekEntries.map((e) => e.weight).reduce((a, b) => a < b ? a : b);
    final maxWeight =
        weekEntries.map((e) => e.weight).reduce((a, b) => a > b ? a : b);

    return {
      'hasData': true,
      'average': averageWeight,
      'min': minWeight,
      'max': maxWeight,
      'entryCount': weekEntries.length,
      'range': maxWeight - minWeight,
      'formattedAverage': '${averageWeight.toStringAsFixed(1)} kg',
    };
  }
}
