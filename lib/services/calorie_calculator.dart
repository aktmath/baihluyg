import '../models/user_model.dart';
import '../utils/constants.dart';
import 'dart:math';

class CalorieCalculator {
  // Calculate BMR (Basal Metabolic Rate) using Mifflin-St Jeor Equation
  double calculateBMR(UserModel user) {
    double bmr;

    if (user.gender == Gender.male) {
      // Men: BMR = 10 × weight(kg) + 6.25 × height(cm) - 5 × age(years) + 5
      bmr =
          (10 * user.currentWeight) + (6.25 * user.height) - (5 * user.age) + 5;
    } else {
      // Women: BMR = 10 × weight(kg) + 6.25 × height(cm) - 5 × age(years) - 161
      bmr = (10 * user.currentWeight) +
          (6.25 * user.height) -
          (5 * user.age) -
          161;
    }

    return bmr;
  }

  // Calculate TDEE (Total Daily Energy Expenditure)
  double calculateTDEE(UserModel user) {
    double bmr = calculateBMR(user);
    double activityMultiplier = _getActivityMultiplier(user.activityLevel);

    return bmr * activityMultiplier;
  }

  // Calculate daily calorie target based on goal
  int calculateDailyCalories(UserModel user) {
    double tdee = calculateTDEE(user);
    double calorieAdjustment = 0;

    switch (user.goalType) {
      case GoalType.loseWeight:
        // To lose weight: create calorie deficit
        // 1 kg = 7700 calories, so weekly goal * 7700 / 7 days
        calorieAdjustment =
            -(user.weeklyGoal * AppConstants.caloriesPerKgFat / 7);
        break;
      case GoalType.gainWeight:
        // To gain weight: create calorie surplus
        calorieAdjustment =
            (user.weeklyGoal * AppConstants.caloriesPerKgFat / 7);
        break;
      case GoalType.maintainWeight:
        // To maintain: no adjustment needed
        calorieAdjustment = 0;
        break;
    }

    double dailyCalories = tdee + calorieAdjustment;

    // Ensure minimum calories for health (1200 for women, 1500 for men)
    double minCalories = user.gender == Gender.female ? 1200 : 1500;
    dailyCalories = max(dailyCalories, minCalories);

    // Ensure maximum calories for safety (3500 max)
    dailyCalories = min(dailyCalories, 3500);

    return dailyCalories.round();
  }

  // Calculate macro targets (protein, carbs, fat in grams)
  Map<String, int> calculateMacroTargets(int dailyCalories) {
    // Calculate macros based on ratios
    int proteinCalories = (dailyCalories * AppConstants.proteinRatio).round();
    int carbCalories = (dailyCalories * AppConstants.carbRatio).round();
    int fatCalories = (dailyCalories * AppConstants.fatRatio).round();

    // Convert calories to grams
    int proteinGrams =
        (proteinCalories / AppConstants.proteinCaloriesPerGram).round();
    int carbGrams = (carbCalories / AppConstants.carbCaloriesPerGram).round();
    int fatGrams = (fatCalories / AppConstants.fatCaloriesPerGram).round();

    return {
      'protein': proteinGrams,
      'carbs': carbGrams,
      'fat': fatGrams,
    };
  }

  // Calculate BMI
  double calculateBMI(double weight, double height) {
    // BMI = weight(kg) / (height(m))^2
    double heightInMeters = height / 100;
    return weight / (heightInMeters * heightInMeters);
  }

  // Get BMI category
  String getBMICategory(double bmi) {
    if (bmi < AppConstants.bmiUnderweight) {
      return 'Zayıf';
    } else if (bmi <= AppConstants.bmiNormal) {
      return 'Normal';
    } else if (bmi <= AppConstants.bmiOverweight) {
      return 'Kilolu';
    } else {
      return 'Obez';
    }
  }

