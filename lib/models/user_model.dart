import 'package:cloud_firestore/cloud_firestore.dart';

enum Gender { male, female }

enum ActivityLevel { sedentary, lightlyActive, moderatelyActive, veryActive }

enum GoalType { loseWeight, maintainWeight, gainWeight }

class UserModel {
  final String id;
  final String name;
  final String email;
  final int age;
  final Gender gender;
  final double height; // in cm
  final double currentWeight; // in kg
  final double targetWeight; // in kg
  final ActivityLevel activityLevel;
  final double weeklyGoal; // kg per week
  final GoalType goalType;
  final int dailyCalorieTarget;
  final int proteinTarget; // in grams
  final int carbTarget; // in grams
  final int fatTarget; // in grams
  final bool profileCompleted;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final DateTime? lastLoginAt;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.age,
    required this.gender,
    required this.height,
    required this.currentWeight,
    required this.targetWeight,
    required this.activityLevel,
    required this.weeklyGoal,
    required this.goalType,
    required this.dailyCalorieTarget,
    required this.proteinTarget,
    required this.carbTarget,
    required this.fatTarget,
    required this.profileCompleted,
    required this.createdAt,
    this.updatedAt,
    this.lastLoginAt,
  });

  // Create from Firestore document
  factory UserModel.fromFirestore(
      Map<String, dynamic> data, String documentId) {
    Map<String, dynamic> profile = data['profile'] ?? {};

    return UserModel(
      id: documentId,
      name: profile['name'] ?? '',
      email: profile['email'] ?? '',
      age: profile['age'] ?? 25,
      gender: _parseGender(profile['gender']),
      height: (profile['height'] ?? 170).toDouble(),
      currentWeight: (profile['currentWeight'] ?? 70).toDouble(),
      targetWeight: (profile['targetWeight'] ?? 70).toDouble(),
      activityLevel: _parseActivityLevel(profile['activityLevel']),
      weeklyGoal: (profile['weeklyGoal'] ?? 0.5).toDouble(),
      goalType: _parseGoalType(profile['goalType']),
      dailyCalorieTarget: profile['dailyCalorieTarget'] ?? 2000,
      proteinTarget: profile['proteinTarget'] ?? 150,
      carbTarget: profile['carbTarget'] ?? 225,
      fatTarget: profile['fatTarget'] ?? 67,
      profileCompleted: profile['profileCompleted'] ?? false,
      createdAt: profile['createdAt'] != null
          ? (profile['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      updatedAt: profile['updatedAt'] != null
          ? (profile['updatedAt'] as Timestamp).toDate()
          : null,
      lastLoginAt: profile['lastLoginAt'] != null
          ? (profile['lastLoginAt'] as Timestamp).toDate()
          : null,
    );
  }

  // Convert to Firestore format
  Map<String, dynamic> toFirestore() {
    return {
      'profile': {
        'name': name,
        'email': email,
        'age': age,
        'gender': gender.toString().split('.').last,
        'height': height,
        'currentWeight': currentWeight,
        'targetWeight': targetWeight,
        'activityLevel': activityLevel.toString().split('.').last,
        'weeklyGoal': weeklyGoal,
        'goalType': goalType.toString().split('.').last,
        'dailyCalorieTarget': dailyCalorieTarget,
        'proteinTarget': proteinTarget,
        'carbTarget': carbTarget,
        'fatTarget': fatTarget,
        'profileCompleted': profileCompleted,
        'createdAt': createdAt,
        'updatedAt': updatedAt,
        'lastLoginAt': lastLoginAt,
      }
    };
  }

  // Copy with method
  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    int? age,
    Gender? gender,
    double? height,
    double? currentWeight,
    double? targetWeight,
    ActivityLevel? activityLevel,
    double? weeklyGoal,
    GoalType? goalType,
    int? dailyCalorieTarget,
    int? proteinTarget,
    int? carbTarget,
    int? fatTarget,
    bool? profileCompleted,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? lastLoginAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      height: height ?? this.height,
      currentWeight: currentWeight ?? this.currentWeight,
      targetWeight: targetWeight ?? this.targetWeight,
      activityLevel: activityLevel ?? this.activityLevel,
      weeklyGoal: weeklyGoal ?? this.weeklyGoal,
      goalType: goalType ?? this.goalType,
      dailyCalorieTarget: dailyCalorieTarget ?? this.dailyCalorieTarget,
      proteinTarget: proteinTarget ?? this.proteinTarget,
      carbTarget: carbTarget ?? this.carbTarget,
      fatTarget: fatTarget ?? this.fatTarget,
      profileCompleted: profileCompleted ?? this.profileCompleted,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
    );
  }

  // Helper methods
  double get bmi => currentWeight / ((height / 100) * (height / 100));

  bool get isUnderweight => bmi < 18.5;
  bool get isNormal => bmi >= 18.5 && bmi < 25;
  bool get isOverweight => bmi >= 25 && bmi < 30;
  bool get isObese => bmi >= 30;

  String get bmiCategory {
    if (isUnderweight) return 'Zayıf';
    if (isNormal) return 'Normal';
    if (isOverweight) return 'Kilolu';
    return 'Obez';
  }

  double get weightToLose => currentWeight - targetWeight;
  double get weightToGain => targetWeight - currentWeight;

  bool get hasWeightGoal => targetWeight != currentWeight;

  String get activityLevelDisplayName {
    switch (activityLevel) {
      case ActivityLevel.sedentary:
        return 'Az Hareketli';
      case ActivityLevel.lightlyActive:
        return 'Hafif Aktif';
      case ActivityLevel.moderatelyActive:
        return 'Orta Aktif';
      case ActivityLevel.veryActive:
        return 'Çok Aktif';
    }
  }

  String get goalTypeDisplayName {
    switch (goalType) {
      case GoalType.loseWeight:
        return 'Kilo Vermek';
      case GoalType.maintainWeight:
        return 'Kilomu Korumak';
      case GoalType.gainWeight:
        return 'Kilo Almak';
    }
  }

  // Parse enum from string
  static Gender _parseGender(dynamic value) {
    if (value == null) return Gender.male;
    if (value is Gender) return value;

    switch (value.toString().toLowerCase()) {
      case 'female':
        return Gender.female;
      case 'male':
      default:
        return Gender.male;
    }
  }

  static ActivityLevel _parseActivityLevel(dynamic value) {
    if (value == null) return ActivityLevel.moderatelyActive;
    if (value is ActivityLevel) return value;

    switch (value.toString().toLowerCase()) {
      case 'sedentary':
        return ActivityLevel.sedentary;
      case 'lightlyactive':
        return ActivityLevel.lightlyActive;
      case 'moderatelyactive':
        return ActivityLevel.moderatelyActive;
      case 'veryactive':
        return ActivityLevel.veryActive;
      default:
        return ActivityLevel.moderatelyActive;
    }
  }

  static GoalType _parseGoalType(dynamic value) {
    if (value == null) return GoalType.maintainWeight;
    if (value is GoalType) return value;

    switch (value.toString().toLowerCase()) {
      case 'loseweight':
        return GoalType.loseWeight;
      case 'maintainweight':
        return GoalType.maintainWeight;
      case 'gainweight':
        return GoalType.gainWeight;
      default:
        return GoalType.maintainWeight;
    }
  }

  @override
  String toString() {
    return 'UserModel(id: $id, name: $name, email: $email, age: $age, gender: $gender, height: $height, currentWeight: $currentWeight, targetWeight: $targetWeight, activityLevel: $activityLevel, weeklyGoal: $weeklyGoal, goalType: $goalType)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is UserModel &&
        other.id == id &&
        other.name == name &&
        other.email == email &&
        other.age == age &&
        other.gender == gender &&
        other.height == height &&
        other.currentWeight == currentWeight &&
        other.targetWeight == targetWeight &&
        other.activityLevel == activityLevel &&
        other.weeklyGoal == weeklyGoal &&
        other.goalType == goalType;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        name.hashCode ^
        email.hashCode ^
        age.hashCode ^
        gender.hashCode ^
        height.hashCode ^
        currentWeight.hashCode ^
        targetWeight.hashCode ^
        activityLevel.hashCode ^
        weeklyGoal.hashCode ^
        goalType.hashCode;
  }
}
