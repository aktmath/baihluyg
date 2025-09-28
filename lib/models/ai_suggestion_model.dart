enum AssessmentRating {
  excellent,
  good,
  needsImprovement,
}

class AISuggestionModel {
  final String overallAssessment;
  final List<String> suggestions;
  final AssessmentRating rating;
  final int calorieBalance;
  final DateTime generatedAt;
  final String fullResponse;
  final String? weightPrediction;
  final List<String>? foodRecommendations;

  AISuggestionModel({
    required this.overallAssessment,
    required this.suggestions,
    required this.rating,
    required this.calorieBalance,
    required this.generatedAt,
    required this.fullResponse,
    this.weightPrediction,
    this.foodRecommendations,
  });

  // Create from Firestore document
  factory AISuggestionModel.fromFirestore(Map<String, dynamic> data) {
    return AISuggestionModel(
      overallAssessment: data['overallAssessment'] ?? '',
      suggestions: List<String>.from(data['suggestions'] ?? []),
      rating: _parseRating(data['rating']),
      calorieBalance: data['calorieBalance'] ?? 0,
      generatedAt: data['generatedAt'] != null
          ? DateTime.parse(data['generatedAt'])
          : DateTime.now(),
      fullResponse: data['fullResponse'] ?? '',
      weightPrediction: data['weightPrediction'],
      foodRecommendations: data['foodRecommendations'] != null
          ? List<String>.from(data['foodRecommendations'])
          : null,
    );
  }

  // Convert to Firestore format
  Map<String, dynamic> toFirestore() {
    return {
      'overallAssessment': overallAssessment,
      'suggestions': suggestions,
      'rating': rating.toString().split('.').last,
      'calorieBalance': calorieBalance,
      'generatedAt': generatedAt.toIso8601String(),
      'fullResponse': fullResponse,
      'weightPrediction': weightPrediction,
      'foodRecommendations': foodRecommendations,
    };
  }

  // Copy with method
  AISuggestionModel copyWith({
    String? overallAssessment,
    List<String>? suggestions,
    AssessmentRating? rating,
    int? calorieBalance,
    DateTime? generatedAt,
    String? fullResponse,
    String? weightPrediction,
    List<String>? foodRecommendations,
  }) {
    return AISuggestionModel(
      overallAssessment: overallAssessment ?? this.overallAssessment,
      suggestions: suggestions ?? this.suggestions,
      rating: rating ?? this.rating,
      calorieBalance: calorieBalance ?? this.calorieBalance,
      generatedAt: generatedAt ?? this.generatedAt,
      fullResponse: fullResponse ?? this.fullResponse,
      weightPrediction: weightPrediction ?? this.weightPrediction,
      foodRecommendations: foodRecommendations ?? this.foodRecommendations,
    );
  }

  // Helper getters
  bool get hasGoodBalance => calorieBalance.abs() <= 100;
  bool get isOverEating => calorieBalance > 100;
  bool get isUnderEating => calorieBalance < -100;

  String get ratingDisplayName {
    switch (rating) {
      case AssessmentRating.excellent:
        return 'Mükemmel';
      case AssessmentRating.good:
        return 'İyi';
      case AssessmentRating.needsImprovement:
        return 'Geliştirilmeli';
    }
  }

  String get ratingDescription {
    switch (rating) {
      case AssessmentRating.excellent:
        return 'Beslenmeniz hedeflerinizle mükemmel uyum içinde!';
      case AssessmentRating.good:
        return 'İyi bir beslenme günü geçirdiniz, küçük iyileştirmeler yapabilirsiniz.';
      case AssessmentRating.needsImprovement:
        return 'Beslenmenizde bazı alanları iyileştirmeniz faydalı olacak.';
    }
  }

  String get balanceStatus {
    if (hasGoodBalance) {
      return 'Kalori dengesi optimal';
    } else if (isOverEating) {
      return 'Hedef aşıldı (+${calorieBalance} kcal)';
    } else {
      return 'Hedefin altında (${calorieBalance} kcal)';
    }
  }