  // Get BMI color based on category
  String getBMIColor(double bmi) {
    if (bmi < AppConstants.bmiUnderweight) {
      return '#2196F3'; // Blue for underweight
    } else if (bmi <= AppConstants.bmiNormal) {
      return '#4CAF50'; // Green for normal
    } else if (bmi <= AppConstants.bmiOverweight) {
      return '#FF9800'; // Orange for overweight
    } else {
      return '#F44336'; // Red for obese
    }
  }

  // Calculate time to reach goal
  Map<String, dynamic> calculateTimeToGoal(
      UserModel user, int dailyCalorieTarget) {
    double currentWeight = user.currentWeight;
    double targetWeight = user.targetWeight;
    double weightDifference = (targetWeight - currentWeight).abs();

    if (weightDifference == 0) {
      return {'days': 0, 'weeks': 0, 'message': 'Hedef kilondasınız!'};
    }

    double tdee = calculateTDEE(user);
    double dailyDeficit = (tdee - dailyCalorieTarget).abs();

    if (dailyDeficit == 0) {
      return {
        'days': -1,
        'weeks': -1,
        'message': 'Mevcut kilonuzu koruyor olacaksınız'
      };
    }

    // Calculate days needed
    double totalCaloriesNeeded =
        weightDifference * AppConstants.caloriesPerKgFat;
    int daysNeeded = (totalCaloriesNeeded / dailyDeficit).round();
    int weeksNeeded = (daysNeeded / 7).round();

    String action =
        user.goalType == GoalType.loseWeight ? 'verirsiniz' : 'alırsınız';
    String message =
        '$weeksNeeded haftada ${weightDifference.toStringAsFixed(1)} kg $action';

    return {'days': daysNeeded, 'weeks': weeksNeeded, 'message': message};
  }

  // Calculate calorie deficit/surplus for a specific day
  int calculateDailyBalance(int consumed, int target, int exerciseBurned) {
    return consumed - target + exerciseBurned;
  }

  // Calculate weekly average weight change prediction
  double calculateWeeklyWeightChange(List<int> weeklyCalorieBalances) {
    if (weeklyCalorieBalances.isEmpty) return 0.0;

    int totalBalance = weeklyCalorieBalances.reduce((a, b) => a + b);
    double avgDailyBalance = totalBalance / weeklyCalorieBalances.length;

    // Convert calorie balance to weight change
    // Negative balance = weight loss, Positive balance = weight gain
    double weeklyWeightChange =
        (avgDailyBalance * 7) / AppConstants.caloriesPerKgFat;

    return weeklyWeightChange;
  }

  // Get activity multiplier based on activity level
  double _getActivityMultiplier(ActivityLevel level) {
    switch (level) {
      case ActivityLevel.sedentary:
        return AppConstants.sedentaryMultiplier;
      case ActivityLevel.lightlyActive:
        return AppConstants.lightlyActiveMultiplier;
      case ActivityLevel.moderatelyActive:
        return AppConstants.moderatelyActiveMultiplier;
      case ActivityLevel.veryActive:
        return AppConstants.veryActiveMultiplier;
    }
  }

  // Validate if weekly goal is safe
  bool isGoalSafe(double weeklyGoalKg, GoalType goalType) {
    // Maximum 1kg per week for safety
    if (weeklyGoalKg > AppConstants.maxWeightChangePerWeek) {
      return false;
    }

    return true;
  }

  // Get recommended weekly goal based on BMI
  double getRecommendedWeeklyGoal(double bmi, GoalType goalType) {
    switch (goalType) {
      case GoalType.loseWeight:
        if (bmi > 30) {
          return 1.0; // Obese can lose up to 1kg/week
        } else if (bmi > 25) {
          return 0.5; // Overweight should lose 0.5kg/week
        } else {
          return 0.25; // Normal weight should lose slowly
        }
      case GoalType.gainWeight:
        if (bmi < 18.5) {
          return 0.5; // Underweight can gain 0.5kg/week
        } else {
          return 0.25; // Normal weight should gain slowly
        }
      case GoalType.maintainWeight:
        return 0.0;
    }
  }
}
