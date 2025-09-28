import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';
import '../utils/constants.dart';
import '../services/calorie_calculator.dart';

class UserService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get user profile
  Future<UserModel?> getUserProfile() async {
    try {
      User? currentUser = _auth.currentUser;
      if (currentUser != null) {
        DocumentSnapshot doc = await _firestore
            .collection(AppConstants.usersCollection)
            .doc(currentUser.uid)
            .get();

        if (doc.exists) {
          Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
          return UserModel.fromFirestore(data, currentUser.uid);
        }
      }
      return null;
    } catch (e) {
      print('Error getting user profile: $e');
      return null;
    }
  }

  // Save/Update user profile
  Future<bool> saveUserProfile(UserModel user) async {
    try {
      User? currentUser = _auth.currentUser;
      if (currentUser != null) {
        // Calculate daily calorie needs
        CalorieCalculator calculator = CalorieCalculator();
        int dailyCalories = calculator.calculateDailyCalories(user);

        // Calculate macro targets
        Map<String, int> macros =
            calculator.calculateMacroTargets(dailyCalories);

        Map<String, dynamic> userData = {
          'profile': {
            'name': user.name,
            'email': user.email,
            'age': user.age,
            'gender': user.gender.toString().split('.').last,
            'height': user.height,
            'currentWeight': user.currentWeight,
            'targetWeight': user.targetWeight,
            'activityLevel': user.activityLevel.toString().split('.').last,
            'weeklyGoal': user.weeklyGoal,
            'goalType': user.goalType.toString().split('.').last,
            'dailyCalorieTarget': dailyCalories,
            'proteinTarget': macros['protein'],
            'carbTarget': macros['carbs'],
            'fatTarget': macros['fat'],
            'profileCompleted': true,
            'updatedAt': FieldValue.serverTimestamp(),
          }
        };

        await _firestore
            .collection(AppConstants.usersCollection)
            .doc(currentUser.uid)
            .set(userData, SetOptions(merge: true));

        return true;
      }
      return false;
    } catch (e) {
      print('Error saving user profile: $e');
      return false;
    }
  }

  // Update weight
  Future<bool> updateWeight(double newWeight) async {
    try {
      User? currentUser = _auth.currentUser;
      if (currentUser != null) {
        // Update current weight in profile
        await _firestore
            .collection(AppConstants.usersCollection)
            .doc(currentUser.uid)
            .update({
          'profile.currentWeight': newWeight,
          'profile.updatedAt': FieldValue.serverTimestamp(),
        });

        // Add weight entry to weight history
        String today =
            DateTime.now().toString().split(' ')[0]; // YYYY-MM-DD format

        await _firestore
            .collection(AppConstants.usersCollection)
            .doc(currentUser.uid)
            .collection(AppConstants.weightHistoryCollection)
            .doc(today)
            .set({
          'weight': newWeight,
          'date': FieldValue.serverTimestamp(),
        });

        // Recalculate calorie targets based on new weight
        UserModel? user = await getUserProfile();
        if (user != null) {
          user = user.copyWith(currentWeight: newWeight);
          CalorieCalculator calculator = CalorieCalculator();
          int newDailyCalories = calculator.calculateDailyCalories(user);
          Map<String, int> newMacros =
              calculator.calculateMacroTargets(newDailyCalories);

          // Update calorie and macro targets
          await _firestore
              .collection(AppConstants.usersCollection)
              .doc(currentUser.uid)
              .update({
            'profile.dailyCalorieTarget': newDailyCalories,
            'profile.proteinTarget': newMacros['protein'],
            'profile.carbTarget': newMacros['carbs'],
            'profile.fatTarget': newMacros['fat'],
          });
        }

        return true;
      }
      return false;
    } catch (e) {
      print('Error updating weight: $e');
      return false;
    }
  }

  // Get weight history (last 30 days)
  Future<List<WeightEntry>> getWeightHistory({int days = 30}) async {
    try {
      User? currentUser = _auth.currentUser;
      if (currentUser != null) {
        DateTime endDate = DateTime.now();
        DateTime startDate = endDate.subtract(Duration(days: days));

        QuerySnapshot query = await _firestore
            .collection(AppConstants.usersCollection)
            .doc(currentUser.uid)
            .collection(AppConstants.weightHistoryCollection)
            .where('date',
                isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
            .where('date', isLessThanOrEqualTo: Timestamp.fromDate(endDate))
            .orderBy('date', descending: false)
            .get();

        return query.docs.map((doc) {
          Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
          return WeightEntry(
            date: (data['date'] as Timestamp).toDate(),
            weight: data['weight'].toDouble(),
          );
        }).toList();
      }
      return [];
    } catch (e) {
      print('Error getting weight history: $e');
      return [];
    }
  }

  // Update goal
  Future<bool> updateGoal(
      GoalType goalType, double weeklyGoal, double? newTargetWeight) async {
    try {
      User? currentUser = _auth.currentUser;
      if (currentUser != null) {
        Map<String, dynamic> updates = {
          'profile.goalType': goalType.toString().split('.').last,
          'profile.weeklyGoal': weeklyGoal,
          'profile.updatedAt': FieldValue.serverTimestamp(),
        };

        if (newTargetWeight != null) {
          updates['profile.targetWeight'] = newTargetWeight;
        }

        await _firestore
            .collection(AppConstants.usersCollection)
            .doc(currentUser.uid)
            .update(updates);

        // Recalculate calorie targets
        UserModel? user = await getUserProfile();
        if (user != null) {
          user = user.copyWith(
            goalType: goalType,
            weeklyGoal: weeklyGoal,
            targetWeight: newTargetWeight ?? user.targetWeight,
          );

          CalorieCalculator calculator = CalorieCalculator();
          int newDailyCalories = calculator.calculateDailyCalories(user);
          Map<String, int> newMacros =
              calculator.calculateMacroTargets(newDailyCalories);

          await _firestore
              .collection(AppConstants.usersCollection)
              .doc(currentUser.uid)
              .update({
            'profile.dailyCalorieTarget': newDailyCalories,
            'profile.proteinTarget': newMacros['protein'],
            'profile.carbTarget': newMacros['carbs'],
            'profile.fatTarget': newMacros['fat'],
          });
        }

        return true;
      }
      return false;
    } catch (e) {
      print('Error updating goal: $e');
      return false;
    }
  }

  // Delete old data (keep only last 7 days)
  Future<void> cleanupOldData() async {
    try {
      User? currentUser = _auth.currentUser;
      if (currentUser != null) {
        DateTime cutoffDate = DateTime.now()
            .subtract(const Duration(days: AppConstants.maxDaysToKeep));

        // Delete old daily logs
        QuerySnapshot oldLogs = await _firestore
            .collection(AppConstants.usersCollection)
            .doc(currentUser.uid)
            .collection(AppConstants.dailyLogsCollection)
            .where('date', isLessThan: Timestamp.fromDate(cutoffDate))
            .get();

        for (DocumentSnapshot doc in oldLogs.docs) {
          await doc.reference.delete();
        }

        // Delete old weight entries (keep more weight history - 90 days)
        DateTime weightCutoffDate =
            DateTime.now().subtract(const Duration(days: 90));
        QuerySnapshot oldWeights = await _firestore
            .collection(AppConstants.usersCollection)
            .doc(currentUser.uid)
            .collection(AppConstants.weightHistoryCollection)
            .where('date', isLessThan: Timestamp.fromDate(weightCutoffDate))
            .get();

        for (DocumentSnapshot doc in oldWeights.docs) {
          await doc.reference.delete();
        }
      }
    } catch (e) {
      print('Error cleaning up old data: $e');
    }
  }
}

// Weight entry model
class WeightEntry {
  final DateTime date;
  final double weight;

  WeightEntry({
    required this.date,
    required this.weight,
  });
}