  // Get color for rating
  String get ratingColorHex {
    switch (rating) {
      case AssessmentRating.excellent:
        return '#4CAF50'; // Green
      case AssessmentRating.good:
        return '#FF9800'; // Orange
      case AssessmentRating.needsImprovement:
        return '#F44336'; // Red
    }
  }

  // Get icon for rating
  String get ratingIcon {
    switch (rating) {
      case AssessmentRating.excellent:
        return 'check_circle';
      case AssessmentRating.good:
        return 'warning';
      case AssessmentRating.needsImprovement:
        return 'error';
    }
  }

  // Get motivational message based on rating
  String get motivationalMessage {
    switch (rating) {
      case AssessmentRating.excellent:
        return 'Harika! Bu şekilde devam edin! 🎉';
      case AssessmentRating.good:
        return 'İyi gidiyor! Yarın daha da iyi olabilir! 💪';
      case AssessmentRating.needsImprovement:
        return 'Her gün yeni bir şans! Yarın daha iyi yapacaksınız! ✨';
    }
  }

  // Check if suggestion is recent (within 24 hours)
  bool get isRecent {
    return DateTime.now().difference(generatedAt).inHours < 24;
  }

  // Format generation date
  String get formattedDate {
    DateTime now = DateTime.now();
    Duration difference = now.difference(generatedAt);

    if (difference.inDays > 0) {
      return '${difference.inDays} gün önce';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} saat önce';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} dakika önce';
    } else {
      return 'Şimdi';
    }
  }

  // Parse rating from string
  static AssessmentRating _parseRating(dynamic value) {
    if (value == null) return AssessmentRating.needsImprovement;
    if (value is AssessmentRating) return value;

    switch (value.toString().toLowerCase()) {
      case 'excellent':
        return AssessmentRating.excellent;
      case 'good':
        return AssessmentRating.good;
      case 'needsimprovement':
        return AssessmentRating.needsImprovement;
      default:
        return AssessmentRating.needsImprovement;
    }
  }

  @override
  String toString() {
    return 'AISuggestionModel(rating: $rating, calorieBalance: $calorieBalance, suggestions: ${suggestions.length})';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is AISuggestionModel &&
        other.overallAssessment == overallAssessment &&
        other.rating == rating &&
        other.calorieBalance == calorieBalance &&
        other.generatedAt == generatedAt;
  }

  @override
  int get hashCode {
    return overallAssessment.hashCode ^
        rating.hashCode ^
        calorieBalance.hashCode ^
        generatedAt.hashCode;
  }
}

// Extension for additional utilities
extension AISuggestionModelExtensions on AISuggestionModel {
  // Get prioritized suggestions (most important first)
  List<String> get prioritizedSuggestions {
    List<String> prioritized = List.from(suggestions);

    // Sort by importance keywords
    prioritized.sort((a, b) {
      int scoreA = _getSuggestionPriority(a);
      int scoreB = _getSuggestionPriority(b);
      return scoreB.compareTo(scoreA); // Descending order
    });

    return prioritized;
  }

  // Get action items (suggestions that are actionable)
  List<String> get actionItems {
    return suggestions.where((suggestion) {
      String lower = suggestion.toLowerCase();
      return lower.contains('edin') ||
          lower.contains('yapın') ||
          lower.contains('ekleyin') ||
          lower.contains('artırın') ||
          lower.contains('azaltın') ||
          lower.contains('tercih edin');
    }).toList();
  }

  // Get suggestion priority score
  int _getSuggestionPriority(String suggestion) {
    String lower = suggestion.toLowerCase();
    int score = 0;

    // Health-critical terms get higher priority
    if (lower.contains('protein') || lower.contains('vitamin')) score += 3;
    if (lower.contains('su') || lower.contains('hidrasyon')) score += 3;
    if (lower.contains('egzersiz') || lower.contains('hareket')) score += 2;
    if (lower.contains('uyku') || lower.contains('dinlen')) score += 2;
    if (lower.contains('sebze') || lower.contains('meyve')) score += 2;
    if (lower.contains('porsiyon') || lower.contains('kontrol')) score += 1;

    return score;
  }
}
